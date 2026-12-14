// Demo data for App Store screenshots. Only active in builds made with
// --dart-define=DEMO=true; the language and screen come from the
// -demo launch argument, so one build can be launched in every language.
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/local_repository.dart';
import 'data/models/account.dart';
import 'data/models/money_transaction.dart';
import 'state/app_state.dart';
import 'ui/accounts_screen.dart';
import 'ui/add_transaction_sheet.dart';
import 'ui/categories_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/stats_screen.dart';
import 'ui/wallet_setup_screen.dart';

const kDemo = bool.fromEnvironment('DEMO');

/// `lang screen`, e.g. "de stats", written by the screenshot script with
/// the launch argument `-demo "de stats"` (AppDelegate copies it to
/// flutter.demo in debug builds).
List<String> _cfg = const [];

String get demoLang => _cfg.isNotEmpty && _cfg[0].isNotEmpty ? _cfg[0] : 'en';
String get demoScreen => _cfg.length > 1 ? _cfg[1] : 'home';

const _currency = {
  'en': 'USD', 'uk': 'UAH', 'de': 'EUR', 'fr': 'EUR', 'it': 'EUR',
  'nl': 'EUR', 'pl': 'PLN', 'cs': 'CZK',
};

/// Units of the local currency per euro, so amounts look natural.
const _perEur = {
  'USD': 1.0, 'UAH': 45.0, 'EUR': 1.0, 'PLN': 4.0, 'CZK': 25.0,
};

/// Hryvnias per unit (the app's rate format).
const _uahRates = {
  'USD': 41.6, 'EUR': 48.5, 'PLN': 11.4, 'CZK': 1.95, 'GBP': 55.8,
  'CHF': 51.9, 'CAD': 29.7,
};

const _merchants = <String, List<String>>{
  'en': ['Corner Café', 'Green Market', 'City Metro', 'Book Nook', 'Fresh Bakery', 'Cinema Lumen'],
  'uk': ['Кав’ярня на розі', 'Зелений ринок', 'Міське метро', 'Книжкова полиця', 'Свіжа пекарня', 'Кіно «Люмен»'],
  'de': ['Café am Eck', 'Grüner Markt', 'Stadtbahn', 'Bücherecke', 'Bäckerei Frisch', 'Kino Lumen'],
  'fr': ['Café du Coin', 'Marché Vert', 'Métro', 'Le Coin Lecture', 'Boulangerie du Jour', 'Cinéma Lumen'],
  'it': ['Caffè all’Angolo', 'Mercato Verde', 'Metro Città', 'Angolo dei Libri', 'Forno Fresco', 'Cinema Lumen'],
  'nl': ['Hoekcafé', 'Groene Markt', 'Stadsmetro', 'Boekenhoek', 'Verse Bakker', 'Bioscoop Lumen'],
  'pl': ['Kawiarnia na Rogu', 'Zielony Targ', 'Metro Miejskie', 'Kącik Książek', 'Świeża Piekarnia', 'Kino Lumen'],
  'cs': ['Kavárna na rohu', 'Zelený trh', 'Městské metro', 'Knižní koutek', 'Čerstvá pekárna', 'Kino Lumen'],
};

const _savings = {
  'en': 'Savings', 'uk': 'Заощадження', 'de': 'Ersparnisse', 'fr': 'Épargne',
  'it': 'Risparmi', 'nl': 'Spaargeld', 'pl': 'Oszczędności', 'cs': 'Úspory',
};

/// Wipes local storage and fills it with a tidy, believable month.
Future<void> resetForDemo() async {
  final p = await SharedPreferences.getInstance();
  _cfg = (p.getString('demo') ?? '').trim().split(' ');
  await p.clear();
}

Future<void> seedDemo(LocalRepository repo) async {
  final lang = _currency.containsKey(demoLang) ? demoLang : 'en';
  final cur = _currency[lang]!;
  final k = _perEur[cur]!;
  int m(num eur) => (eur * k * 100).round();
  final shops = _merchants[lang]!;

  await repo.setLanguage(lang);
  await repo.setCurrency(cur);
  await repo.saveRates(_uahRates, DateTime.now());
  await repo.setMonthlyBudget(m(1800));

  for (final a in repo.accounts) {
    final start = switch (a.id) {
      'a_card' => m(1240),
      'a_cash' => m(85),
      'a_invest' => m(3200),
      _ => 0,
    };
    await repo.upsertAccount(a.copyWith(currency: cur, initialMinor: start));
  }
  // A second currency, to show conversion into the total.
  final foreign = cur == 'USD' ? 'EUR' : 'USD';
  await repo.upsertAccount(
    Account(
      id: 'a_savings',
      name: _savings[lang]!,
      type: AccountType.other,
      colorValue: 0xFF4DB6AC,
      currency: foreign,
      initialMinor: 150000,
      sortOrder: 3,
    ),
  );

  final now = DateTime.now();
  var n = 0;
  Future<void> tx(
    int daysAgo,
    num eur,
    String cat, {
    int? shop,
    TxType type = TxType.expense,
    String acc = 'a_card',
    int hour = 12,
  }) => repo.addTransaction(
    MoneyTransaction(
      id: 'demo${n++}',
      amountMinor: m(eur),
      type: type,
      accountId: acc,
      categoryId: cat,
      merchant: shop == null ? null : shops[shop],
      date: DateTime(now.year, now.month, now.day, hour, 7 * n % 60)
          .subtract(Duration(days: daysAgo)),
      currency: cur,
      source: shop == null ? TxSource.manual : TxSource.shortcut,
    ),
  );

  // Keep everything inside the current month where possible.
  final d = now.day - 1;
  int day(int x) => x <= d ? x : d;
  await tx(0, 4.20, 'c_food', shop: 0, hour: 9);
  await tx(0, 18.60, 'c_food', shop: 1, hour: 13);
  await tx(day(1), 2.80, 'c_transport', shop: 2, hour: 8);
  await tx(day(1), 23.00, 'c_fun', shop: 3, hour: 18);
  await tx(day(2), 3.40, 'c_food', shop: 4, acc: 'a_cash', hour: 10);
  await tx(day(2), 64.30, 'c_food', shop: 1, hour: 17);
  await tx(day(3), 24.00, 'c_fun', shop: 5, hour: 20);
  await tx(day(4), 58.00, 'c_health', hour: 11);
  await tx(day(5), 2100, 'c_salary', type: TxType.income, hour: 9);
  await tx(day(6), 420, 'c_home', hour: 10);
  await tx(day(7), 96.50, 'c_transport', hour: 16);
  await tx(day(8), 52.10, 'c_food', shop: 1, hour: 18);
  await tx(day(9), 12.00, 'c_other', acc: 'a_cash', hour: 14);
  await tx(day(10), 64.00, 'c_home', hour: 12);
  await tx(day(11), 86.40, 'c_fun', hour: 19);
  await tx(day(12), 4.20, 'c_food', shop: 0, hour: 9);
  await tx(day(13), 150, 'c_other_in', type: TxType.income, hour: 15);
}

/// Opens the screen named by DEMO_SCREEN once the home screen is up.
void openDemoScreen(NavigatorState nav, AppState state) {
  final c = nav.context;
  switch (demoScreen) {
    case 'add':
      showAddTransactionSheet(c, state);
    case 'stats':
      openStatsScreen(c, state);
    case 'accounts':
      openAccountsScreen(c, state);
    case 'categories':
      openCategoriesScreen(c, state);
    case 'settings':
      openSettingsScreen(c, state);
    case 'wallet':
      nav.push(MaterialPageRoute<void>(builder: (_) => const WalletSetupScreen()));
  }
}
