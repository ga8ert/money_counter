import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/money.dart';
import '../data/models/app_category.dart';
import '../data/models/money_transaction.dart';
import '../l10n/l10n.dart';
import '../state/app_state.dart';
import 'category_editor.dart';
import 'widgets/picker_row.dart';

Future<void> openTransactionScreen(
  BuildContext context,
  AppState state,
  String id,
) => Navigator.of(context).push(
  MaterialPageRoute<void>(
    builder: (_) => TransactionScreen(state: state, id: id),
  ),
);

/// One transaction in full: amount, category, account, date, shop, where it
/// came from and the note. Changes are saved as soon as they are made.
class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key, required this.state, required this.id});

  final AppState state;
  final String id;

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late final _note = TextEditingController(text: _tx?.note ?? '');

  AppState get _state => widget.state;

  MoneyTransaction? get _tx {
    for (final t in _state.transactions) {
      if (t.id == widget.id) return t;
    }
    return null;
  }

  @override
  void dispose() {
    _saveNote();
    _note.dispose();
    super.dispose();
  }

  void _saveNote() {
    final tx = _tx;
    if (tx == null) return;
    final next = tx.withNote(_note.text);
    if (next.note != tx.note) _state.updateTransaction(next);
  }

  Future<void> _setCategory(MoneyTransaction tx, String id) async {
    if (id != tx.categoryId) await _state.setTransactionCategory(tx, id);
  }

  Future<void> _newCategory(MoneyTransaction tx, CategoryKind kind) async {
    final id = await showCategoryEditor(context, _state, kind: kind);
    if (id != null && mounted) await _setCategory(tx, id);
  }

  Future<void> _setAccount(MoneyTransaction tx, String id) async {
    if (id == tx.accountId) return;
    final ok = await _state.moveTransaction(tx, id);
    if (!ok && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.noRateToMove)));
    }
  }

  Future<void> _pickDate(MoneyTransaction tx) async {
    final day = await showDatePicker(
      context: context,
      initialDate: tx.date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (day == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(tx.date),
    );
    final t = time ?? TimeOfDay.fromDateTime(tx.date);
    await _state.updateTransaction(
      tx.copyWith(
        date: DateTime(day.year, day.month, day.day, t.hour, t.minute),
      ),
    );
  }

  Future<void> _delete(MoneyTransaction tx) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteTransactionTitle),
        content: tx.isTransfer ? Text(l.deleteTransferBody) : null,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    Navigator.pop(context);
    await _state.deleteTransaction(tx.id);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _state,
      builder: (context, _) {
        final tx = _tx;
        if (tx == null) return Scaffold(appBar: AppBar());
        return _build(context, tx);
      },
    );
  }

  Widget _build(BuildContext context, MoneyTransaction tx) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l = context.l10n;
    final state = _state;

    final category = state.categoryById(tx.categoryId);
    final account = state.accountById(tx.accountId);
    final kind = tx.type == TxType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final when =
        '${DateFormat.yMMMMd(l.localeName).format(tx.date)}, '
        '${DateFormat.Hm(l.localeName).format(tx.date)}';

    // For a transfer: the account the money left and the one it reached.
    // Someone else's top-up of a shared wallet: their account is not here.
    final other =
        state.transferCounterpart(tx)?.displayName(l) ?? tx.authorName ?? '—';
    final here = account?.displayName(l) ?? '—';
    final (from, to) = tx.type == TxType.expense
        ? (here, other)
        : (other, here);

    final title = tx.isTransfer
        ? l.transfer
        : tx.merchant ?? category?.displayName(l) ?? l.noCategory;

    final rows = <Widget>[
      if (tx.isTransfer) ...[
        _InfoRow(label: l.fromAccount, value: from),
        _InfoRow(label: l.toAccount, value: to),
      ] else ...[
        PickerRow<String>(
          label: l.category,
          value: category == null
              ? null
              : Choice(
                  leading: ColorDot(color: state.categoryColor(category)),
                  text: category.displayName(l),
                ),
          placeholder: l.choose,
          options: [
            for (final c in state.categoriesOf(kind))
              (
                c.id,
                Choice(
                  leading: ColorDot(color: state.categoryColor(c)),
                  text: c.displayName(l),
                ),
              ),
          ],
          selected: tx.categoryId,
          onSelected: (id) => _setCategory(tx, id),
          createLabel: l.newCategory,
          onCreate: () => _newCategory(tx, kind),
          borderRadius: BorderRadius.zero,
        ),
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
                Choice(leading: Icon(a.icon, size: 18), text: a.displayName(l)),
              ),
          ],
          selected: tx.accountId,
          onSelected: (id) => _setAccount(tx, id),
          borderRadius: BorderRadius.zero,
        ),
      ],
      _InfoRow(
        label: l.transactionDate,
        value: when,
        onTap: () => _pickDate(tx),
      ),
      if (tx.merchant != null) _InfoRow(label: l.merchant, value: tx.merchant!),
      if (account != null && account.isShared && tx.authorName != null)
        _InfoRow(label: l.addedBy, value: tx.authorName!),
      _InfoRow(
        label: l.source,
        value: switch (tx.source) {
          TxSource.manual => l.sourceManual,
          TxSource.shortcut => l.sourceShortcut,
          TxSource.imported => l.sourceImported,
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(tx),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Text(
            tx.isTransfer
                ? l.transfer
                : tx.type == TxType.income
                ? l.income
                : l.expense,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 4),
          Text(
            Money.format(
              tx.signedMinor,
              currency: state.accountCurrency(tx.accountId),
              sign: true,
            ),
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: 4),
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: 24),
          // Same bordered block as the payment dialog.
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                    rows[i],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(hintText: l.noteHint),
            onTapOutside: (_) {
              FocusScope.of(context).unfocus();
              _saveNote();
            },
            onEditingComplete: () {
              FocusScope.of(context).unfocus();
              _saveNote();
            },
          ),
        ],
      ),
    );
  }
}

/// "Label ........ Value", tappable when [onTap] is set.
class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 48,
        child: Padding(
          padding: EdgeInsets.only(left: 14, right: onTap == null ? 14 : 8),
          child: Row(
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.unfold_more,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
