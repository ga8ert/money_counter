/// Parses an amount as Shortcuts hands it over from a Wallet transaction,
/// e.g. "₴1 234,50", "$12.99", "-4,00 €", "UAH 120.00", "1,234.50 USD".
///
/// Returns signed minor units and the currency if one is recognizable,
/// or null if there is no number in the text.
({int minor, String? currency})? parseWalletAmount(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return null;

  final currency = _detectCurrency(text);

  final negative =
      RegExp(r'^[^\d]*[-−]').hasMatch(text) ||
      (text.startsWith('(') && text.endsWith(')'));

  // Keep digits and separators only; spaces (incl. NBSP) and ' are grouping.
  var n = text.replaceAll(RegExp(r'[^\d.,]'), '');
  if (n.isEmpty || !RegExp(r'\d').hasMatch(n)) return null;

  final lastDot = n.lastIndexOf('.');
  final lastComma = n.lastIndexOf(',');
  String? decimalSep;
  if (lastDot >= 0 && lastComma >= 0) {
    decimalSep = lastDot > lastComma ? '.' : ',';
  } else if (lastDot >= 0 || lastComma >= 0) {
    final sep = lastDot >= 0 ? '.' : ',';
    final count = sep.allMatches(n).length;
    final decimals = n.length - n.lastIndexOf(sep) - 1;
    // "12,5" / "12.50" are decimals; "1,234" / "1.234.567" are grouping.
    if (count == 1 && decimals > 0 && decimals <= 2) decimalSep = sep;
  }

  String intPart, fracPart;
  if (decimalSep != null) {
    final i = n.lastIndexOf(decimalSep);
    intPart = n.substring(0, i);
    fracPart = n.substring(i + 1);
  } else {
    intPart = n;
    fracPart = '';
  }
  intPart = intPart.replaceAll(RegExp(r'[.,]'), '');
  if (intPart.isEmpty) intPart = '0';
  fracPart = '${fracPart.replaceAll(RegExp(r'[.,]'), '')}00'.substring(0, 2);

  final minor = int.parse(intPart) * 100 + int.parse(fracPart);
  return (minor: negative ? -minor : minor, currency: currency);
}

const _symbols = <String, String>{
  '₴': 'UAH',
  'грн': 'UAH',
  '€': 'EUR',
  '£': 'GBP',
  'zł': 'PLN',
  'Kč': 'CZK',
  r'$': 'USD',
};

String? _detectCurrency(String text) {
  final code = RegExp(r'\b([A-Z]{3})\b').firstMatch(text);
  if (code != null) return code.group(1);
  if (text.contains(r'CA$')) return 'CAD';
  for (final e in _symbols.entries) {
    if (text.contains(e.key)) return e.value;
  }
  return null;
}
