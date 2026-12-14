import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/account.dart';
import 'package:money_counter/data/models/app_category.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/services/mm_backup.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object?> _link(
  String entity,
  String type,
  String other, {
  int removed = 0,
}) => {
  'entityType': 'x',
  'entityUid': entity,
  'otherType': type,
  'otherUid': other,
  'isRemoved': removed,
};

/// A small backup in the other app's shape: two EUR accounts and a PLN one.
MmRows _rows() => {
  'account': [
    {
      'uid': 'main',
      'title': 'Card',
      'icon': 'cards',
      'color': 0xFF112233,
      'currencyCode': 'EUR',
      'ignoreInBalance': 0,
      'isRemoved': 0,
      'position': 0,
    },
    {
      'uid': 'cash',
      'title': 'Cash',
      'icon': 'cash',
      'color': 0xFF445566,
      'currencyCode': 'EUR',
      'ignoreInBalance': 0,
      'isRemoved': 0,
      'position': 1,
    },
    {
      'uid': 'pln',
      'title': 'Zloty',
      'icon': 'zcash',
      'color': 0xFF778899,
      'currencyCode': 'PLN',
      'ignoreInBalance': 1,
      'isRemoved': 0,
      'position': 2,
    },
  ],
  'account_balance': [
    // Card: 100.00 start + 50.00 salary - 12.50 food - 20.00 transfer
    {'uid': 'main', 'value': 11750},
    {'uid': 'cash', 'value': 2000},
    {'uid': 'pln', 'value': 0},
  ],
  'category': [
    {'uid': 'DefaultProducts', 'title': '', 'type': 'Expense', 'position': 1},
    {'uid': 'mine', 'title': 'Coffee', 'type': 'Expense', 'position': 0},
    {'uid': 'DefaultSalary', 'title': '', 'type': 'Income', 'position': 0},
    {'uid': 'gone', 'title': 'Old', 'type': 'Expense', 'isRemoved': 1},
  ],
  'transaction': [
    {
      'uid': 't1',
      'type': 'Income',
      'amountInAccountCurrency': 5000,
      'date': '2026-11-01',
      'created': '2026-11-01T09:00:00.000Z',
      'isRemoved': 0,
    },
    {
      // Paid in the account's own currency: only the real amount is set.
      'uid': 't2',
      'type': 'Expense',
      'amountInAccountCurrency': null,
      'amountInRealCurrency': 1250,
      'realCurrencyCode': 'EUR',
      'date': '2026-11-02',
      'comment': ' lunch ',
      'isRemoved': 0,
    },
    {
      // PLN paid from a PLN account, same shape.
      'uid': 't3',
      'type': 'Expense',
      'amountInRealCurrency': 4000,
      'realCurrencyCode': 'PLN',
      'date': '2026-11-03',
      'isRemoved': 0,
    },
    {
      'uid': 'deleted',
      'type': 'Expense',
      'amountInAccountCurrency': 999,
      'date': '2026-11-03',
      'isRemoved': 1,
    },
  ],
  'transfer': [
    {
      'uid': 'tr1',
      'fromAmount': 2000,
      'fromCurrencyCode': 'EUR',
      'toAmount': null,
      'date': '2026-11-04',
      'isRemoved': 0,
    },
  ],
  'sync_link': [
    _link('t1', 'Account', 'main'),
    _link('t1', 'Category', 'DefaultSalary'),
    _link('t2', 'Account', 'main'),
    _link('t2', 'Category', 'DefaultProducts'),
    // A link that was replaced later.
    _link('t2', 'Account', 'cash', removed: 1),
    _link('t3', 'Account', 'pln'),
    _link('deleted', 'Account', 'main'),
    _link('tr1', 'FromAccount', 'main'),
    _link('tr1', 'ToAccount', 'cash'),
  ],
  'syncable_settings': [
    {'uid': 'defaultCurrencyCode', 'value': 'EUR'},
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('maps accounts, categories, transactions and transfers', () {
    final d = mapMmBackup(_rows());

    expect(d.mainCurrency, 'EUR');
    expect(d.transactionCount, 3);
    expect(d.transferCount, 1);

    final card = d.accounts.firstWhere((a) => a.id == 'mm_main');
    expect(card.type, AccountType.card);
    expect(card.currency, 'EUR');
    // Starting balance makes today's balance equal the backup's.
    expect(card.initialMinor, 10000);
    final zloty = d.accounts.firstWhere((a) => a.id == 'mm_pln');
    expect(zloty.includeInTotal, isFalse);
    expect(zloty.initialMinor, 4000);

    final names = {for (final c in d.categories) c.id: c.name};
    expect(names['mm_DefaultProducts'], 'Продукти');
    expect(names['mm_mine'], 'Coffee');
    expect(names.containsKey('mm_gone'), isFalse);
    expect(
      d.categories.firstWhere((c) => c.id == 'mm_DefaultSalary').kind,
      CategoryKind.income,
    );

    final t2 = d.transactions.firstWhere((t) => t.id == 'mm_t2');
    expect(t2.amountMinor, 1250);
    expect(t2.type, TxType.expense);
    expect(t2.accountId, 'mm_main');
    expect(t2.note, 'lunch');
    expect(d.transactions.any((t) => t.id == 'mm_deleted'), isFalse);

    final halves = d.transactions.where((t) => t.transferId == 'mm_tr1');
    expect(halves, hasLength(2));
    expect(
      {for (final t in halves) t.accountId: t.signedMinor},
      {'mm_main': -2000, 'mm_cash': 2000},
    );
  });

  Future<AppState> freshState() async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
    await repo.init();
    return AppState(repo);
  }

  test('replace: balances match, transfers stay out of totals', () async {
    final state = await freshState();
    await state.importBackup(mapMmBackup(_rows()), replace: true);

    expect(state.currency, 'EUR');
    expect(state.accounts.map((a) => a.id), ['mm_main', 'mm_cash', 'mm_pln']);
    expect(state.balanceOf('mm_main'), 11750);
    expect(state.balanceOf('mm_cash'), 2000);
    expect(state.balanceOf('mm_pln'), 0);

    final nov = state.totalsBetween(DateTime(2026, 11), DateTime(2026, 12));
    expect(nov.income, 5000);
    expect(nov.expense, 1250); // the transfer is not spending

    // Deleting one half removes the whole transfer.
    await state.deleteTransaction('mm_tr1_in');
    expect(state.transactions.where((t) => t.transferId != null), isEmpty);
  });

  test(
    'add: keeps existing data, a second import does not duplicate',
    () async {
      final state = await freshState();
      final before = state.accounts.length;
      await state.importBackup(mapMmBackup(_rows()), replace: false);
      await state.importBackup(mapMmBackup(_rows()), replace: false);

      expect(state.accounts.length, before + 3);
      expect(state.transactions.length, 5);
      expect(state.currency, 'UAH');
    },
  );
}
