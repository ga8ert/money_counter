import 'package:flutter/material.dart';

import '../core/money.dart';
import '../data/models/account.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'account_editor_sheet.dart';
import 'add_transaction_sheet.dart';
import 'shared_wallet_screen.dart';

Future<void> openAccountsScreen(BuildContext context, AppState state) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => AccountsScreen(state: state)),
    );

class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(title: Text(l.accounts)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(l.totalBalance, style: theme.textTheme.bodySmall),
            const SizedBox(height: 4),
            Text(
              Money.format(state.totalBalanceMinor, currency: state.currency),
              style: theme.textTheme.headlineMedium,
            ),
            if (state.currenciesMissingRate.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l.missingRate(state.currenciesMissingRate.join(', ')),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 24),
            for (final a in state.accounts) ...[
              _AccountRow(state: state, account: a),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
            ],
            const SizedBox(height: 24),
            // Outlined, side by side, like the buttons elsewhere in the app.
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showAccountEditor(context, state),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(l.addAccount),
                  ),
                ),
                if (state.accounts.length > 1) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => showAddTransactionSheet(
                        context,
                        state,
                        transfer: true,
                      ),
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: Text(l.transfer),
                    ),
                  ),
                ],
              ],
            ),
            // Shared wallets live in iCloud: iPhone only.
            if (state.sharedWalletsSupported) ...[
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => showCreateSharedWallet(context, state),
                icon: const Icon(Icons.group_add_outlined, size: 18),
                label: Text(l.newSharedWallet),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AccountRow extends StatelessWidget {
  const _AccountRow({required this.state, required this.account});

  final AppState state;
  final Account account;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final a = account;
    final muted = !a.includeInTotal;
    final mutedColor = theme.colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: () => a.isShared
          ? openSharedWalletScreen(context, state, a.id)
          : showAccountEditor(context, state, account: a),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Icon(a.icon, size: 22, color: muted ? mutedColor : null),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.displayName(l), style: theme.textTheme.titleMedium),
                  if (a.isShared)
                    Text(
                      '${l.sharedBadge} · '
                      '${l.sharedMembersCount(state.sharedBalancesOf(a.id).members.length)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  if (muted)
                    Text(l.excludedFromTotal, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Money.format(state.balanceOf(a.id), currency: a.currency),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: muted ? mutedColor : null,
                  ),
                ),
                // Foreign-currency account: what it adds to the total.
                if (a.currency != state.currency)
                  Text(switch (state.balanceInMain(a.id)) {
                    final v? =>
                      '≈ ${Money.format(v, currency: state.currency)}',
                    null => '≈ ? ${state.currency}',
                  }, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(width: 12),
            Switch(
              value: a.includeInTotal,
              onChanged: (v) => state.setIncludeInTotal(a.id, v),
            ),
          ],
        ),
      ),
    );
  }
}
