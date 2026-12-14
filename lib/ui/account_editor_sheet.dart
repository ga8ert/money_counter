import 'package:flutter/material.dart';

import '../core/money.dart';
import '../data/models/account.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'widgets/amount_field.dart';

Future<void> showAccountEditor(
  BuildContext context,
  AppState state, {
  Account? account,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AccountEditor(state: state, account: account),
  );
}

class _AccountEditor extends StatefulWidget {
  const _AccountEditor({required this.state, this.account});

  final AppState state;
  final Account? account;

  @override
  State<_AccountEditor> createState() => _AccountEditorState();
}

class _AccountEditorState extends State<_AccountEditor> {
  final _name = TextEditingController();
  bool _nameFilled = false;

  /// Localized name shown for a built-in account that was never renamed.
  String? _defaultName;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_nameFilled) return;
    _nameFilled = true;
    final a = widget.account;
    if (a == null) return;
    if (a.name.isEmpty) _defaultName = a.displayName(context.l10n);
    _name.text = a.displayName(context.l10n);
  }

  late final TextEditingController _initial = TextEditingController(
    text: (widget.account == null || widget.account!.initialMinor == 0)
        ? ''
        : (widget.account!.initialMinor / 100).toStringAsFixed(2),
  );

  late AccountType _type = widget.account?.type ?? AccountType.card;
  late bool _include = widget.account?.includeInTotal ?? true;
  late String _currency = widget.account?.currency ?? widget.state.currency;

  bool get _isEdit => widget.account != null;

  @override
  void dispose() {
    _name.dispose();
    _initial.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    final state = widget.state;
    final acc = Account(
      id: widget.account?.id ?? state.newId(),
      // Keep a built-in account translatable unless the user renamed it.
      name: name == _defaultName ? '' : name,
      type: _type,
      // Accounts are monochrome in the UI; the field stays for old data.
      colorValue: widget.account?.colorValue ?? 0xFF111111,
      currency: _currency,
      initialMinor: Money.parseSignedToMinor(_initial.text) ?? 0,
      includeInTotal: _include,
      sortOrder: widget.account?.sortOrder ?? state.accounts.length,
    );
    await state.saveAccount(acc);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.deleteAccountTitle),
        content: Text(l.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await widget.state.deleteAccount(widget.account!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final canDelete = _isEdit && widget.state.accounts.length > 1;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isEdit ? l.account : l.newAccount,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              autofocus: !_isEdit,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(hintText: l.accountNameHint),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in AccountType.values)
                  ChoiceChip(
                    avatar: Icon(
                      t.icon,
                      size: 16,
                      color: _type == t
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                    ),
                    label: Text(t.label(l)),
                    selected: _type == t,
                    onSelected: (_) => setState(() => _type = t),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(l.initialBalanceHint, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            // Starting balance on the left, the account's currency on the
            // right.
            AmountCurrencyField(
              controller: _initial,
              currency: _currency,
              onCurrencyChanged: (c) => setState(() => _currency = c),
              signed: true,
              textStyle: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.includeInTotal),
              value: _include,
              onChanged: (v) => setState(() => _include = v),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                if (canDelete)
                  TextButton(
                    onPressed: _delete,
                    child: Text(
                      l.delete,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
                const Spacer(),
                FilledButton(onPressed: _save, child: Text(l.save)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
