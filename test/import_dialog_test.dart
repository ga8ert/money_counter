import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/services/wallet_inbox.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:money_counter/ui/accounts_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state(WidgetTester tester, {bool withPayment = false}) async {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  late AppState state;
  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
    await repo.init();
    if (withPayment) {
      await repo.addPendingImports([
        decodeInboxItem({
          'id': 'p1',
          'amount': '101',
          'merchant': 'Silpo',
          'card': 'MONO',
          'receivedAt': '2026-12-04T12:07:00Z',
        }),
      ]);
    }
    state = AppState(repo);
  });
  return state;
}

void main() {
  testWidgets('Wallet payment waits in the banner; tap -> dialog -> history', (
    tester,
  ) async {
    final state = await _state(tester, withPayment: true);
    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();

    const remember = 'Sort automatically next time';

    // Nothing pops up by itself: only the banner.
    expect(find.text(remember), findsNothing);
    expect(find.text('New from Wallet'), findsOneWidget);

    await tester.tap(find.text('Silpo'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text(remember), findsOneWidget);

    // Account is preselected, category is not: Save is off until chosen.
    expect(find.text('Card'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
          .onPressed,
      isNull,
    );

    // Category is a drop-down menu.
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'Food'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuItemButton), findsNothing); // menu closed

    // Account menu lists all accounts.
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'Cash'), findsOneWidget);
    await tester.tap(find.widgetWithText(MenuItemButton, 'Card'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'Save'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(state.pendingImports, isEmpty);
    expect(find.text('New from Wallet'), findsNothing);
    // In history: merchant as title, money out.
    expect(find.text('Silpo'), findsOneWidget);
    // In the history row, the day's total and the new total balance.
    expect(find.text('−\$101.00'), findsNWidgets(3));
  });

  testWidgets('accounts live on their own screen', (tester) async {
    final state = await _state(tester);
    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Cash'), findsNothing); // not on the home screen
    await tester.tap(find.byTooltip('Accounts'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountsScreen), findsOneWidget);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('Investments'), findsOneWidget);
  });

  test('category colour: own, or shared by its group', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('en'));
    await repo.init();
    final state = AppState(repo);
    final food = state.categoryById('c_food')!;
    final home = state.categoryById('c_home')!;
    final fun = state.categoryById('c_fun')!;
    final other = state.categoryById('c_other')!; // no group

    expect(state.categoryColor(food), state.categoryColor(home));
    expect(state.categoryColor(food), isNot(state.categoryColor(fun)));
    expect(state.categoryColor(other), other.color);
  });
}
