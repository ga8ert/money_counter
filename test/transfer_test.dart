import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/account.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({
    // Hryvnias per unit; fresh so nothing is fetched.
    'fx_rates_v1':
        '{"rates":{"EUR":50.0,"USD":40.0},"updatedAt":"2999-01-01T00:00:00.000"}',
  });
  final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
  await repo.init();
  return AppState(repo);
}

void main() {
  setUpAll(() => initializeDateFormatting());

  test('transfer moves money without counting as income or spending', () async {
    final s = await _state();
    final ok = await s.addTransfer(
      fromId: 'a_card',
      toId: 'a_cash',
      amountMinor: 10000,
    );
    expect(ok, isTrue);
    expect(s.balanceOf('a_card'), -10000);
    expect(s.balanceOf('a_cash'), 10000);
    final m = s.monthTotals;
    expect((m.income, m.expense), (0, 0));
    expect(s.transferCounterpart(s.transactions.first)?.id, isNotNull);

    expect(
      await s.addTransfer(fromId: 'a_card', toId: 'a_card', amountMinor: 1),
      isFalse,
    );
  });

  test('cross-currency: converted at the rate or as typed', () async {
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
    await s.addTransfer(fromId: 'a_card', toId: 'eur', amountMinor: 50000);
    expect(s.balanceOf('eur'), 1000); // 500 ₴ = 10 €
    await s.addTransfer(
      fromId: 'a_card',
      toId: 'eur',
      amountMinor: 50000,
      receivedMinor: 950,
    );
    expect(s.balanceOf('eur'), 1950);
  });

  testWidgets('transfer from the add sheet', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late AppState state;
    await tester.runAsync(() async => state = await _state());

    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Expense').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();
    expect(find.text('From account'), findsOneWidget);
    expect(find.text('To account'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '25');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(state.balanceOf('a_card'), -2500);
    expect(state.balanceOf('a_cash'), 2500);
    expect(find.text('Transfer'), findsWidgets);
  });
}
