import '../data/models/money_transaction.dart';

/// One person's standing in a shared wallet, in the wallet's currency.
class MemberBalance {
  const MemberBalance({
    required this.id,
    required this.name,
    required this.deposited,
    required this.share,
    required this.settled,
    this.toppedUp = 0,
    this.spent = 0,
  });

  final String id;
  final String name;

  /// Put into the wallet: incomes they added (top-ups included) minus what
  /// they took out to their own accounts. The start balance counts as the
  /// creator's.
  final int deposited;

  /// Their equal part of everything the wallet spent.
  final int share;

  /// Paid to (+) or received from (−) other members directly.
  final int settled;

  /// Shared pot view: what they put in (incomes, top-ups and, for the
  /// creator, the start balance) and what they took from the wallet
  /// (their expenses, money moved out included).
  final int toppedUp;
  final int spent;

  /// What is theirs in the wallet: above zero they put in more than their
  /// part, below zero they owe that much.
  int get balance => deposited - share + settled;
}

/// "[fromId] gives [toId] [amount]" to even things out.
class Debt {
  const Debt(this.fromId, this.toId, this.amount);

  final String fromId;
  final String toId;
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is Debt &&
      other.fromId == fromId &&
      other.toId == toId &&
      other.amount == amount;

  @override
  int get hashCode => Object.hash(fromId, toId, amount);

  @override
  String toString() => 'Debt($fromId → $toId: $amount)';
}

/// Money handed over between members outside the wallet.
class Settlement {
  const Settlement({
    required this.id,
    required this.fromId,
    required this.toId,
    required this.amountMinor,
    required this.date,
  });

  final String id;
  final String fromId;
  final String toId;
  final int amountMinor;
  final DateTime date;
}

/// Splits a shared wallet between its members.
///
/// Every expense of the wallet is shared equally by all members. Incomes
/// count for whoever added them; money moved out to someone's own account
/// counts against them. Whoever's balance is below zero owes it: [debts]
/// says to whom, paying the largest creditors first.
({List<MemberBalance> members, List<Debt> debts}) sharedBalances({
  required Map<String, String> members,
  required List<MoneyTransaction> transactions,
  List<Settlement> settlements = const [],
  String? createdBy,
  int initialMinor = 0,
}) {
  // Everyone who appears anywhere takes part, even without a member record.
  final names = {...members};
  for (final t in transactions) {
    final a = t.authorId;
    if (a != null) names.putIfAbsent(a, () => t.authorName ?? '?');
  }
  for (final s in settlements) {
    names.putIfAbsent(s.fromId, () => '?');
    names.putIfAbsent(s.toId, () => '?');
  }
  if (createdBy != null) names.putIfAbsent(createdBy, () => '?');
  if (names.isEmpty) return (members: const [], debts: const []);

  final deposited = {for (final id in names.keys) id: 0};
  final settled = {for (final id in names.keys) id: 0};
  final toppedUp = {for (final id in names.keys) id: 0};
  final spentBy = {for (final id in names.keys) id: 0};
  var spent = 0;
  if (createdBy != null) {
    deposited[createdBy] = initialMinor;
    toppedUp[createdBy] = initialMinor;
  }
  for (final t in transactions) {
    final a = t.authorId;
    if (t.type == TxType.income) {
      if (a != null) {
        deposited[a] = deposited[a]! + t.amountMinor;
        toppedUp[a] = toppedUp[a]! + t.amountMinor;
      }
    } else {
      if (a != null) spentBy[a] = spentBy[a]! + t.amountMinor;
      if (t.isTransfer) {
        // Taken out to an own account.
        if (a != null) deposited[a] = deposited[a]! - t.amountMinor;
      } else {
        spent += t.amountMinor;
      }
    }
  }
  for (final s in settlements) {
    settled[s.fromId] = settled[s.fromId]! + s.amountMinor;
    settled[s.toId] = settled[s.toId]! - s.amountMinor;
  }

  // Equal parts; the cents that do not divide go to the first members.
  final ids = names.keys.toList()..sort();
  final base = spent ~/ ids.length, extra = spent % ids.length;
  final balances = [
    for (var i = 0; i < ids.length; i++)
      MemberBalance(
        id: ids[i],
        name: names[ids[i]]!,
        deposited: deposited[ids[i]]!,
        share: base + (i < extra ? 1 : 0),
        settled: settled[ids[i]]!,
        toppedUp: toppedUp[ids[i]]!,
        spent: spentBy[ids[i]]!,
      ),
  ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

  final owe = [
    for (final m in balances)
      if (m.balance < 0) [m.id, -m.balance],
  ]..sort((a, b) => (b[1] as int).compareTo(a[1] as int));
  final own = [
    for (final m in balances)
      if (m.balance > 0) [m.id, m.balance],
  ]..sort((a, b) => (b[1] as int).compareTo(a[1] as int));

  final debts = <Debt>[];
  var j = 0;
  for (final d in owe) {
    var left = d[1] as int;
    while (left > 0 && j < own.length) {
      final pay = left < (own[j][1] as int) ? left : own[j][1] as int;
      debts.add(Debt(d[0] as String, own[j][0] as String, pay));
      left -= pay;
      own[j][1] = (own[j][1] as int) - pay;
      if (own[j][1] == 0) j++;
    }
  }
  return (members: balances, debts: debts);
}
