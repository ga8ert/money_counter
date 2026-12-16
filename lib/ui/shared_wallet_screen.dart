import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/currency.dart';
import '../core/money.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'add_transaction_sheet.dart';
import 'widgets/transaction_list.dart';

/// What to tell the user when iCloud said no.
String cloudErrorText(AppLocalizations l, String code) => switch (code) {
  'noAccount' => l.noICloud,
  'offline' => l.cloudOffline,
  _ => l.cloudFailed,
};

void _snack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

Future<void> openSharedWalletScreen(
  BuildContext context,
  AppState state,
  String accountId,
) {
  state.syncShared();
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SharedWalletScreen(state: state, accountId: accountId),
    ),
  );
}

/// Asks for a name and currency and creates a shared wallet in iCloud,
/// then opens it.
Future<void> showCreateSharedWallet(
  BuildContext context,
  AppState state,
) async {
  final id = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CreateSheet(state: state),
  );
  if (id != null && context.mounted) {
    await openSharedWalletScreen(context, state, id);
  }
}

class _CreateSheet extends StatefulWidget {
  const _CreateSheet({required this.state});

  final AppState state;

  @override
  State<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends State<_CreateSheet> {
  final _name = TextEditingController();
  late final _me = TextEditingController(text: widget.state.mySharedName);
  late String _currency = widget.state.currency;
  bool _busy = false;
  String? _error;

  bool get _valid =>
      _name.text.trim().isNotEmpty && _me.text.trim().isNotEmpty && !_busy;

  @override
  void dispose() {
    _name.dispose();
    _me.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final state = widget.state;
    setState(() {
      _busy = true;
      _error = null;
    });
    await state.setMySharedName(_me.text);
    final before = {for (final a in state.accounts) a.id};
    final error = await state.createSharedWallet(
      name: _name.text.trim(),
      currency: _currency,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = [
          cloudErrorText(context.l10n, error.code),
          ?error.message,
        ].join("\n");
      });
      return;
    }
    final created = state.accounts.where((a) => !before.contains(a.id));
    Navigator.pop(context, created.isEmpty ? null : created.first.id);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        0,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.newSharedWallet, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(l.sharedWalletIntro, style: theme.textTheme.bodySmall),
            const SizedBox(height: 20),
            TextField(
              controller: _name,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l.sharedWalletNameHint),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _me,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l.yourName,
                helperText: l.yourNameNote,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Text(l.currency, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in supportedCurrencies)
                  ChoiceChip(
                    label: Text('$code  ${currencySymbol(code)}'),
                    selected: _currency == code,
                    onSelected: (_) => setState(() => _currency = code),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _valid ? _create : null,
              child: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l.create),
            ),
          ],
        ),
      ),
    );
  }
}

/// One shared wallet: balance, members, who owes whom and its history.
class SharedWalletScreen extends StatelessWidget {
  const SharedWalletScreen({
    super.key,
    required this.state,
    required this.accountId,
  });

  final AppState state;
  final String accountId;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final account = state.accountById(accountId);
        if (account == null) return Scaffold(appBar: AppBar());
        final l = context.l10n;
        final theme = Theme.of(context);
        final cur = account.currency;
        final me = state.myCloudId;
        final (:members, :debts) = state.sharedBalancesOf(accountId);
        final settles = state.settlementsOf(accountId);
        final txs = [
          for (final t in state.transactions)
            if (t.accountId == accountId) t,
        ];
        String name(String id) {
          final n = state.memberName(accountId, id);
          return id == me ? l.youSuffix(n) : n;
        }

