import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/app_category.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/l10n/app_localizations.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/services/wallet_inbox.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:money_counter/ui/categories_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state(WidgetTester tester, {bool withPayment = false}) async {
  tester.view.physicalSize = const Size(1179, 2556);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  late AppState state;
  await tester.runAsync(() async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('en', 'DE'));
    await repo.init();
    await repo.saveRates(const {'EUR': 50.0, 'PLN': 10.0}, DateTime.now());
    if (withPayment) {
      await repo.addPendingImports([
        decodeInboxItem({
          'id': 'p1',
          'amount': '12,40',
          'merchant': 'EVA',
          'card': 'MONO',
          'receivedAt': '2026-12-04T12:07:00Z',
        }),
      ]);
    }
    state = AppState(repo);
  });
  return state;
}

/// Taps something that saves through SharedPreferences (real async work).
Future<void> _tapAndSave(WidgetTester tester, Finder f) async {
  await tester.runAsync(() async {
    await tester.tap(f);
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('category created right from the Wallet dialog gets selected', (
    tester,
  ) async {
    final state = await _state(tester, withPayment: true);
    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('EVA'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Category'));
    await tester.pumpAndSettle();
    final create = find.widgetWithText(MenuItemButton, 'New category');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).last, 'Household chemicals');
    await tester.pumpAndSettle();
    await _tapAndSave(tester, find.widgetWithText(FilledButton, 'Save').last);

    // Back in the dialog with the new category chosen.
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Household chemicals'), findsOneWidget);
    await _tapAndSave(tester, find.widgetWithText(FilledButton, 'Save'));

    final t = state.transactions.single;
    expect(state.categoryById(t.categoryId)!.name, 'Household chemicals');
    expect(t.amountMinor, 1240);
  });

  testWidgets('categories screen: new group, category into it, recolour', (
    tester,
  ) async {
    final state = await _state(tester);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CategoriesScreen(state: state),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Household'), findsOneWidget); // built-in group

    // New group.
    await tester.tap(find.widgetWithText(OutlinedButton, 'Group'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Cleaning');
    await tester.pumpAndSettle();
    await _tapAndSave(tester, find.widgetWithText(FilledButton, 'Save'));
    final group = state.groups.firstWhere((g) => g.name == 'Cleaning');
    expect(find.text('No categories yet'), findsOneWidget);

    // Category straight into it via the group's "+".
    await tester.tap(find.byTooltip('New category').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Chemicals');
    await tester.pumpAndSettle();
    expect(find.textContaining('Colour comes from the group'), findsOneWidget);
    await _tapAndSave(tester, find.widgetWithText(FilledButton, 'Save'));

    final cat = state.categories.firstWhere((c) => c.name == 'Chemicals');
    expect(cat.groupId, group.id);
    expect(cat.kind, CategoryKind.expense);
    expect(state.categoryColor(cat), group.color);
  });

  testWidgets('categories open from the home screen top bar', (tester) async {
    final state = await _state(tester);
    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Categories'));
    await tester.pumpAndSettle();
    expect(find.byType(CategoriesScreen), findsOneWidget);
  });

  test('deleting a group keeps its categories with their own colour', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('en'));
    await repo.init();
    final state = AppState(repo);
    final food = state.categoryById('c_food')!;
    expect(state.categoryColor(food), state.groupById('g_living')!.color);

    await state.deleteGroup('g_living');
    final after = state.categoryById('c_food')!;
    expect(after.groupId, isNull);
    expect(state.categoryColor(after), after.color);
  });

  test('deleting a category leaves its transactions uncategorized', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('en'));
    await repo.init();
    final state = AppState(repo);
    await state.addManual(
      amountMinor: 100,
      type: TxType.expense,
      accountId: 'a_card',
      categoryId: 'c_food',
    );
    await state.deleteCategory('c_food');
    expect(state.transactions.single.categoryId, isNull);
  });

  testWidgets(
    'amount typed in another currency is converted into the account',
    (tester) async {
      final state = await _state(tester); // main + accounts in EUR
      await tester.pumpWidget(SpendApp(state: state));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(OutlinedButton, 'Expense'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, '50');
      // Currency sits right of the amount.
      await tester.tap(find.text('EUR'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(MenuItemButton, 'PLN'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Food'));
      await tester.pumpAndSettle();
      await _tapAndSave(tester, find.widgetWithText(FilledButton, 'Save'));

      final t = state.transactions.single;
      expect(t.currency, 'EUR');
      expect(t.amountMinor, 1000); // 50 zł = €10
    },
  );
}
