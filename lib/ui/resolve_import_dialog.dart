import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../data/models/app_category.dart';
import '../data/models/money_transaction.dart';
import '../data/models/pending_import.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'category_editor.dart';
import 'widgets/amount_field.dart';
import 'widgets/picker_row.dart';

/// Asks which account and category a Wallet payment belongs to.
Future<void> showResolveImportDialog(
  BuildContext context,
  AppState state,
  PendingImport item,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => _ResolveImportDialog(state: state, item: item),
  );
}

class _ResolveImportDialog extends StatefulWidget {
  const _ResolveImportDialog({required this.state, required this.item});

  final AppState state;
  final PendingImport item;

  @override
  State<_ResolveImportDialog> createState() => _ResolveImportDialogState();
}

class _ResolveImportDialogState extends State<_ResolveImportDialog> {
  late final PendingImport _p = widget.item;
  late final _amount = TextEditingController(
    text: _p.amountMinor == null || _p.amountMinor == 0
        ? ''
        : (_p.amountMinor!.abs() / 100).toStringAsFixed(2),
  );

  late TxType _type = AppState.importType(_p);
  late String _accountId =
      widget.state.accountForImport(_p) ?? widget.state.defaultAccountId;
  late String? _categoryId = widget.state.categoryForImport(_p);
  bool _remember = true;

  /// Currency of the amount: what Wallet reported, else the account's;
  /// follows the account until picked by hand.
  late String _currency =
      _p.currency ?? widget.state.accountCurrency(_accountId);
  late bool _currencyPicked = _p.currency != null;

  void _selectAccount(String id) => setState(() {
    _accountId = id;
    if (!_currencyPicked) _currency = widget.state.accountCurrency(id);
  });

  Future<void> _newCategory() async {
    final id = await showCategoryEditor(context, widget.state, kind: _kind);
    if (id != null && mounted) setState(() => _categoryId = id);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  CategoryKind get _kind =>
      _type == TxType.income ? CategoryKind.income : CategoryKind.expense;

  int? get _amountMinor => Money.parseToMinor(_amount.text);

  bool get _valid => _amountMinor != null && _categoryId != null;

  void _setType(TxType t) => setState(() {
    _type = t;
    final c = widget.state.categoryById(_categoryId);
    if (c != null && c.kind != _kind) _categoryId = null;
  });

  Future<void> _save() async {
    final minor = _amountMinor;
    final categoryId = _categoryId;
    if (minor == null || categoryId == null) return;
    await widget.state.resolveImport(
      _p,
      amountMinor: minor,
      type: _type,
      accountId: _accountId,
      categoryId: categoryId,
      rememberCard: _remember,
      rememberMerchant: _remember,
      currency: _currency,
    );
    if (mounted) Navigator.pop(context);
  }

  Future<void> _discard() async {
    await widget.state.discardImport(_p.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final state = widget.state;
    final when = DateFormat.MMMd(l.localeName).add_Hm().format(_p.receivedAt);
    final account = state.accountById(_accountId);
    final category = state.categoryById(_categoryId);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Where it came from + close.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ['Wallet', ?_p.card, when].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _p.merchant ?? l.unknownMerchant,
                            style: theme.textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).closeButtonTooltip,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(
                      Icons.close,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    // Amount and its direction on one line.
                    Row(
                      children: [
                        Expanded(
                          child: AmountCurrencyField(
                            controller: _amount,
                            currency: _currency,
                            compact: true,
                            onCurrencyChanged: (c) => setState(() {
                              _currency = c;
                              _currencyPicked = true;
                            }),
                            textStyle: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 28,
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _TypeToggle(
                          value: _type,
                          expense: l.expense,
                          income: l.income,
                          onChanged: _setType,
                        ),
                      ],
                    ),
                    if (_p.amountMinor == null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          l.importAmountUnreadable(_p.rawAmount),
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                    const SizedBox(height: 16),
                    // Account and category: compact rows with menus.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: scheme.outlineVariant),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          PickerRow<String>(
                            label: l.account,
                            value: account == null
                                ? null
                                : Choice(
                                    leading: Icon(account.icon, size: 18),
                                    text: account.displayName(l),
                                  ),
                            placeholder: l.choose,
                            options: [
                              for (final a in state.accounts)
                                (
                                  a.id,
                                  Choice(
                                    leading: Icon(a.icon, size: 18),
                                    text: a.displayName(l),
                                  ),
                                ),
                            ],
                            selected: _accountId,
                            onSelected: _selectAccount,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                            ),
                          ),
                          Divider(height: 1, color: scheme.outlineVariant),
                          PickerRow<String>(
                            label: l.category,
                            value: category == null
                                ? null
                                : Choice(
                                    leading: ColorDot(
                                      color: state.categoryColor(category),
                                    ),
                                    text: category.displayName(l),
                                  ),
                            placeholder: l.choose,
                            options: [
                              for (final c in state.categories.where(
                                (c) => c.kind == _kind,
                              ))
                                (
                                  c.id,
                                  Choice(
                                    leading: ColorDot(
                                      color: state.categoryColor(c),
                                    ),
                                    text: c.displayName(l),
                                  ),
                                ),
                            ],
                            selected: _categoryId,
                            onSelected: (id) =>
                                setState(() => _categoryId = id),
                            createLabel: l.newCategory,
                            onCreate: _newCategory,
                            borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_p.card != null || _p.merchant != null)
                      _RememberToggle(
                        label: l.rememberChoice,
                        value: _remember,
                        onChanged: (v) => setState(() => _remember = v),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        TextButton(
                          onPressed: _discard,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.onSurfaceVariant,
                          ),
                          child: Text(l.discard),
                        ),
                        const Spacer(),
                        FilledButton(
                          onPressed: _valid ? _save : null,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 44),
                          ),
                          child: Text(l.save),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact two-option pill: Expense | Income.
class _TypeToggle extends StatelessWidget {
  const _TypeToggle({
    required this.value,
    required this.expense,
    required this.income,
    required this.onChanged,
  });

  final TxType value;
  final String expense;
  final String income;
  final ValueChanged<TxType> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    Widget segment(TxType t, String text) {
      final on = value == t;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(t),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: on ? scheme.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: on ? scheme.onPrimary : scheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment(TxType.expense, expense),
          segment(TxType.income, income),
        ],
      ),
    );
  }
}

/// Small "remember this" line: checkbox + muted text, whole row tappable.
class _RememberToggle extends StatelessWidget {
  const _RememberToggle({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              height: 28,
              child: Transform.scale(
                scale: 0.85,
                child: Checkbox(
                  value: value,
                  onChanged: (v) => onChanged(v ?? false),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}
