import 'dart:convert';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:money_counter/core/currency.dart';
import 'package:money_counter/core/money.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('resolveAppLocale', () {
    test('Ukrainian phone gets Ukrainian', () {
      expect(resolveAppLocale(const [Locale('uk', 'UA')]), const Locale('uk'));
    });
    test('languages the app has are used as they are', () {
      expect(resolveAppLocale(const [Locale('de', 'DE')]), const Locale('de'));
      expect(resolveAppLocale(const [Locale('fr', 'CA')]), const Locale('fr'));
      expect(resolveAppLocale(const [Locale('cs')]), const Locale('cs'));
    });

    test('anything else gets English', () {
      expect(resolveAppLocale(const [Locale('es', 'ES')]), const Locale('en'));
      expect(
        resolveAppLocale(const [Locale('ru'), Locale('uk')]),
        const Locale('en'),
      );
      expect(resolveAppLocale(null), const Locale('en'));
    });
  });

  group('Money.format', () {
    tearDown(() => Intl.defaultLocale = null);

    test('English', () {
      Intl.defaultLocale = 'en';
      expect(Money.format(123450, currency: 'USD'), r'$1,234.50');
      expect(Money.format(-500, currency: 'EUR', sign: true), '−€5.00');
      expect(Money.format(500, currency: 'UAH', sign: true), '+₴5.00');
    });

    test('Ukrainian', () {
      Intl.defaultLocale = 'uk';
      expect(
        Money.format(123450, currency: 'UAH'),
        matches(RegExp(r'^1\s234,50\s₴$')),
      );
    });
  });

  test('default currency follows region', () {
    expect(defaultCurrencyFor(const Locale('uk', 'UA')), 'UAH');
    expect(defaultCurrencyFor(const Locale('en', 'PL')), 'PLN');
    expect(defaultCurrencyFor(const Locale('de', 'DE')), 'EUR');
    expect(defaultCurrencyFor(const Locale('en', 'US')), 'USD');
  });

  group('LocalRepository', () {
    test('fresh install: localizable defaults, currency from region', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = LocalRepository(deviceLocale: const Locale('en', 'GB'));
      await repo.init();
      expect(repo.currency, 'GBP');
      expect(repo.accounts.every((a) => a.name.isEmpty), isTrue);
    });

    test('old install: Ukrainian names cleared, renamed kept, UAH', () async {
      SharedPreferences.setMockInitialValues({
        'accounts_v1': jsonEncode([
          {'id': 'a_card', 'name': 'Картка', 'type': 'card', 'colorValue': 1},
          {'id': 'a_cash', 'name': 'Гаманець', 'type': 'cash', 'colorValue': 1},
        ]),
        'categories_v1': jsonEncode([
          {'id': 'c_food', 'name': 'Їжа', 'colorValue': 1, 'kind': 'expense'},
        ]),
      });
      final repo = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await repo.init();
      expect(repo.currency, 'UAH');
      expect(repo.accounts.firstWhere((a) => a.id == 'a_card').name, '');
      expect(
        repo.accounts.firstWhere((a) => a.id == 'a_cash').name,
        'Гаманець',
      );
      expect(repo.categories.single.name, '');

      await repo.setCurrency('EUR');
      final again = LocalRepository(deviceLocale: const Locale('en', 'US'));
      await again.init();
      expect(again.currency, 'EUR');
    });
  });
}
