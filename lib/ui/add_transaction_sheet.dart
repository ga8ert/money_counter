import 'package:flutter/material.dart';

import '../core/currency.dart';
import '../core/money.dart';
import '../data/models/app_category.dart';
import '../data/models/money_transaction.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'category_editor.dart';
import 'widgets/amount_field.dart';
import 'widgets/picker_row.dart';

Future<void> showAddTransactionSheet(
  BuildContext context,
  AppState state, {
  TxType type = TxType.expense,

  /// Open on the transfer tab (between own accounts).
  bool transfer = false,

  /// Account to start with (the source of a transfer).
  String? accountId,

  /// Target account to start a transfer with.
  String? toAccountId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddTransactionSheet(
      state: state,
      initialType: type,
      initialTransfer: transfer,
      initialAccountId: accountId,
      initialToId: toAccountId,
    ),
  );
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet({
    required this.state,
    required this.initialType,
    required this.initialTransfer,
    this.initialAccountId,
    this.initialToId,
  });

  final AppState state;
  final TxType initialType;
  final bool initialTransfer;
  final String? initialAccountId;
  final String? initialToId;

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  final _amount = TextEditingController();
  final _note = TextEditingController();

  /// What arrives on the target account, when its currency differs.
  final _received = TextEditingController();

  late TxType _type = widget.initialType;
  late bool _transfer = widget.initialTransfer;
  late String _accountId = _initialAccount();
  String? _categoryId;

  /// Target account of a transfer (_accountId is the source).
  late String? _toId =
      widget.initialToId != null && widget.initialToId != _accountId
      ? widget.initialToId
      : _otherAccount(_accountId);

  String _initialAccount() {
    final s = widget.state;
    final wanted = s.accountById(widget.initialAccountId)?.id;
    if (wanted != null) return wanted;
    // Topping up a wallet: start from an account that is not that wallet.
    final to = widget.initialToId;
    if (to != null && s.defaultAccountId == to) {
      for (final a in s.accounts) {
        if (a.id != to) return a.id;
      }
    }
    return s.defaultAccountId;
  }

  /// Currency the amount is typed in. Follows the chosen account until the
  /// user picks another one by hand.
  late String _currency = widget.state.accountCurrency(_accountId);
  bool _currencyPicked = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _received.dispose();
    super.dispose();
  }

  String? _otherAccount(String id) {
    for (final a in widget.state.accounts) {
      if (a.id != id) return a.id;
    }
    return null;
  }

  String? get _toCurrency =>
      _toId == null ? null : widget.state.accountCurrency(_toId);

  /// Target account kept in another currency than the amount is typed in.
  bool get _crossCurrency =>
      _transfer && _toCurrency != null && _toCurrency != _currency;

  /// Amount converted into the target account at today's rate.
  int? get _receivedEstimate {
    final minor = _amountMinor, to = _toCurrency;
    if (minor == null || to == null) return null;
    return widget.state.convert(minor, _currency, to);
  }

  int? get _receivedMinor => _crossCurrency
      ? Money.parseToMinor(_received.text) ?? _receivedEstimate
      : null;

  CategoryKind get _kind =>
      _type == TxType.income ? CategoryKind.income : CategoryKind.expense;

  int? get _amountMinor => Money.parseToMinor(_amount.text);

  bool get _valid => _transfer
      ? _amountMinor != null &&
            _toId != null &&
            _toId != _accountId &&
            (!_crossCurrency || _receivedMinor != null)
      : _amountMinor != null && _categoryId != null;

  void _selectAccount(String id) => setState(() {
    _accountId = id;
    if (!_currencyPicked) _currency = widget.state.accountCurrency(id);
    if (_toId == id) _toId = _otherAccount(id);
  });

  Future<void> _newCategory() async {
    final id = await showCategoryEditor(context, widget.state, kind: _kind);
    if (id != null && mounted) setState(() => _categoryId = id);
  }

  Future<void> _save() async {
    if (_transfer) return _saveTransfer();
    final minor = _amountMinor;
    if (minor == null || _categoryId == null) return;
    final note = _note.text.trim();
    await widget.state.addManual(
      amountMinor: minor,
      type: _type,
      accountId: _accountId,
      categoryId: _categoryId,
      note: note.isEmpty ? null : note,
      currency: _currency,
    );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _saveTransfer() async {
    final minor = _amountMinor, to = _toId;
    if (minor == null || to == null) return;
    final note = _note.text.trim();
    final ok = await widget.state.addTransfer(
      fromId: _accountId,
      toId: to,
      amountMinor: minor,
      currency: _currency,
      receivedMinor: _receivedMinor,
      note: note.isEmpty ? null : note,
    );
    if (ok && mounted) Navigator.pop(context);
  }

  Widget _accountChips(
    String? selected,
    ValueChanged<String> onSelected, {
    String? disabled,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final l = context.l10n;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final a in widget.state.accounts)
          ChoiceChip(
            avatar: Icon(
              a.icon,
              size: 16,
              color: selected == a.id ? scheme.onPrimary : scheme.onSurface,
            ),
            label: Text(a.displayName(l)),
            selected: selected == a.id,
            onSelected: a.id == disabled ? null : (_) => onSelected(a.id),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final state = widget.state;

    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final cats = state.categoriesOf(_kind);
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
                SegmentedButton<TxType?>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: TxType.expense,
                      label: Text(l.expense),
                    ),
                    ButtonSegment(value: TxType.income, label: Text(l.income)),
                    // null = transfer between own accounts.
                    ButtonSegment(value: null, label: Text(l.transfer)),
                  ],
                  selected: {_transfer ? null : _type},
                  onSelectionChanged: (s) => setState(() {
                    _transfer = s.first == null;
                    if (_transfer) return;
                    _type = s.first!;
                    // Категорія іншого типу більше не підходить.
                    final c = state.categoryById(_categoryId);
                    if (c != null && c.kind != _kind) _categoryId = null;
                  }),
                ),
                const SizedBox(height: 20),
                AmountCurrencyField(
                  controller: _amount,
                  autofocus: true,
                  currency: _currency,
                  onCurrencyChanged: (c) => setState(() {
                    _currency = c;
                    _currencyPicked = true;
                  }),
                  textStyle: theme.textTheme.displayMedium,
                  onChanged: (_) => setState(() {}),
                ),
                if (_transfer) ...[
                  const SizedBox(height: 16),
                  Text(l.fromAccount, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  _accountChips(_accountId, _selectAccount),
                  const SizedBox(height: 16),
                  Text(l.toAccount, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  _accountChips(
                    _toId,
                    (id) => setState(() => _toId = id),
                    disabled: _accountId,
                  ),
                  if (_crossCurrency) ...[
                    const SizedBox(height: 16),
                    Text(l.received, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _received,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            style: theme.textTheme.headlineSmall,
                            decoration: InputDecoration(
                              isDense: true,
                              // Today's rate, unless typed in by hand.
                              hintText: switch (_receivedEstimate) {
                                final v? => (v / 100).toStringAsFixed(2),
                                null => '0',
                              },
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${currencySymbol(_toCurrency!)} $_toCurrency',
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  ],
                ] else ...[
                  const SizedBox(height: 16),
                  Text(l.category, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in cats)
                        ChoiceChip(
                          avatar: ColorDot(color: state.categoryColor(c)),
                          label: Text(c.displayName(l)),
                          selected: _categoryId == c.id,
                          onSelected: (_) => setState(() => _categoryId = c.id),
                        ),
                      ActionChip(
                        avatar: Icon(
                          Icons.add,
                          size: 16,
                          color: scheme.onSurface,
                        ),
                        label: Text(l.newCategory),
                        onPressed: _newCategory,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(l.account, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 8),
                  _accountChips(_accountId, _selectAccount),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _note,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(hintText: l.noteHint),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _valid ? _save : null,
                    child: Text(l.save),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
