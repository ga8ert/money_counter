import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/services/home_widget_sync.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({
    'fx_rates_v1':
        '{"rates":{"EUR":50.0},"updatedAt":"2999-01-01T00:00:00.000"}',
  });
  final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
  await repo.init();
  return AppState(repo);
}

void main() {
  setUpAll(() => initializeDateFormatting());

  test('no budget, nothing to show', () async {
    final s = await _state();
    expect(s.safeToSpend(), isNull);
  });

  test('what is left is spread over the days left', () async {
    final s = await _state();
    await s.setMonthlyBudget(3100000); // 31 000 for December
    Future<void> spend(int minor, DateTime d) => s.addManual(
      amountMinor: minor,
      type: TxType.expense,
      accountId: 'a_card',
      categoryId: 'c_food',
      date: d,
    );
    await spend(100000, DateTime(2026, 12, 5));
    await spend(5000, DateTime(2026, 12, 11, 9));
    await spend(99999, DateTime(2026, 11, 30)); // last month: not counted
    await s.addTransfer(fromId: 'a_card', toId: 'a_cash', amountMinor: 70000);

    final r = s.safeToSpend(now: DateTime(2026, 12, 11, 18))!;
    // 21 days left (11th..31st): (31 000 − 1 000) / 21 = 1 428.57 a day.
    expect(r.perDay, 142857);
    expect(r.today, 142857 - 5000);
    expect(r.monthLeft, 3100000 - 105000);
    expect((r.spentToday, r.spentMonth), (5000, 105000));

    // Last day of the month: everything left is for today.
    final last = s.safeToSpend(now: DateTime(2026, 12, 31, 12))!;
    expect(last.today, 3100000 - 105000);
  });

  test('overspending shows below zero', () async {
    final s = await _state();
    await s.setMonthlyBudget(100000);
    await s.addManual(
      amountMinor: 150000,
      type: TxType.expense,
      accountId: 'a_card',
      categoryId: 'c_food',
      date: DateTime(2026, 12, 2),
    );
    final r = s.safeToSpend(now: DateTime(2026, 12, 2, 20))!;
    expect(r.today, lessThan(0));
    expect(r.monthLeft, -50000);
  });

  test('budget follows a change of the main currency', () async {
    final s = await _state();
    await s.setMonthlyBudget(5000000); // 50 000 UAH
    await s.setCurrency('EUR');
    expect(s.monthlyBudget, 100000); // 1 000 EUR at 50
  });

  test('the widget gets the raw figures', () async {
    final s = await _state();
    expect(buildWidgetData(s, const Locale('uk')).containsKey('safe'), isFalse);
    await s.setMonthlyBudget(1000000);
    final safe =
        buildWidgetData(s, const Locale('uk'))['safe'] as Map<String, Object?>;
    expect(safe['budget'], 1000000);
    expect(safe['currency'], 'UAH');
    expect(safe['label'], 'Можна витратити сьогодні');
  });

  testWidgets('budget set from the home screen; dialog closes cleanly', (
    tester,
  ) async {
    final s = (await tester.runAsync(_state))!;
    await tester.pumpWidget(SpendApp(state: s));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Set a monthly budget'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '3000');
    await tester.pump();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(s.monthlyBudget, 300000);
    expect(find.text('Safe to spend today'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
