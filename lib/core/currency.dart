import 'dart:ui';

import 'package:intl/intl.dart';

/// Currencies the user can pick as the app currency (ISO 4217 codes).
const supportedCurrencies = <String>[
  'UAH',
  'USD',
  'EUR',
  'PLN',
  'GBP',
  'CZK',
  'CHF',
  'CAD',
];

String currencySymbol(String code) =>
    NumberFormat.simpleCurrency(name: code).currencySymbol;

/// Initial currency for a fresh install, guessed from the phone's region.
String defaultCurrencyFor(Locale locale) {
  if (locale.languageCode == 'uk') return 'UAH';
  return switch (locale.countryCode) {
    'UA' => 'UAH',
    'PL' => 'PLN',
    'GB' => 'GBP',
    'CZ' => 'CZK',
    'CH' => 'CHF',
    'CA' => 'CAD',
    'DE' ||
    'FR' ||
    'IT' ||
    'ES' ||
    'NL' ||
    'AT' ||
    'BE' ||
    'PT' ||
    'IE' ||
    'FI' ||
    'GR' ||
    'SK' ||
    'SI' ||
    'LT' ||
    'LV' ||
    'EE' ||
    'LU' ||
    'MT' ||
    'CY' ||
    'HR' => 'EUR',
    // No region: go by the language.
    _ => switch (locale.languageCode) {
      'pl' => 'PLN',
      'cs' => 'CZK',
      'de' || 'nl' || 'fr' || 'it' => 'EUR',
      _ => 'USD',
    },
  };
}
