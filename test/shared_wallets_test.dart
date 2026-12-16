import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_counter/core/shared_balances.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/services/shared_wallets.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// iCloud in memory: zone -> type -> record id -> fields.
class FakeCloud extends SharedWalletsApi {
  FakeCloud(this.user);

  String user;
  bool offline = false;
  final zones = <String, Map<String, Map<String, Map<String, Object?>>>>{};
  final owners = <String, String>{};
  int invites = 0;

  /// Zones iCloud does not list yet (just joined by a link).
  final unlisted = <String>{};
  void Function(CloudWalletRef ref)? joined;

  void _check() {
    if (offline) throw const CloudException('offline');
  }

  @override
  void listen(
    void Function() onChanged, {
    void Function(CloudWalletRef ref)? onJoined,
    void Function(String code, String? detail)? onJoinFailed,
  }) => joined = onJoined;

  @override
  Future<String?> userId() async => user;

  @override
  Future<List<CloudWalletRef>> list() async {
    _check();
    return [
      for (final z in zones.keys)
        if (!unlisted.contains(z)) CloudWalletRef(z, owners[z]!),
    ];
  }

  @override
  Future<CloudWalletRef> create({
    required String zone,
    required Map<String, Object?> wallet,
    required Map<String, Object?> member,
  }) async {
    _check();
    zones[zone] = {
      'Wallet': {
        'wallet': {...wallet, 'id': 'wallet'},
      },
      'Member': {member['id'] as String: member},
    };
    owners[zone] = '__defaultOwner__';
    return CloudWalletRef(zone, '__defaultOwner__');
  }

  @override
  Future<CloudSnapshot> fetch(CloudWalletRef ref) async {
    _check();
    final z = zones[ref.zone];
    if (z == null) throw const CloudException('gone');
    List<Map<String, Object?>> all(String type) => [
      for (final e in (z[type] ?? const {}).entries) {...e.value, 'id': e.key},
    ];
    return CloudSnapshot(
      wallet: z['Wallet']?['wallet'] ?? const {},
      members: all('Member'),
      entries: all('Entry'),
      settles: all('Settle'),
    );
  }

  @override
  Future<void> save(
    CloudWalletRef ref,
    String type,
    String id,
    Map<String, Object?> fields,
  ) async {
    _check();
    final z = zones[ref.zone];
    if (z == null) throw const CloudException('gone');
    final t = z.putIfAbsent(type, () => {});
    t[id] = {...?t[id], ...fields};
  }

  @override
  Future<void> delete(CloudWalletRef ref, String id) async {
    _check();
    final z = zones[ref.zone];
    if (z == null) return;
    for (final t in z.values) {
      t.remove(id);
    }
  }

  @override
  Future<void> invite(
    CloudWalletRef ref, {
    String? title,
    String? message,
  }) async {
    _check();
    invites++;
  }

  @override
  Future<void> leave(CloudWalletRef ref) async {
    _check();
    zones.remove(ref.zone);
  }
}

Future<AppState> _state(FakeCloud cloud) async {
  SharedPreferences.setMockInitialValues({
    'fx_rates_v1':
        '{"rates":{"EUR":50.0},"updatedAt":"2999-01-01T00:00:00.000"}',
  });
  final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
  await repo.init();
  return AppState(repo, cloud: cloud);
}

