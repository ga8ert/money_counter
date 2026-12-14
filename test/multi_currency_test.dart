import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/account.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/services/exchange_rates.dart';
import 'package:money_counter/services/wallet_inbox.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Hryvnias per unit, round numbers for easy maths.
const _rates = {'EUR': 50.0, 'PLN': 10.0, 'USD': 40.0};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('convertMinor', () {
    expect(convertMinor(10000, 'PLN', 'EUR', _rates), 2000); // 100 zł = €20
    expect(convertMinor(10000, 'EUR', 'UAH', _rates), 500000);
    expect(convertMinor(500000, 'UAH', 'EUR', _rates), 10000);
    expect(convertMinor(123, 'EUR', 'EUR', const {}), 123);
    expect(convertMinor(100, 'GBP', 'EUR', _rates), isNull);
  });

  test('parseNbuRates', () {
    final r = parseNbuRates(
      '[{"r030":840,"txt":"Долар США","rate":41.25,"cc":"USD",'
      '"exchangedate":"04.12.2026"},{"cc":"EUR","rate":48.1},{"cc":"X"}]',
    );
    expect(r, {'USD': 41.25, 'EUR': 48.1});
  });

  Future<(LocalRepository, AppState)> setUpState({
    Map<String, Object> prefs = const {},
    RatesFetcher? fetch,
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    final repo = LocalRepository(deviceLocale: const Locale('en', 'DE'));
    await repo.init();
    return (repo, AppState(repo, fetchRates: fetch ?? () async => _rates));
  }

  test('new accounts start in the main currency', () async {
    final (repo, _) = await setUpState();
    expect(repo.currency, 'EUR');
    expect(repo.accounts.every((a) => a.currency == 'EUR'), isTrue);
  });

  test('accounts from before currencies keep the old app currency', () async {
    final (repo, _) = await setUpState(
      prefs: {
        'currency_v1': 'UAH',
        'accounts_v1': jsonEncode([
          {'id': 'a_card', 'name': '', 'type': 'card', 'colorValue': 1},
        ]),
      },
    );
    expect(repo.accounts.single.currency, 'UAH');
  });

  test(
    'total converts counted foreign accounts into the main currency',
    () async {
      final (_, state) = await setUpState();
      await state.refreshRates();
      await state.saveAccount(
        const Account(
          id: 'pl',
          name: 'PKO',
          type: AccountType.card,
          colorValue: 0,
          currency: 'PLN',
          initialMinor: 50000, // 500 zł
        ),
      );
      await state.addManual(
        amountMinor: 10000, // €100 into the EUR card
        type: TxType.income,
        accountId: 'a_card',
        categoryId: 'c_salary',
      );

      expect(state.balanceOf('pl'), 50000); // own currency
      expect(state.balanceInMain('pl'), 10000); // €100
      expect(state.totalBalanceMinor, 20000); // €100 + €100
      expect(state.currenciesMissingRate, isEmpty);

      // Not counted -> not converted into the total.
      await state.setIncludeInTotal('pl', false);
      expect(state.totalBalanceMinor, 10000);
    },
  );

  test('month totals convert per account', () async {
    final (_, state) = await setUpState();
    await state.refreshRates();
    await state.saveAccount(
      const Account(
        id: 'pl',
        name: 'PKO',
        type: AccountType.card,
        colorValue: 0,
        currency: 'PLN',
      ),
    );
    await state.addManual(
      amountMinor: 5000, // 50 zł = €10
      type: TxType.expense,
      accountId: 'pl',
      categoryId: 'c_food',
    );
    expect(state.transactions.single.currency, 'PLN');
    expect(state.monthTotals.expense, 1000);
  });

  test('no rates yet: foreign account left out and reported', () async {
    final (_, state) = await setUpState(
      fetch: () async => throw Exception('offline'),
    );
    await state.refreshRates(); // fails silently
    await state.saveAccount(
      const Account(
        id: 'pl',
        name: 'PKO',
        type: AccountType.card,
        colorValue: 0,
        currency: 'PLN',
        initialMinor: 50000,
      ),
    );
    expect(state.totalBalanceMinor, 0);
    expect(state.currenciesMissingRate, {'PLN'});
  });

  test('rates are cached and not refetched while fresh', () async {
    var calls = 0;
    final (_, state) = await setUpState(
      fetch: () async {
        calls++;
        return _rates;
      },
    );
    await state.refreshRates();
    await state.refreshRates();
    expect(calls, 1);

    final reopened = LocalRepository(deviceLocale: const Locale('en', 'DE'));
    await reopened.init();
    expect(reopened.uahRates['PLN'], 10.0);
  });

  test(
    'Wallet payment in another currency is booked in the account one',
    () async {
      final (repo, state) = await setUpState();
      await state.refreshRates();
      await repo.addPendingImports([
        decodeInboxItem({
          'id': 'p',
          'amount': '100,00 zł',
          'merchant': 'Żabka',
          'receivedAt': '2026-12-04T12:00:00Z',
        }),
      ]);
      await state.resolveImport(
        state.pendingImports.single,
        amountMinor: 10000,
        type: TxType.expense,
        accountId: 'a_card', // EUR
        categoryId: 'c_food',
      );
      final t = state.transactions.single;
      expect(t.currency, 'EUR');
      expect(t.amountMinor, 2000); // 100 zł = €20
    },
  );
}