        final error = state.sharedError;
        return Scaffold(
          appBar: AppBar(
            title: Text(account.name),
            actions: [
              PopupMenuButton<String>(
                onSelected: (v) => switch (v) {
                  'rename' => _rename(context, account.name),
                  _ => _leave(context, account.isSharedOwner),
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'rename', child: Text(l.rename)),
                  PopupMenuItem(
                    value: 'leave',
                    child: Text(
                      account.isSharedOwner
                          ? l.deleteWalletForAll
                          : l.leaveWallet,
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: state.syncShared,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Center(
                  child: Text(
                    l.sharedMembersCount(members.length),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 4),
                Center(
                  child: Text(
                    Money.format(state.balanceOf(accountId), currency: cur),
                    style: theme.textTheme.headlineMedium,
                  ),
                ),
                if (error != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      cloudErrorText(l, error),
                      ?state.sharedErrorDetail,
                    ].join('\n'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _invite(context, account.name),
                        icon: const Icon(Icons.person_add_alt, size: 18),
                        label: Text(l.invite),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.accounts.length < 2
                            ? null
                            : () => showAddTransactionSheet(
                                context,
                                state,
                                transfer: true,
                                toAccountId: accountId,
                              ),
                        icon: const Icon(Icons.south_west, size: 18),
                        label: Text(l.topUp),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showAddTransactionSheet(
                          context,
                          state,
                          accountId: accountId,
                        ),
                        icon: const Icon(Icons.north_east, size: 18),
                        label: Text(l.expense),
                      ),
                    ),
                  ],
                ),
                if (state.mySharedName.isEmpty) ...[
                  const SizedBox(height: 16),
                  _NameCard(state: state),
                ],
                const SizedBox(height: 16),
                _Section(
                  title: l.members,
                  footer: l.sharedSplitNote,
                  children: [
                    for (final m in members)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(name(m.id)),
                        subtitle: Text(
                          l.memberSummary(
                            Money.format(m.deposited, currency: cur),
                            Money.format(m.share, currency: cur),
                          ),
                          style: theme.textTheme.bodySmall,
                        ),
                        trailing: Text(
                          Money.format(m.balance, currency: cur, sign: true),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                _Section(
                  title: l.debts,
                  children: [
                    if (debts.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(l.allSettled),
                      ),
                    for (final d in debts)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text('${name(d.fromId)} → ${name(d.toId)}'),
                        subtitle: Text(Money.format(d.amount, currency: cur)),
                        trailing: TextButton(
                          onPressed: () => _settle(
                            context,
                            fromId: d.fromId,
                            toId: d.toId,
                            from: name(d.fromId),
                            to: name(d.toId),
                            amount: d.amount,
                            currency: cur,
                          ),
                          child: Text(l.settleUp),
                        ),
                      ),
                    if (settles.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(l.settlements, style: theme.textTheme.bodySmall),
                      for (final s in settles)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            '${name(s.fromId)} → ${name(s.toId)}  '
                            '${Money.format(s.amountMinor, currency: cur)}',
                          ),
                          subtitle: Text(
                            DateFormat.yMMMd(l.localeName).format(s.date),
                          ),
                          trailing: IconButton(
                            tooltip: l.delete,
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () =>
                                state.deleteSettlement(accountId, s.id),
                          ),
                        ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                _Section(
                  title: l.history,
                  children: [
                    if (txs.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(l.noTransactions),
                      ),
                    TransactionList(
                      state: state,
                      transactions: txs,
                      currency: cur,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _invite(BuildContext context, String walletName) async {
    final l = context.l10n;
    final error = await state.inviteToSharedWallet(
      accountId,
      message: l.inviteMessage(walletName),
    );
    if (error != null && context.mounted) {
      _snack(
        context,
        [cloudErrorText(l, error.code), ?error.message].join("\n"),
      );
    }
  }

  Future<void> _settle(
    BuildContext context, {
    required String fromId,
    required String toId,
    required String from,
    required String to,
    required int amount,
    required String currency,
  }) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.settleUpTitle),
        content: Text(
          l.settleUpBody(from, to, Money.format(amount, currency: currency)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.settleUp),
          ),
        ],
      ),
    );
    if (ok == true) {
      await state.addSettlement(
        accountId,
        fromId: fromId,
        toId: toId,
        amountMinor: amount,
      );
    }
  }

  Future<void> _rename(BuildContext context, String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(current: current),
    );
    if (name != null) await state.renameSharedWallet(accountId, name);
  }

  Future<void> _leave(BuildContext context, bool owner) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(owner ? l.deleteWalletForAll : l.leaveWallet),
        content: Text(owner ? l.deleteSharedWalletBody : l.leaveWalletBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(owner ? l.delete : l.leaveWallet),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final error = await state.leaveSharedWallet(accountId);
    if (!context.mounted) return;
    if (error != null) {
      _snack(
        context,
        [cloudErrorText(l, error.code), ?error.message].join("\n"),
      );
    } else {
      Navigator.pop(context);
    }
  }
}

/// Pops the new name, or null. Owns its controller (see _BudgetDialog).
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.current});

  final String current;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _c = TextEditingController(text: widget.current);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.rename),
      content: TextField(
        controller: _c,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _c.text),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// Asks for the name the others will see, when none is set yet
/// (e.g. right after joining by a link).
class _NameCard extends StatefulWidget {
  const _NameCard({required this.state});

  final AppState state;

  @override
  State<_NameCard> createState() => _NameCardState();
}

class _NameCardState extends State<_NameCard> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _Section(
      title: l.yourName,
      footer: l.yourNameNote,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _c,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _c.text.trim().isEmpty
                  ? null
                  : () => widget.state.setMySharedName(_c.text),
              child: Text(l.save),
            ),
          ],
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children, this.footer});

  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            ...children,
            if (footer != null) ...[
              const SizedBox(height: 8),
              Text(footer!, style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
