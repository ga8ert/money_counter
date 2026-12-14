import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../data/models/account.dart';
import '../l10n/l10n.dart';
import '../services/file_import.dart';
import '../services/import_data.dart';
import '../state/app_state.dart';
import 'widgets/picker_row.dart';

/// Lets the user pick a file (a money app's backup, a bank statement or
/// any table of transactions), shows what is in it and imports it,
/// replacing or adding to what the app has.
Future<void> importBackupFlow(BuildContext context, AppState state) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;

  // Any file can be picked: the content decides how it is read.
  final file = await FilePicker.pickFile();
  if (file == null || !context.mounted) return;

  ImportData data;
  final closeProgress = _showProgress(context, l.importReading);
  try {
    data = await readImportFile(
      await file.readAsBytes(),
      fileName: file.name,
      fallbackCurrency: state.currency,
    );
  } catch (_) {
    closeProgress();
    messenger.showSnackBar(SnackBar(content: Text(l.importFailed)));
    return;
  }
  closeProgress();
  if (!context.mounted) return;

  final choice = await showDialog<_Choice>(
    context: context,
    builder: (context) => _ConfirmDialog(data: data, state: state),
  );
  if (choice == null || !context.mounted) return;

  if (choice.account case final a?) data = data.intoAccount(a);
  if (!choice.replace && data.fromTable) {
    // A table only names accounts and categories: reuse ones with the
    // same name instead of making copies.
    data = data.reuseExisting(
      accounts: state.accounts,
      categories: state.categories,
      accountName: (a) => a.displayName(l),
      categoryName: (c) => c.displayName(l),
    );
  }
  await state.importBackup(data, replace: choice.replace);
  messenger.showSnackBar(
    SnackBar(
      content: Text(l.importDone(data.transactionCount + data.transferCount)),
    ),
  );
}

/// Saves everything to a file the user picks a place for (Files, iCloud
/// Drive, another app). Importing that file restores it.
Future<void> exportBackupFlow(BuildContext context, AppState state) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = context.l10n;
  final day = DateFormat('yyyy-MM-dd').format(DateTime.now());
  try {
    final saved = await FilePicker.saveFile(
      fileName: 'Azix-$day.json',
      bytes: state.exportBackup(),
      mimeType: 'application/json',
      dialogTitle: l.exportData,
    );
    if (saved == null) return; // cancelled
    messenger.showSnackBar(SnackBar(content: Text(l.exportDone)));
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.exportFailed)));
  }
}

/// Replace or add, and for a single-account table the account to use
/// (null: a new one).
typedef _Choice = ({bool replace, Account? account});

/// Shows a blocking spinner; call the result to close it.
VoidCallback _showProgress(BuildContext context, String text) {
  final nav = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(
          children: [
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 20),
            Expanded(child: Text(text)),
          ],
        ),
      ),
    ),
  );
  return nav.pop;
}

class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog({required this.data, required this.state});

  final ImportData data;
  final AppState state;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  /// Existing account to put a single-account table into; null: new one.
  Account? _target;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final data = widget.data, state = widget.state;
    final fmt = DateFormat.yMMMd(l.localeName);
    final from = data.firstDate, to = data.lastDate;
    final currency = data.mainCurrency;

    // The account a table without an account column goes into.
    Account? single;
    for (final a in data.accounts) {
      if (a.id == data.singleAccountId) single = a;
    }
    // Only accounts in the same currency: amounts are not converted.
    final targets = single == null
        ? const <Account>[]
        : state.accounts.where((a) => a.currency == single!.currency).toList();

    Widget choice({
      required String title,
      required String note,
      required bool filled,
      required bool replace,
    }) {
      void done() =>
          Navigator.pop<_Choice>(context, (replace: replace, account: _target));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          filled
              ? FilledButton(onPressed: done, child: Text(title))
              : OutlinedButton(onPressed: done, child: Text(title)),
          const SizedBox(height: 6),
          Text(note, style: theme.textTheme.bodySmall),
        ],
      );
    }

    Choice accountChoice(Account? a) => a == null
        ? Choice(
            leading: const Icon(Icons.add, size: 18),
            text: l.importNewAccount(single!.name),
          )
        : Choice(leading: Icon(a.icon, size: 18), text: a.displayName(l));

    return AlertDialog(
      title: Text(l.importBackup),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.importSummary(
                data.accounts.length,
                data.categories.length,
                data.transactionCount,
                data.transferCount,
                from == null ? '—' : fmt.format(from),
                to == null ? '—' : fmt.format(to),
              ),
            ),
            if (data.skippedTransfers > 0) ...[
              const SizedBox(height: 8),
              Text(
                l.importSkippedTransfers(data.skippedTransfers),
                style: theme.textTheme.bodySmall,
              ),
            ],
            if (single != null && targets.isNotEmpty) ...[
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: scheme.outlineVariant),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: PickerRow<Account?>(
                  label: l.account,
                  value: accountChoice(_target),
                  placeholder: l.choose,
                  options: [
                    (null, accountChoice(null)),
                    for (final a in targets) (a, accountChoice(a)),
                  ],
                  selected: _target,
                  onSelected: (a) => setState(() => _target = a),
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ],
            const SizedBox(height: 20),
            // Replacing would delete the account chosen above.
            if (_target == null) ...[
              choice(
                title: l.importReplace,
                note: currency == null
                    ? l.importReplaceNoteKeep
                    : l.importReplaceNote(currency),
                filled: true,
                replace: true,
              ),
              const SizedBox(height: 16),
            ],
            choice(
              title: l.importAdd,
              note: l.importAddNote,
              filled: _target != null,
              replace: false,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
      ],
    );
  }
}
