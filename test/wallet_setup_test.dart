import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/l10n/app_localizations.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:money_counter/ui/wallet_setup_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child) => MaterialApp(
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets('Wallet setup opens from settings on iPhone', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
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
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Apple Wallet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apple Wallet'));
    await tester.pumpAndSettle();
    expect(find.byType(WalletSetupScreen), findsOneWidget);
    // No shortcut link yet: the action goes straight into the automation.
    expect(find.text('Add the shortcut'), findsNothing);
    expect(find.textContaining('Add Wallet payment'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('with a shortcut link the guide uses it', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const WalletSetupScreen(
          shortcutUrl: 'https://www.icloud.com/shortcuts/x',
        ),
      ),
    );
    expect(find.text('Add the shortcut'), findsOneWidget);
    expect(find.textContaining('Run Shortcut'), findsOneWidget);
    expect(find.textContaining('Add Wallet payment'), findsNothing);
  });

  testWidgets('no Wallet entry on Android', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    late AppState state;
    await tester.runAsync(() async {
      SharedPreferences.setMockInitialValues({});
      final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await repo.init();
      state = AppState(repo);
    });
    await tester.pumpWidget(SpendApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Apple Wallet'), findsNothing);
    debugDefaultTargetPlatformOverride = null;
  });
}