MoneyTransaction _tx(String author, TxType type, int amount, {String? tr}) =>
    MoneyTransaction(
      id: '$author$amount$type',
      amountMinor: amount,
      type: type,
      accountId: 'w',
      date: DateTime(2026),
      authorId: author,
      authorName: author,
      transferId: tr,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => initializeDateFormatting());

  group('sharedBalances', () {
    test('pot view: what each one topped up and spent', () {
      final r = sharedBalances(
        members: {'a': 'Ann', 'b': 'Bob'},
        transactions: [
          _tx('a', TxType.income, 4800, tr: 't1'),
          _tx('b', TxType.expense, 2000),
        ],
      );
      final ann = r.members.firstWhere((m) => m.id == 'a');
      final bob = r.members.firstWhere((m) => m.id == 'b');
      expect((ann.toppedUp, ann.spent), (4800, 0));
      expect((bob.toppedUp, bob.spent), (0, 2000));
    });

    test('expenses are split equally, top-ups count for their author', () {
      final r = sharedBalances(
        members: {'a': 'Ann', 'b': 'Bob'},
        transactions: [
          _tx('a', TxType.income, 1000, tr: 't1'),
          _tx('b', TxType.expense, 400),
        ],
      );
      final ann = r.members.firstWhere((m) => m.id == 'a');
      final bob = r.members.firstWhere((m) => m.id == 'b');
      expect((ann.deposited, ann.share, ann.balance), (1000, 200, 800));
      expect((bob.deposited, bob.share, bob.balance), (0, 200, -200));
      expect(r.debts, [const Debt('b', 'a', 200)]);
    });

    test('settling up evens things out', () {
      final r = sharedBalances(
        members: {'a': 'Ann', 'b': 'Bob'},
        transactions: [
          _tx('a', TxType.income, 1000),
          _tx('a', TxType.expense, 400),
        ],
        settlements: [
          Settlement(
            id: 's',
            fromId: 'b',
            toId: 'a',
            amountMinor: 200,
            date: DateTime(2026),
          ),
        ],
      );
      expect(r.debts, isEmpty);
      expect(r.members.map((m) => m.balance), [600, 0]);
    });

    test('taking money out counts against whoever took it', () {
      final r = sharedBalances(
        members: {'a': 'Ann', 'b': 'Bob', 'c': 'Cid'},
        transactions: [
          _tx('a', TxType.income, 900),
          _tx('b', TxType.income, 900),
          _tx('b', TxType.expense, 300, tr: 'out'),
          _tx('c', TxType.expense, 300),
        ],
        createdBy: 'c',
        initialMinor: 0,
      );
      final bal = {for (final m in r.members) m.id: m.balance};
      expect(bal, {'a': 800, 'b': 500, 'c': -100});
      expect(r.debts, [const Debt('c', 'a', 100)]);
    });
  });

  group('sync', () {
    test('opening an invitation link shows the wallet at once', () async {
      final cloud = FakeCloud('ann');
      final ann = await _state(cloud);
      await ann.setMySharedName('Ann');
      expect(
        await ann.createSharedWallet(name: 'Trip', currency: 'EUR'),
        isNull,
      );
      final zone = cloud.zones.keys.single;

      cloud.user = 'bob';
      cloud.unlisted.add(zone);
      final bob = await _state(cloud);
      bob.start();
      await bob.syncShared();
      expect(bob.accounts.where((a) => a.isShared), isEmpty);

      final joins = <SharedJoin>[];
      bob.sharedJoins.listen(joins.add);
      cloud.joined!(CloudWalletRef(zone, 'ann'));
      await pumpEventQueue();
      await bob.syncShared();
      await pumpEventQueue();
      expect(bob.accounts.where((a) => a.isShared).single.name, 'Trip');
      expect(joins.single.name, 'Trip');

      // Once iCloud lists it, it is an ordinary shared wallet.
      cloud.unlisted.clear();
      await bob.syncShared();
      expect(bob.accounts.where((a) => a.isShared), hasLength(1));
      bob.dispose();
      ann.dispose();
    });

    test('a wallet made on one phone is seen and changed on another', () async {
      final cloud = FakeCloud('ann');
      final ann = await _state(cloud);
      await ann.setMySharedName('Ann');
      expect(
        await ann.createSharedWallet(name: 'Family', currency: 'UAH'),
        isNull,
      );
      final wallet = ann.accounts.firstWhere((a) => a.isShared);
      expect(wallet.isSharedOwner, isTrue);

      await ann.addManual(
        amountMinor: 5000,
        type: TxType.expense,
        accountId: wallet.id,
        categoryId: 'c_food',
      );
      await ann.syncShared();
      final zone = cloud.zones[wallet.sharedZone]!;
      expect(zone['Entry']!.values.single['authorName'], 'Ann');

      // Bob's phone: same iCloud data, another user.
      cloud.user = 'bob';
      final bob = await _state(cloud);
      await bob.setMySharedName('Bob');
      await bob.syncShared();
      final there = bob.accounts.firstWhere((a) => a.isShared);
      expect(there.name, 'Family');
      expect(bob.balanceOf(there.id), -5000);
      final tx = bob.transactions.firstWhere((t) => t.accountId == there.id);
      expect((tx.authorName, tx.categoryId), ('Ann', 'c_food'));
      // Joining adds Bob as a member for everyone.
      expect(cloud.zones[wallet.sharedZone]!['Member']!.keys, {'ann', 'bob'});

      // Bob tops it up from his card.
      expect(
        await bob.addTransfer(
          fromId: 'a_card',
          toId: there.id,
          amountMinor: 10000,
        ),
        isTrue,
      );
      await bob.syncShared();
      final debts = bob.sharedBalancesOf(there.id).debts;
      // Spent 50 together, Bob put in 100: Ann owes Bob 25.
      expect(debts, [const Debt('ann', 'bob', 2500)]);
    });

    test('changes made offline wait and are sent later', () async {
      final cloud = FakeCloud('ann');
      final s = await _state(cloud);
      await s.setMySharedName('Ann');
      await s.createSharedWallet(name: 'Trip', currency: 'EUR');
      final w = s.accounts.firstWhere((a) => a.isShared);

      cloud.offline = true;
      await s.addManual(
        amountMinor: 700,
        type: TxType.expense,
        accountId: w.id,
        categoryId: 'c_food',
      );
      await s.syncShared();
      expect(s.sharedError, 'offline');
      expect(s.balanceOf(w.id), -700); // kept here meanwhile
      expect(cloud.zones[w.sharedZone]!['Entry'], isNull);

      cloud.offline = false;
      await s.syncShared();
      expect(s.sharedError, isNull);
      expect(cloud.zones[w.sharedZone]!['Entry']!.length, 1);
      expect(s.balanceOf(w.id), -700);
    });

    test('a deleted wallet disappears; leaving removes it here', () async {
      final cloud = FakeCloud('ann');
      final s = await _state(cloud);
      await s.setMySharedName('Ann');
      await s.createSharedWallet(name: 'A', currency: 'UAH');
      await s.createSharedWallet(name: 'B', currency: 'UAH');
      final a = s.accounts.firstWhere((x) => x.name == 'A');
      final b = s.accounts.firstWhere((x) => x.name == 'B');

      cloud.zones.remove(a.sharedZone);
      await s.syncShared();
      expect(s.accountById(a.id), isNull);

      expect(await s.deleteAccount(b.id), isTrue);
      expect(s.accountById(b.id), isNull);
      expect(cloud.zones, isEmpty);
    });

    test('shared wallets are not in the exported backup', () async {
      final cloud = FakeCloud('ann');
      final s = await _state(cloud);
      await s.setMySharedName('Ann');
      await s.createSharedWallet(name: 'Family', currency: 'UAH');
      final bytes = String.fromCharCodes(s.exportBackup());
      expect(bytes.contains('sharedZone'), isFalse);
    });
  });
}
