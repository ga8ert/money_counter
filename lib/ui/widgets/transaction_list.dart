import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/money.dart';
import '../../data/models/money_transaction.dart';
import '../../l10n/l10n.dart';
import '../../state/app_state.dart';
import 'transaction_tile.dart';

/// Transactions (newest first) split into days: a header with the date and
/// the day's total, then that day's rows with their time.
class TransactionList extends StatelessWidget {
  const TransactionList({
    super.key,
    required this.state,
    required this.transactions,
    this.onDismissed,
    this.currency,
  });

  final AppState state;
  final List<MoneyTransaction> transactions;

  /// Swipe left deletes when given.
  final ValueChanged<MoneyTransaction>? onDismissed;

  /// Day totals in this currency (one account's list); null = main currency.
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    DateTime? day;
    var dayTxs = <MoneyTransaction>[];

    void flush() {
      if (day == null) return;
      children.add(
        _DayHeader(state: state, day: day, txs: dayTxs, currency: currency),
      );
      for (final t in dayTxs) {
        final tile = TransactionTile(state: state, tx: t, showTime: true);
        final remove = onDismissed;
        children.add(
          remove == null
              ? tile
              : Dismissible(
                  key: ValueKey(t.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    child: const Icon(Icons.delete_outline),
                  ),
                  onDismissed: (_) => remove(t),
                  child: tile,
                ),
        );
      }
    }

    for (final t in transactions) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      if (d != day) {
        flush();
        day = d;
        dayTxs = [];
      }
      dayTxs.add(t);
    }
    flush();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.state,
    required this.day,
    required this.txs,
    this.currency,
  });

  final AppState state;
  final DateTime day;
  final List<MoneyTransaction> txs;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final label = day == today
        ? l.today
        : day == today.subtract(const Duration(days: 1))
        ? l.yesterday
        : day.year == today.year
        ? DateFormat('d MMMM, EEE', l.localeName).format(day)
        : DateFormat.yMMMMd(l.localeName).format(day);

    // Spent and earned that day; transfers between accounts don't count.
    var total = 0;
    var counted = false;
    for (final t in txs) {
      if (t.isTransfer) continue;
      final minor = currency == null
          ? state.mainAmountOf(t)
          : state.convert(
              t.amountMinor,
              state.accountCurrency(t.accountId),
              currency!,
            );
      if (minor == null) continue;
      total += t.type == TxType.income ? minor : -minor;
      counted = true;
    }

    final muted = theme.colorScheme.onSurfaceVariant;
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 2),
      padding: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (counted && total != 0)
            Text(
              Money.format(
                total,
                currency: currency ?? state.currency,
                sign: true,
              ),
              style: theme.textTheme.labelMedium?.copyWith(color: muted),
            ),
        ],
      ),
    );
  }
}
