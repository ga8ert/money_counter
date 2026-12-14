import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_counter/core/import_rules.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/account.dart';
import 'package:money_counter/data/models/app_category.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/l10n/l10n.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

late LocalRepository _repo;

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({
    'fx_rates_v1':
        '{"rates":{"EUR":50.0},"updatedAt":"2999-01-01T00:00:00.000"}',
  });
  _repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
  await _repo.init();
  return AppState(_repo);
}

void main() {
  setUpAll(() => initializeDateFormatting());

  test('a transaction\'s category changes only that transaction', () async {
    final s = await _state();
    final cats = s.categoriesOf(CategoryKind.expense);
    await s.setMerchantCategory(ruleKey('Silpo'), cats[0].id);
    await s.addFromShortcut(
      amountMinor: 1000,
      type: TxType.expense,
      merchant: 'Silpo',
      categoryId: cats[0].id,
    );
    await s.setTransactionCategory(s.transactions.first, cats[1].id);

    expect(s.transactions.first.categoryId, cats[1].id);
    expect(_repo.merchantRules[ruleKey('Silpo')], cats[0].id);
  });

  test('shops list: named as in payments, re-filed and forgotten', () async {
    final s = await _state();
    final cats = s.categoriesOf(CategoryKind.expense);
    await s.addFromShortcut(
      amountMinor: 100,
      type: TxType.expense,
      merchant: 'ATB Market',
    );
    await s.setMerchantCategory(ruleKey('ATB Market'), cats[0].id);
    await s.setMerchantCategory('gone', 'no_such_category');

    expect(s.merchants.map((m) => (m.name, m.category.id)), [
      ('ATB Market', cats[0].id),
    ]);
    await s.setMerchantCategory(ruleKey('ATB Market'), cats[1].id);
    expect(s.merchants.single.category.id, cats[1].id);
    await s.forgetMerchant(ruleKey('ATB Market'));
    expect(s.merchants, isEmpty);
  });

  test('moving to another account converts the amount', () async {
    final s = await _state();
    await s.saveAccount(
      const Account(
        id: 'eur',
        name: 'EUR',
        type: AccountType.card,
        colorValue: 0xFF000000,
        currency: 'EUR',
      ),
    );
    await s.addManual(
      amountMinor: 50000,
      type: TxType.expense,
      accountId: 'a_card',
    );
    expect(await s.moveTransaction(s.transactions.first, 'eur'), isTrue);
    final t = s.transactions.first;
    expect((t.accountId, t.amountMinor, t.currency), ('eur', 1000, 'EUR'));
  });

  test('a transfer keeps one date and note on both halves', () async {
    final s = await _state();
    await s.addTransfer(fromId: 'a_card', toId: 'a_cash', amountMinor: 100);
    final out = s.transactions.firstWhere((t) => t.type == TxType.expense);
    await s.updateTransaction(
      out.copyWith(date: DateTime(2026, 1, 2, 3, 4)).withNote('rent'),
    );
    for (final t in s.transactions) {
      expect((t.date, t.note), (DateTime(2026, 1, 2, 3, 4), 'rent'));
    }
  });

  testWidgets('tapping a row opens it and the category can be changed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late AppState state;
    late String other;
    await tester.runAsync(() async {
      state = await _state();
      final cats = state.categoriesOf(CategoryKind.expense);
      await state.addManual(
        amountMinor: 1234,
        type: TxType.expense,
        accountId: 'a_card',
        categoryId: cats.first.id,
      );
      other = cats[1].id;
    });

    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(ListTile).last);
    await tester.pumpAndSettle();
    expect(find.text('Added'), findsOneWidget);
    expect(find.text('By hand'), findsOneWidget);

    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    final name = state
        .categoryById(other)!
        .displayName(lookupAppLocalizations(const Locale('en')));
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();

    expect(state.transactions.first.categoryId, other);
  });

  testWidgets('settings screen opens the shops screen', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late AppState state;
    late String cat;
    await tester.runAsync(() async {
      state = await _state();
      cat = state.categoriesOf(CategoryKind.expense).first.id;
      await state.setMerchantCategory('silpo', cat);
    });

    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);

    await tester.ensureVisible(find.text('Shops'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Shops'));
    await tester.pumpAndSettle();
    expect(find.text('silpo'), findsOneWidget);
  });
}
