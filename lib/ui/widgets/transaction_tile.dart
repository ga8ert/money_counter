import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/money.dart';
import '../../data/models/money_transaction.dart';
import '../../l10n/l10n.dart';
import '../../state/app_state.dart';
import '../transaction_screen.dart';

/// One transaction row: category colour, merchant or category, account and
/// date (or time), amount in the account's currency. Tap opens it in full.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.state,
    required this.tx,
    this.showTime = false,
  });

  final AppState state;
  final MoneyTransaction tx;

  /// Time instead of date (when the list is already one day).
  final bool showTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final t = tx;
    final c = state.categoryById(t.categoryId);
    final when = showTime
        ? DateFormat.Hm(l.localeName).format(t.date)
        : DateFormat.MMMd(l.localeName).format(t.date);

    final acc = state.accountById(t.accountId);
    // In a shared wallet: who added it.
    final account = [
      acc?.displayName(l) ?? '',
      if (acc != null && acc.isShared && t.authorName != null) t.authorName!,
    ].join(' · ');
    final other =
        state.transferCounterpart(t)?.displayName(l) ??
        (t.isTransfer ? t.authorName : null);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: () => openTransactionScreen(context, state, t.id),
      leading: CircleAvatar(
        radius: 5,
        backgroundColor: c == null
            ? theme.colorScheme.outline
            : state.categoryColor(c),
      ),
      title: Text(
        t.isTransfer
            ? l.transfer
            : t.merchant ?? c?.displayName(l) ?? t.note ?? l.noCategory,
      ),
      subtitle: Text(
        // A transfer reads "from → to" on both of its halves.
        other == null
            ? '$account · $when'
            : t.type == TxType.expense
            ? '$account → $other · $when'
            : '$other → $account · $when',
        style: theme.textTheme.bodySmall,
      ),
      trailing: Text(
        // In the currency of the account it belongs to.
        Money.format(
          t.signedMinor,
          currency: state.accountCurrency(t.accountId),
          sign: true,
        ),
      ),
    );
  }
}
