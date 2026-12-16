import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import 'core/theme.dart';
import 'demo.dart';
import 'data/local_repository.dart';
import 'l10n/l10n.dart';
import 'data/models/money_transaction.dart';
import 'services/exchange_rates.dart';
import 'services/home_widget_sync.dart';
import 'services/shared_wallets.dart';
import 'services/wallet_inbox.dart';
import 'state/app_state.dart';
import 'ui/add_transaction_sheet.dart';
import 'ui/home_screen.dart';
import 'ui/shared_wallet_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;
  final repo = LocalRepository(deviceLocale: deviceLocale);
  if (kDemo) await resetForDemo();
  await repo.init();
  if (kDemo) await seedDemo(repo);
  final state = AppState(
    repo,
    walletInbox: WalletInbox(),
    fetchRates: kDemo ? null : fetchNbuRates,
    cloud: defaultTargetPlatform == TargetPlatform.iOS
        ? SharedWalletsApi()
        : null,
  )..start();
  HomeWidgetSync(state).start();

  runApp(SpendApp(state: state, links: AppLinks().uriLinkStream));
}

class SpendApp extends StatefulWidget {
  const SpendApp({super.key, required this.state, this.links});

  final AppState state;

  /// moneycounter:// links, e.g. from the widget's Income / Expense buttons
  /// (includes the link the app was launched with).
  final Stream<Uri>? links;

  @override
  State<SpendApp> createState() => _SpendAppState();
}

class _SpendAppState extends State<SpendApp> {
  AppState get state => widget.state;

  /// Only a language or theme change (not every balance update) rebuilds
  /// MaterialApp.
  late final _look = _LookListenable(widget.state);
  final _navigator = GlobalKey<NavigatorState>();
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  StreamSubscription<Uri>? _links;
  StreamSubscription<SharedJoin>? _joins;

  @override
  void initState() {
    super.initState();
    _links = widget.links?.listen(_openLink);
    _joins = state.sharedJoins.listen(_onJoin);
    if (kDemo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future.delayed(const Duration(milliseconds: 800), () {
          final nav = _navigator.currentState;
          if (nav != null) openDemoScreen(nav, state);
        });
      });
    }
  }

  /// An invitation link was opened: show the joined wallet, or say why not.
  void _onJoin(SharedJoin join) {
    final nav = _navigator.currentState;
    if (nav == null) return;
    final error = join.error, id = join.accountId;
    if (error != null) {
      final l = nav.context.l10n;
      _messenger.currentState?.showSnackBar(
        SnackBar(
          content: Text(
            [
              '${l.joinFailed} ${cloudErrorText(l, error)}',
              ?join.detail,
            ].join('\n\n'),
          ),
          duration: const Duration(seconds: 10),
        ),
      );
    } else if (id != null) {
      nav.popUntil((r) => r.isFirst);
      openSharedWalletScreen(nav.context, state, id);
    }
  }

  /// moneycounter://add?type=income|expense opens the add sheet;
  /// anything else (moneycounter://home) just shows the app.
  void _openLink(Uri uri) {
    if (uri.scheme != 'moneycounter' || uri.host != 'add') return;
    final type = uri.queryParameters['type'] == 'income'
        ? TxType.income
        : TxType.expense;
    // The first frame may not be built yet when launched from the widget.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final nav = _navigator.currentState;
      if (nav == null) return;
      nav.popUntil((r) => r.isFirst); // close sheets/screens left open
      showAddTransactionSheet(nav.context, state, type: type);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    _links?.cancel();
    _joins?.cancel();
    _look.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<(Locale?, ThemeMode)>(
      valueListenable: _look,
      builder: (context, look, _) => _app(look.$1, look.$2),
    );
  }

  Widget _app(Locale? locale, ThemeMode themeMode) {
    return MaterialApp(
      navigatorKey: _navigator,
      scaffoldMessengerKey: _messenger,
      // Chosen in settings; null = phone language (see the callback below).
      locale: locale,
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Chosen in settings, or the phone's light/dark mode.
      themeMode: themeMode,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      // Ukrainian -> Ukrainian app; anything else -> English. Gets the
      // phone's languages, or just [locale] when one is chosen in settings.
      localeListResolutionCallback: (locales, _) => resolveAppLocale(locales),
      builder: (context, child) {
        // Money and date formatting follow the app language.
        Intl.defaultLocale = Localizations.localeOf(context).languageCode;
        return child!;
      },
      home: HomeScreen(state: state),
    );
  }
}

/// The app state's chosen language and theme as a ValueListenable.
class _LookListenable extends ValueNotifier<(Locale?, ThemeMode)> {
  _LookListenable(this._state) : super((_state.locale, _state.themeMode)) {
    _state.addListener(_sync);
  }

  final AppState _state;

  void _sync() => value = (_state.locale, _state.themeMode);

  @override
  void dispose() {
    _state.removeListener(_sync);
    super.dispose();
  }
}
