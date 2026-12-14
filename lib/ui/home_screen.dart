import 'package:flutter/material.dart';

import '../core/money.dart';
import '../data/models/money_transaction.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'accounts_screen.dart';
import 'add_transaction_sheet.dart';
import 'budget.dart';
import 'categories_screen.dart';
import 'pending_imports_card.dart';
import 'resolve_import_dialog.dart';
import 'settings_screen.dart';
import 'widgets/transaction_list.dart';
import 'stats_screen.dart';

final _bigButton = ButtonStyle(
  minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
  textStyle: const WidgetStatePropertyAll(
    TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
  ),
);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final month = state.monthTotals;
        final cur = state.currency;

        return Scaffold(
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                // Top bar: just the icons, on the right.
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      tooltip: l.statistics,
                      onPressed: () => openStatsScreen(context, state),
                      icon: const Icon(Icons.calendar_month_outlined),
                    ),
                    IconButton(
                      tooltip: l.accounts,
                      onPressed: () => openAccountsScreen(context, state),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                    ),
                    IconButton(
                      tooltip: l.categories,
                      onPressed: () => openCategoriesScreen(context, state),
                      icon: const Icon(Icons.category_outlined),
                    ),
                    IconButton(
                      tooltip: l.settings,
                      onPressed: () => openSettingsScreen(context, state),
                      icon: const Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Balance block, centred. Tapping it opens the accounts.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => openAccountsScreen(context, state),
                  child: Column(
                    children: [
                      Text(l.totalBalance, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          Money.format(state.totalBalanceMinor, currency: cur),
                          style: theme.textTheme.displayMedium,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.monthSummary(
                          Money.format(month.income, currency: cur, sign: true),
                          Money.format(
                            -month.expense,
                            currency: cur,
                            sign: true,
                          ),
                        ),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                      if (state.currenciesMissingRate.isNotEmpty)
                        Text(
                          l.missingRate(state.currenciesMissingRate.join(', ')),
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SafeToSpendCard(state: state),
                const SizedBox(height: 20),
                // Two equal buttons across the width.
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => showAddTransactionSheet(
                          context,
                          state,
                          type: TxType.income,
                        ),
                        style: _bigButton,
                        icon: const Icon(Icons.add, size: 20),
                        label: Text(l.income),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showAddTransactionSheet(
                          context,
                          state,
                          type: TxType.expense,
                        ),
                        style: _bigButton,
                        icon: const Icon(Icons.remove, size: 20),
                        label: Text(l.expense),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                if (state.pendingImports.isNotEmpty) ...[
                  // Payments wait here; the dialog opens only on tap.
                  PendingImportsCard(
                    state: state,
                    onOpen: (p) => showResolveImportDialog(context, state, p),
                  ),
                  const SizedBox(height: 28),
                ],
                Text(l.history, style: theme.textTheme.bodySmall),
                if (state.transactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      l.noTransactions,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                TransactionList(
                  state: state,
                  transactions: state.transactions,
                  onDismissed: (t) => state.deleteTransaction(t.id),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
