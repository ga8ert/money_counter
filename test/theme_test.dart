import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:money_counter/ui/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('theme picked in settings: app goes dark, icon follows', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final icons = <Object?>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('money_counter/app_icon'),
      (call) async {
        icons.add(call.arguments);
        return null;
      },
    );

    late AppState state;
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await repo.init();
      state = AppState(repo);
    });

    Brightness brightness() => Theme.of(
      tester.element(find.byType(HomeScreen, skipOffstage: false)),
    ).brightness;

    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light); // test "phone" is light

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    expect(state.theme, 'dark');

    await tester.ensureVisible(find.text('Light'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.light);

    await tester.ensureVisible(find.text('As on the phone').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('As on the phone').last);
    await tester.pumpAndSettle();
    expect(state.theme, isNull);

    // Dark icon, light icon, then back to following the phone.
    expect(icons, ['dark', 'light', null]);

    late AppState reopened;
    await tester.runAsync(() async {
      final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await repo.init();
      reopened = AppState(repo);
      await reopened.setTheme('dark');
    });
    expect(reopened.themeMode, ThemeMode.dark);
  });
}
