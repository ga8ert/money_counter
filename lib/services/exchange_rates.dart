import 'dart:convert';
import 'dart:io';

/// Converts [minor] units of [from] into [to] using [uahRates]
/// (hryvnias per one unit of a currency; UAH needs no entry).
/// Null if a rate is missing.
int? convertMinor(
  int minor,
  String from,
  String to,
  Map<String, double> uahRates,
) {
  if (from == to) return minor;
  double? rate(String c) => c == 'UAH' ? 1.0 : uahRates[c];
  final rFrom = rate(from), rTo = rate(to);
  if (rFrom == null || rTo == null || rTo == 0) return null;
  return (minor * rFrom / rTo).round();
}

/// Official daily rates of the National Bank of Ukraine: free, no key.
/// Returns hryvnias per one unit of each currency.
typedef RatesFetcher = Future<Map<String, double>> Function();

const _nbuUrl =
    'https://bank.gov.ua/NBUStatService/v1/statdirectory/exchange?json';

Future<Map<String, double>> fetchNbuRates() async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final req = await client.getUrl(Uri.parse(_nbuUrl));
    final res = await req.close().timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) {
      throw HttpException('NBU rates: HTTP ${res.statusCode}');
    }
    final body = await res.transform(utf8.decoder).join();
    return parseNbuRates(body);
  } finally {
    client.close();
  }
}

/// NBU JSON: [{"cc": "USD", "rate": 41.25, ...}, ...]. Public for tests.
Map<String, double> parseNbuRates(String body) {
  final list = jsonDecode(body) as List;
  return {
    for (final e in list.cast<Map<String, dynamic>>())
      if (e['cc'] is String && e['rate'] is num && (e['rate'] as num) > 0)
        e['cc'] as String: (e['rate'] as num).toDouble(),
  };
}
