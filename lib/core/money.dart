import 'package:intl/intl.dart';

class Money {
  /// Formats minor units (cents/kopiykas) in the current locale
  /// (Intl.defaultLocale), e.g. "$1,234.50" or "1 234,50 ₴".
  static String format(
    int minor, {
    required String currency,
    bool sign = false,
  }) {
    final f = NumberFormat.simpleCurrency(
      locale: Intl.getCurrentLocale(),
      name: currency,
    );
    final body = f.format(minor.abs() / 100);
    if (minor < 0) return '−$body';
    if (sign && minor > 0) return '+$body';
    return body;
  }

  /// "125,50" or "125.50" -> 12550. Returns null if not a positive number.
  static int? parseToMinor(String input) {
    final v = _parse(input);
    if (v == null || v <= 0) return null;
    return (v * 100).round();
  }

  /// Like parseToMinor, but allows 0 and negatives (for a starting balance).
  static int? parseSignedToMinor(String input) {
    final v = _parse(input);
    return v == null ? null : (v * 100).round();
  }

  static double? _parse(String input) {
    final s = input.trim().replaceAll(' ', '').replaceAll(',', '.');
    if (s.isEmpty) return null;
    return double.tryParse(s);
  }
}
