import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/account.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:money_counter/ui/stats_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// EUR main currency, EUR card + PLN account (10 zł = €2), and a hidden
/// investment account that must not count.
Future<AppState> _seed() async {
  SharedPreferences.setMockInitialValues({});
  final repo = LocalRepository(deviceLocale: const Locale('en', 'DE'));
  await repo.init();
  await repo.saveRates(const {'EUR': 50.0, 'PLN': 10.0}, DateTime.now());
  final state = AppState(repo);
  await state.saveAccount(
    const Account(
      id: 'pl',
      name: 'PKO',
      type: AccountType.card,
      colorValue: 0,
      currency: 'PLN',
    ),
  );
  Future<void> add(
    int minor,
    TxType type,
    String account,
    String cat,
    DateTime date,
  ) => state.addManual(
    amountMinor: minor,
    type: type,
    accountId: account,
    categoryId: cat,
    date: date,
  );
  await add(10000, TxType.income, 'a_card', 'c_salary', DateTime(2026, 3, 1));
  await add(2500, TxType.expense, 'a_card', 'c_food', DateTime(2026, 3, 1, 9));
  await add(5000, TxType.expense, 'pl', 'c_food', DateTime(2026, 3, 1, 18));
  await add(1500, TxType.expense, 'a_card', 'c_fun', DateTime(2026, 3, 15));
  await add(999, TxType.expense, 'a_invest', 'c_fun', DateTime(2026, 3, 15));
  await add(4000, TxType.expense, 'a_card', 'c_home', DateTime(2026, 7, 2));
  return state;
}

void main() {
  test('day, month and year totals in the main currency', () async {
    final s = await _seed();
    final march = s.dailyTotals(2026, 3);
    expect(march, hasLength(31));
    // Day 1: €25 + 50 zł (= €10) spent, €100 earned.
    expect(march[0], (income: 10000, expense: 3500));
    // Day 15: investments are not counted.
    expect(march[14], (income: 0, expense: 1500));

    final year = s.monthlyTotals(2026);
    expect(year[2], (income: 10000, expense: 5000));
    expect(year[6], (income: 0, expense: 4000));
    expect(s.totalsBetween(DateTime(2026), DateTime(2027)), (
      income: 10000,
      expense: 9000,
    ));
  });

  test('expenses by category, largest first', () async {
    final s = await _seed();
    final r = s.expensesByCategory(DateTime(2026, 3), DateTime(2026, 4));
    expect(r.map((e) => e.categoryId), ['c_food', 'c_fun']);
    expect(r.first.amount, 3500);
  });

  test('transactions of one day', () async {
    final s = await _seed();
    expect(s.transactionsOn(DateTime(2026, 3, 1)), hasLength(3));
    expect(s.transactionsOn(DateTime(2026, 3, 15)), hasLength(1)); // no invest
  });

  testWidgets('stats open from home; day and year views work', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    late AppState state;
    await tester.runAsync(() async {
      state = await _seed();
      final now = DateTime.now();
      await state.addManual(
        amountMinor: 1234,
        type: TxType.expense,
        accountId: 'a_card',
        categoryId: 'c_food',
        date: DateTime(now.year, now.month, now.day, 10),
      );
    });

    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    expect(find.byType(StatsScreen), findsOneWidget);

    // Month view: donut + list. Only today's €12.34 is this month (the
    // seeded data is in 2026-03/07), so food is 100% of it.
    expect(find.text('Expenses by category'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);

    // Day view, then swipe to yesterday and back with "Today".
    await tester.tap(find.text('Day'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Today'), findsNothing);
    await tester.fling(find.byType(ListView), const Offset(400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsNothing);
    expect(find.text('No transactions this day'), findsOneWidget);
    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);

    // Year view, then into a month by tapping it.
    await tester.tap(find.text('Year'));
    await tester.pumpAndSettle();
    expect(find.text('${DateTime.now().year}'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Jan'), 200);
    await tester.tap(find.text('Jan'));
    await tester.pumpAndSettle();
    expect(find.text('January ${DateTime.now().year}'), findsOneWidget);
  });
}
