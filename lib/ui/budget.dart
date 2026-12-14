import 'package:flutter/material.dart';

import '../core/money.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';

/// Home screen: how much can be spent today, or an offer to set a budget.
class SafeToSpendCard extends StatelessWidget {
  const SafeToSpendCard({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final cur = state.currency;
    final s = state.safeToSpend();

    if (s == null) {
      return Center(
        child: TextButton.icon(
          onPressed: () => showBudgetDialog(context, state),
          icon: const Icon(Icons.track_changes_outlined, size: 18),
          label: Text(l.setBudget),
        ),
      );
    }

    final over = s.today < 0;
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showBudgetDialog(context, state),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            children: [
              Text(
                over ? l.overToday : l.safeToday,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  Money.format(s.today, currency: cur),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                s.monthLeft < 0
                    ? l.budgetMonthOver(
                        Money.format(-s.monthLeft, currency: cur),
                      )
                    : l.budgetPerDay(
                        Money.format(
                          s.perDay < 0 ? 0 : s.perDay,
                          currency: cur,
                        ),
                        Money.format(s.monthLeft, currency: cur),
                      ),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sets, changes or removes the monthly budget (in the main currency).
Future<void> showBudgetDialog(BuildContext context, AppState state) async {
  final result = await showDialog<int?>(
    context: context,
    builder: (_) => _BudgetDialog(state: state),
  );
  if (result == null) return;
  await state.setMonthlyBudget(result == 0 ? null : result);
}

/// Pops the new budget in minor units, 0 to remove it, null to cancel.
/// Owns its text controller, so it lives exactly as long as the dialog
/// (including the closing animation).
class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.state});

  final AppState state;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  static String _units(int minor) => (minor ~/ 100).toString();

  late final int? _current = widget.state.monthlyBudget;
  late final int? _suggested = widget.state.suggestedBudget;
  late final _c = TextEditingController(
    text: _current == null ? '' : _units(_current),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cur = widget.state.currency;
    final minor = Money.parseToMinor(_c.text);
    final suggested = _suggested;
    return AlertDialog(
      title: Text(l.monthlyBudget),
      // Scrolls rather than overflows with the keyboard on a small screen.
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.budgetNote, style: theme.textTheme.bodySmall),
            const SizedBox(height: 16),
            TextField(
              controller: _c,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(suffixText: cur),
              onChanged: (_) => setState(() {}),
            ),
            if (suggested != null) ...[
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                ),
                onPressed: () => setState(() => _c.text = _units(suggested)),
                child: Text(
                  l.budgetSuggestion(Money.format(suggested, currency: cur)),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (_current != null)
          TextButton(
            onPressed: () => Navigator.pop(context, 0),
            child: Text(l.removeBudget),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: minor == null || minor <= 0
              ? null
              : () => Navigator.pop(context, minor),
          child: Text(l.save),
        ),
      ],
    );
  }
}
