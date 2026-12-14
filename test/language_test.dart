import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('language picked in settings switches the app and is kept', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    late AppState state;
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await repo.init();
      state = AppState(repo);
    });

    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();
    expect(find.text('Total balance'), findsOneWidget);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Українська'));
    await tester.pumpAndSettle();
    expect(find.text('Мова'), findsOneWidget);
    expect(find.text('Як у телефоні'), findsNWidgets(2)); // language + theme
    expect(state.language, 'uk');

    // Survives a restart.
    late AppState reopened;
    await tester.runAsync(() async {
      final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await repo.init();
      reopened = AppState(repo);
    });
    expect(reopened.language, 'uk');

    // Back to the phone language (English here).
    await tester.tap(find.text('Як у телефоні').first); // language row
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(state.language, isNull);
  });
}
