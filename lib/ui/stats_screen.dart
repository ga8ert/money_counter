import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'widgets/picker_row.dart';
import 'widgets/transaction_tile.dart';

Future<void> openStatsScreen(BuildContext context, AppState state) =>
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => StatsScreen(state: state)));

enum _Mode { day, month, year }

/// Expenses of a day, month or year: totals, a donut by category and the
/// category list with shares. Periods are switched with the arrows or a
/// horizontal swipe. All in the main currency.
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.state});

  final AppState state;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  _Mode _mode = _Mode.month;

  /// Any moment inside the shown period.
  late DateTime _at;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _at = DateTime(now.year, now.month, now.day);
  }

  (DateTime, DateTime) get _range => switch (_mode) {
    _Mode.day => (_at, DateTime(_at.year, _at.month, _at.day + 1)),
    _Mode.month => (
      DateTime(_at.year, _at.month),
      DateTime(_at.year, _at.month + 1),
    ),
    _Mode.year => (DateTime(_at.year), DateTime(_at.year + 1)),
  };

  void _shift(int delta) => setState(() {
    _at = switch (_mode) {
      _Mode.day => DateTime(_at.year, _at.month, _at.day + delta),
      // Day 1: Jan 31 + 1 month must not jump to March.
      _Mode.month => DateTime(_at.year, _at.month + delta),
      _Mode.year => DateTime(_at.year + delta, _at.month),
    };
  });

  bool get _isCurrent {
    final now = DateTime.now();
    final (from, to) = _range;
    return !now.isBefore(from) && now.isBefore(to);
  }

  void _openMonth(int month) => setState(() {
    _mode = _Mode.month;
    _at = DateTime(_at.year, month);
  });

  String _title(String locale) {
    final now = DateTime.now();
    return switch (_mode) {
      _Mode.day => _capitalize(
        DateFormat(
          _at.year == now.year ? 'EEEE, d MMMM' : 'd MMMM y',
          locale,
        ).format(_at),
      ),
      _Mode.month => _capitalize(DateFormat('LLLL y', locale).format(_at)),
      _Mode.year => '${_at.year}',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final state = widget.state;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final (from, to) = _range;
        final totals = state.totalsBetween(from, to);
        final slices = state.expensesByCategory(from, to);

        return Scaffold(
          appBar: AppBar(title: Text(l.statistics)),
          body: GestureDetector(
            // Swipe left = next period, right = previous.
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() < 200) return;
              _shift(v < 0 ? 1 : -1);
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                SegmentedButton<_Mode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: _Mode.day, label: Text(l.day)),
                    ButtonSegment(value: _Mode.month, label: Text(l.month)),
                    ButtonSegment(value: _Mode.year, label: Text(l.year)),
                  ],
                  selected: {_mode},
                  onSelectionChanged: (s) => setState(() => _mode = s.first),
                ),
                const SizedBox(height: 16),
                // ‹ December 2026 ›
                Row(
                  children: [
                    IconButton(
                      tooltip: l.previous,
                      onPressed: () => _shift(-1),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        _title(l.localeName),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l.next,
                      onPressed: () => _shift(1),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                if (!_isCurrent)
                  Center(
                    child: TextButton(
                      onPressed: () => setState(() {
                        final now = DateTime.now();
                        _at = DateTime(now.year, now.month, now.day);
                      }),
                      child: Text(l.today),
                    ),
                  ),
                const SizedBox(height: 12),
                _Totals(
                  income: totals.income,
                  expense: totals.expense,
                  currency: state.currency,
                ),
                const SizedBox(height: 28),
                _ExpenseDonut(
                  key: ValueKey((_mode, from)),
                  state: state,
                  slices: slices,
                ),
                const SizedBox(height: 28),
                _CategoryList(state: state, slices: slices),
                if (_mode == _Mode.day) ...[
                  const SizedBox(height: 12),
                  _DayTransactions(state: state, day: from),
                ],
                if (_mode == _Mode.year) ...[
                  const SizedBox(height: 20),
                  _YearMonths(state: state, year: _at.year, onOpen: _openMonth),
                ],
                const SizedBox(height: 20),
                Text(
                  l.statsCountedNote,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

// ------------------------------------------------------------------ totals

class _Totals extends StatelessWidget {
  const _Totals({
    required this.income,
    required this.expense,
    required this.currency,
  });

  final int income;
  final int expense;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;

    Widget cell(String label, int value) => Expanded(
      child: Column(
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              Money.format(value, currency: currency, sign: true),
              style: theme.textTheme.titleMedium,
            ),
          ),
        ],
      ),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Row(
          children: [
            cell(l.income, income),
            cell(l.expense, -expense),
            cell(l.net, income - expense),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------------- year

class _YearMonths extends StatelessWidget {
  const _YearMonths({
    required this.state,
    required this.year,
    required this.onOpen,
  });

  final AppState state;
  final int year;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final months = state.monthlyTotals(year);
    final maxValue = months.fold<int>(
      0,
      (m, t) => [m, t.income, t.expense].reduce((a, b) => a > b ? a : b),
    );
    final cur = state.currency;

    Widget bar(int value, Color color) => LayoutBuilder(
      builder: (context, box) => Align(
        alignment: Alignment.centerLeft,
        child: Container(
          height: 6,
          width: maxValue == 0 ? 0 : box.maxWidth * value / maxValue,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );

    return Column(
      children: [
        for (var m = 0; m < 12; m++)
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onOpen(m + 1),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Text(
                      _capitalize(
                        DateFormat.LLL(
                          l.localeName,
                        ).format(DateTime(year, m + 1)),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        bar(months[m].income, scheme.outline),
                        const SizedBox(height: 4),
                        bar(months[m].expense, scheme.primary),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 96,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          months[m].income == 0
                              ? ''
                              : Money.format(
                                  months[m].income,
                                  currency: cur,
                                  sign: true,
                                ),
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                        ),
                        Text(
                          months[m].expense == 0
                              ? '—'
                              : Money.format(
                                  -months[m].expense,
                                  currency: cur,
                                  sign: true,
                                ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurface,
                          ),
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ------------------------------------------------------------------- donut

typedef _Slice = ({String? categoryId, int amount});

Color _sliceColor(AppState state, ColorScheme scheme, String? categoryId) {
  final c = state.categoryById(categoryId);
  return c == null ? scheme.outline : state.categoryColor(c);
}

/// Ring split by category share of the period's expenses, total in the
/// middle. Grows in when the period changes.
class _ExpenseDonut extends StatelessWidget {
  const _ExpenseDonut({super.key, required this.state, required this.slices});

  final AppState state;
  final List<_Slice> slices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final total = slices.fold<int>(0, (s, e) => s + e.amount);

    return Center(
      child: SizedBox.square(
        dimension: 220,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => CustomPaint(
            painter: _DonutPainter(
              progress: t,
              track: scheme.outlineVariant,
              parts: [
                for (final s in slices)
                  (
                    value: total == 0 ? 0.0 : s.amount / total,
                    color: _sliceColor(state, scheme, s.categoryId),
                  ),
              ],
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.expense, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        total == 0
                            ? '—'
                            : Money.format(total, currency: state.currency),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.progress,
    required this.track,
    required this.parts,
  });

  final double progress;
  final Color track;
  final List<({double value, Color color})> parts;

  static const _stroke = 26.0;
  static const _gap = 0.025; // radians between slices

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - _stroke / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;

    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);

    final visible = parts.where((p) => p.value > 0).toList();
    final gap = visible.length > 1 ? _gap : 0.0;
    var start = -math.pi / 2;
    for (final p in visible) {
      final sweep = p.value * math.pi * 2 * progress;
      final drawn = math.max(sweep - gap, 0.004);
      canvas.drawArc(
        rect,
        start + gap / 2,
        drawn,
        false,
        paint..color = p.color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.progress != progress || old.parts != parts || old.track != track;
}

// ---------------------------------------------------------------- category

class _CategoryList extends StatelessWidget {
  const _CategoryList({required this.state, required this.slices});

  final AppState state;
  final List<_Slice> slices;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final total = slices.fold<int>(0, (s, r) => s + r.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.expensesByCategory, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        if (slices.isEmpty)
          Text(l.noTransactionsPeriod, style: theme.textTheme.bodyMedium),
        for (final r in slices)
          Builder(
            builder: (context) {
              final c = state.categoryById(r.categoryId);
              final color = _sliceColor(state, scheme, r.categoryId);
              final share = total == 0 ? 0.0 : r.amount / total;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        ColorDot(color: color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            c?.displayName(l) ?? l.noCategory,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        Text(
                          '${(share * 100).round()}%',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 96,
                          child: Text(
                            Money.format(r.amount, currency: state.currency),
                            style: theme.textTheme.bodySmall,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: share,
                        minHeight: 6,
                        color: color,
                        backgroundColor: scheme.outlineVariant,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }
}

// --------------------------------------------------------------------- day

class _DayTransactions extends StatelessWidget {
  const _DayTransactions({required this.state, required this.day});

  final AppState state;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final txs = state.transactionsOn(day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.history, style: theme.textTheme.bodySmall),
        const SizedBox(height: 4),
        if (txs.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l.noTransactionsDay, style: theme.textTheme.bodyMedium),
          ),
        for (final t in txs)
          TransactionTile(state: state, tx: t, showTime: true),
      ],
    );
  }
}
