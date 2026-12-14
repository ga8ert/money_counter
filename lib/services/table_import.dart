import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

import '../core/amount_parser.dart';
import '../core/palette.dart';
import '../data/models/account.dart';
import '../data/models/app_category.dart';
import '../data/models/money_transaction.dart';
import 'import_data.dart';

// Reads history exported as a table by other money apps and banks: CSV
// (any separator, UTF-8/UTF-16/Windows-1251) or Excel .xlsx. Columns are
// recognized by their headings in English, Ukrainian or Russian.

// ---------- Files into rows ----------

/// Rows of a CSV/TSV text file.
List<List<String>> readCsvBytes(Uint8List bytes) => parseCsv(decodeText(bytes));

/// Rows of the first sheet of an .xlsx workbook.
List<List<String>> readXlsx(Archive archive) {
  String? text(String name) {
    final f = archive.findFile(name);
    final b = f?.readBytes();
    return b == null ? null : utf8.decode(b, allowMalformed: true);
  }

  final shared = <String>[];
  final ss = text('xl/sharedStrings.xml');
  if (ss != null) {
    for (final si in XmlDocument.parse(
      ss,
    ).findAllElements('si', namespaceUri: '*')) {
      shared.add(
        si
            .findAllElements('t', namespaceUri: '*')
            .map((t) => t.innerText)
            .join(),
      );
    }
  }

  // The first sheet, in the workbook's own order.
  var sheet = 'xl/worksheets/sheet1.xml';
  final wb = text('xl/workbook.xml'), rels = text('xl/_rels/workbook.xml.rels');
  if (wb != null && rels != null) {
    final first = XmlDocument.parse(
      wb,
    ).findAllElements('sheet', namespaceUri: '*').firstOrNull;
    final rid = first?.getAttribute('id', namespaceUri: '*');
    for (final r in XmlDocument.parse(
      rels,
    ).findAllElements('Relationship', namespaceUri: '*')) {
      if (r.getAttribute('Id') != rid) continue;
      var target = r.getAttribute('Target') ?? '';
      target = target.startsWith('/') ? target.substring(1) : 'xl/$target';
      if (archive.findFile(target) != null) sheet = target;
    }
  }
  final xml = text(sheet);
  if (xml == null) throw const ImportException('no sheet');

  final rows = <List<String>>[];
  for (final row in XmlDocument.parse(
    xml,
  ).findAllElements('row', namespaceUri: '*')) {
    final cells = <String>[];
    for (final c in row.findElements('c', namespaceUri: '*')) {
      final ref = c.getAttribute('r');
      var col = cells.length;
      if (ref != null) {
        col = 0;
        for (final ch in ref.codeUnits) {
          if (ch < 65 || ch > 90) break;
          col = col * 26 + ch - 64;
        }
        col -= 1;
      }
      while (cells.length < col) {
        cells.add('');
      }
      final v = c.findElements('v', namespaceUri: '*').firstOrNull?.innerText;
      final value = switch (c.getAttribute('t')) {
        's' => shared.elementAtOrNull(int.tryParse(v ?? '') ?? -1) ?? '',
        'inlineStr' =>
          c
              .findAllElements('t', namespaceUri: '*')
              .map((t) => t.innerText)
              .join(),
        _ => v ?? '',
      };
      if (col < cells.length) {
        cells[col] = value;
      } else {
        cells.add(value);
      }
    }
    rows.add(cells);
  }
  return rows;
}

/// Text of a file in UTF-8, UTF-16 (with a BOM) or Windows-1251.
String decodeText(Uint8List b) {
  if (b.length >= 2 && b[0] == 0xFF && b[1] == 0xFE) {
    return _utf16(b.sublist(2), little: true);
  }
  if (b.length >= 2 && b[0] == 0xFE && b[1] == 0xFF) {
    return _utf16(b.sublist(2), little: false);
  }
  var start = 0;
  if (b.length >= 3 && b[0] == 0xEF && b[1] == 0xBB && b[2] == 0xBF) start = 3;
  try {
    return utf8.decode(Uint8List.sublistView(b, start));
  } on FormatException {
    return _cp1251(b);
  }
}

String _utf16(List<int> b, {required bool little}) {
  final units = <int>[
    for (var i = 0; i + 1 < b.length; i += 2)
      little ? b[i] | b[i + 1] << 8 : b[i] << 8 | b[i + 1],
  ];
  return String.fromCharCodes(units);
}

String _cp1251(List<int> b) {
  const extra = <int, int>{
    0xA8: 0x401, 0xB8: 0x451, // Ё ё
    0xAA: 0x404, 0xBA: 0x454, // Є є
    0xB2: 0x406, 0xB3: 0x456, // І і
    0xAF: 0x407, 0xBF: 0x457, // Ї ї
    0xA5: 0x490, 0xB4: 0x491, // Ґ ґ
    0xA0: 0xA0, 0xB9: 0x2116, // nbsp №
    0x96: 0x2013, 0x97: 0x2014, 0xAB: 0xAB, 0xBB: 0xBB,
  };
  return String.fromCharCodes([
    for (final c in b)
      c < 0x80
          ? c
          : c >= 0xC0
          ? 0x410 + c - 0xC0
          : extra[c] ?? 0x3F,
  ]);
}

/// Splits CSV text into rows. The separator (comma, semicolon or tab) is
/// whichever the first line has most of outside quotes.
List<List<String>> parseCsv(String text) {
  final firstLine = text
      .split('\n')
      .firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
  var sep = ',';
  var best = -1;
  for (final s in [',', ';', '\t']) {
    var n = 0, quoted = false;
    for (final ch in firstLine.split('')) {
      if (ch == '"') quoted = !quoted;
      if (!quoted && ch == s) n++;
    }
    if (n > best) (best, sep) = (n, s);
  }

  final rows = <List<String>>[];
  var row = <String>[];
  final cell = StringBuffer();
  var quoted = false;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (quoted) {
      if (ch == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          cell.write('"');
          i++;
        } else {
          quoted = false;
        }
      } else {
        cell.write(ch);
      }
    } else if (ch == '"') {
      quoted = true;
    } else if (ch == sep) {
      row.add(cell.toString());
      cell.clear();
    } else if (ch == '\n' || ch == '\r') {
      if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
      row.add(cell.toString());
      cell.clear();
      rows.add(row);
      row = <String>[];
    } else {
      cell.write(ch);
    }
  }
  if (cell.isNotEmpty || row.isNotEmpty) {
    row.add(cell.toString());
    rows.add(row);
  }
  return [
    for (final r in rows)
      if (r.any((c) => c.trim().isNotEmpty)) r,
  ];
}

// ---------- Columns ----------

enum _Col {
  date,
  time,
  type,
  income,
  expense,
  amount,
  currency,
  category,
  subcategory,
  account,
  merchant,
  note,
  balance,
}

String _norm(String h) => h
    .toLowerCase()
    .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
    .trim();

bool _has(String h, List<String> words) => words.any(h.contains);

/// Which column holds what. Several note columns are joined.
class _Columns {
  _Columns(List<String> header) {
    final h = [for (final c in header) _norm(c)];
    final used = <int>{};
    void pick(_Col what, bool Function(String) test, {bool many = false}) {
      for (var i = 0; i < h.length; i++) {
        if (used.contains(i) || h[i].isEmpty || !test(h[i])) continue;
        used.add(i);
        (cols[what] ??= []).add(i);
        if (!many) return;
      }
    }

    // Columns that only look like amounts.
    for (var i = 0; i < h.length; i++) {
      if (_has(h[i], [
        'коміс',
        'комис',
        'cashback',
        'кешбек',
        'кэшбек',
        'fee',
        'курс',
        'exchange rate',
        'mcc',
        'conversion',
        'конверт',
      ])) {
        used.add(i);
      }
    }
    pick(
      _Col.balance,
      (s) => _has(s, ['залишок', 'остаток', 'balance', 'баланс']),
    );
    pick(
      _Col.type,
      (s) => const {
        'type',
        'тип',
        'income expense',
        'income expenses',
        'transaction type',
        'тип операції',
        'тип операции',
        'тип транзакції',
        'тип транзакции',
        'kind',
        'вид',
      }.contains(s),
    );
    pick(
      _Col.time,
      (s) => const {'time', 'час', 'время', 'час операції'}.contains(s),
    );
    pick(
      _Col.date,
      (s) => _has(s, [
        'date',
        'дата',
        'period',
        'период',
        'період',
        'день',
        'day',
      ]),
    );
    pick(
      _Col.income,
      (s) => const {
        'income',
        'дохід',
        'доход',
        'доходи',
        'доходы',
        'надходження',
        'приход',
        'credit',
        'зарахування',
        'поступление',
        'inflow',
        'in',
      }.contains(s),
    );
    pick(
      _Col.expense,
      (s) => const {
        'expense',
        'expenses',
        'витрата',
        'витрати',
        'расход',
        'расходы',
        'debit',
        'списання',
        'списание',
        'outflow',
        'out',
        'spending',
      }.contains(s),
    );
    // Amount in the account's own currency first, the payment's next.
    final amountWords = ['amount', 'сума', 'сумма', 'sum', 'value', 'значення'];
    pick(_Col.amount, (s) => _has(s, amountWords) && _has(s, _accountWords));
    pick(
      _Col.amount,
      (s) =>
          _has(s, amountWords) &&
          !_has(s, ['операц', 'transaction', 'original']),
    );
    pick(_Col.amount, (s) => _has(s, amountWords));
    // Realbyte-style: a column headed by a currency code holds amounts.
    pick(_Col.amount, (s) => RegExp(r'^[a-z]{3}$').hasMatch(s) && s != 'sum');
    pick(
      _Col.currency,
      (s) => _has(s, ['валют', 'currency']) && _has(s, _accountWords),
    );
    pick(_Col.currency, (s) => _has(s, ['валют', 'currency']));
    pick(
      _Col.subcategory,
      (s) =>
          _has(s, ['subcategory', 'sub category', 'підкатегор', 'подкатегор']),
    );
    pick(_Col.category, (s) => _has(s, ['categor', 'категор']));
    pick(
      _Col.account,
      (s) => _has(s, [
        'account',
        'рахун',
        'счет',
        'счёт',
        'wallet',
        'гаманец',
        'кошел',
        'картка',
        'карта',
        'card',
        'source',
      ]),
    );
    pick(
      _Col.merchant,
      (s) => _has(s, [
        'payee',
        'merchant',
        'магазин',
        'контрагент',
        'получател',
        'отримувач',
        'counterparty',
        'place',
        'місце',
      ]),
    );
    pick(
      _Col.note,
      (s) => _has(s, [
        'note',
        'comment',
        'коментар',
        'комментар',
        'description',
        'опис',
        'описание',
        'memo',
        'детал',
        'призначення',
        'назначение',
        'примітк',
        'примечан',
        'details',
        'tags',
        'теги',
        'label',
      ]),
      many: true,
    );
  }

  static const _accountWords = [
    'картк',
    'карты',
    'card',
    'рахунк',
    'счет',
    'счёт',
    'account',
  ];

  final cols = <_Col, List<int>>{};

  int? operator [](_Col c) => cols[c]?.first;

  bool get usable =>
      this[_Col.date] != null &&
      (this[_Col.amount] != null ||
          this[_Col.income] != null ||
          this[_Col.expense] != null);

  int get score => cols.values.fold(0, (a, l) => a + l.length);
}

// ---------- Rows into transactions ----------

/// Turns a table of transactions into accounts, categories and
/// transactions. [fileName] names the account when the table has no
/// account column; [fallbackCurrency] is used when it names no currency.
ImportData mapTable(
  List<List<String>> rows, {
  required String fileName,
  required String fallbackCurrency,
}) {
  // The header is the first row (of the first 20) whose columns we know.
  _Columns? cols;
  var headerAt = -1;
  for (var i = 0; i < rows.length && i < 20; i++) {
    final c = _Columns(rows[i]);
    if (c.usable && (cols == null || c.score > cols.score)) {
      cols = c;
      headerAt = i;
    }
  }
  if (cols == null) throw const ImportException('unknown columns');
  final header = rows[headerAt];
  final body = rows.sublist(headerAt + 1);

  String cell(List<String> r, _Col c) {
    final i = cols![c];
    return i == null || i >= r.length ? '' : r[i].trim();
  }

  // Currency named in the amount's heading, e.g. "Сума в валюті картки (UAH)".
  String? headerCurrency;
  final amountCol = cols[_Col.amount];
  if (amountCol != null) {
    final m = RegExp(r'\b([A-Z]{3})\b').firstMatch(header[amountCol]);
    headerCurrency = m?.group(1);
  }

  // Day-first or month-first: decided once for the whole file.
  final dayFirst = _dayFirst([for (final r in body) cell(r, _Col.date)]);

  // No type column, no income/expense columns, no minus anywhere: every
  // row is spending.
  final hasType = cols[_Col.type] != null;
  final split = cols[_Col.income] != null || cols[_Col.expense] != null;
  final anyNegative = body.any((r) => (_amount(cell(r, _Col.amount)) ?? 0) < 0);

  final singleAccount = cols[_Col.account] == null;
  final baseName = fileName.replaceAll(RegExp(r'\.[^.]*$'), '').trim();
  final accountNames = <String>[]; // in order of appearance
  final accountCurrencies = <String, String>{};
  final categoryKeys = <(CategoryKind, String)>[];
  final txs = <MoneyTransaction>[];
  final seen = <String, int>{};
  final balanceRows = <String, ({DateTime date, int balance, int index})>{};
  var skippedTransfers = 0;

  for (var index = 0; index < body.length; index++) {
    final r = body[index];
    final date = _date(cell(r, _Col.date), cell(r, _Col.time), dayFirst);
    if (date == null) continue;

    int? signed;
    if (split) {
      final inc = _amount(cell(r, _Col.income))?.abs() ?? 0;
      final exp = _amount(cell(r, _Col.expense))?.abs() ?? 0;
      signed = inc != 0 ? inc : (exp != 0 ? -exp : null);
      // Both columns may sit next to a plain amount column.
      if (signed == null && cols[_Col.amount] != null) {
        signed = _amount(cell(r, _Col.amount));
      }
    } else {
      signed = _amount(cell(r, _Col.amount));
    }
    if (signed == null || signed == 0) continue;

    TxType type;
    final typeText = cell(r, _Col.type).toLowerCase();
    if (hasType &&
        _has(typeText, ['transfer', 'переказ', 'перевод', 'trans'])) {
      skippedTransfers++;
      continue;
    } else if (hasType &&
        _has(typeText, [
          'income',
          'дох',
          'надход',
          'приход',
          'зарах',
          'поступ',
        ])) {
      type = TxType.income;
    } else if (hasType &&
        _has(typeText, ['exp', 'витр', 'расх', 'спис', 'outcome', 'spend'])) {
      type = TxType.expense;
    } else if (split || anyNegative) {
      type = signed > 0 ? TxType.income : TxType.expense;
    } else {
      type = TxType.expense;
    }
    final amount = signed.abs();

    final accountName = singleAccount
        ? (baseName.isEmpty ? 'Import' : baseName)
        : (cell(r, _Col.account).isEmpty ? '—' : cell(r, _Col.account));
    if (!accountNames.contains(accountName)) accountNames.add(accountName);
    final cur =
        _currency(cell(r, _Col.currency)) ??
        headerCurrency ??
        _currency(cell(r, _Col.amount));
    if (cur != null) accountCurrencies.putIfAbsent(accountName, () => cur);

    var categoryName = cell(r, _Col.category);
    if (categoryName.isEmpty) categoryName = cell(r, _Col.subcategory);
    final kind = type == TxType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    String? categoryId;
    if (categoryName.isNotEmpty) {
      final key = (kind, categoryName);
      if (!categoryKeys.contains(key)) categoryKeys.add(key);
      categoryId = _categoryId(kind, categoryName);
    }

    final notes = <String>{
      for (final i in cols.cols[_Col.note] ?? const <int>[])
        if (i < r.length && r[i].trim().isNotEmpty) r[i].trim(),
    };
    final merchant = cell(r, _Col.merchant);

    // Same row twice in one file is two entries; the same file imported
    // again gives the same ids, so nothing is duplicated.
    final sig = [
      date.toIso8601String(),
      amount,
      type.name,
      accountName,
      categoryName,
      merchant,
      ...notes,
    ].join('|');
    final n = seen[sig] = (seen[sig] ?? 0) + 1;
    txs.add(
      MoneyTransaction(
        id: 'tbl_${_hash('$sig|$n')}',
        amountMinor: amount,
        type: type,
        accountId: _accountId(accountName),
        categoryId: categoryId,
        merchant: merchant.isEmpty ? null : merchant,
        note: notes.isEmpty ? null : notes.join(' · '),
        date: date,
        source: TxSource.imported,
        currency: '', // set below, once the account's currency is known
      ),
    );

    final balance = _amount(cell(r, _Col.balance));
    if (balance != null) {
      final prev = balanceRows[accountName];
      // Latest row wins; for equal times, the one higher up in the file
      // (statements list the newest first).
      if (prev == null || date.isAfter(prev.date)) {
        balanceRows[accountName] = (date: date, balance: balance, index: index);
      }
    }
  }
  if (txs.isEmpty) throw const ImportException('no rows');

  String currencyOf(String name) => accountCurrencies[name] ?? fallbackCurrency;
  final idToName = {for (final n in accountNames) _accountId(n): n};
  for (var i = 0; i < txs.length; i++) {
    txs[i] = txs[i].copyWith(currency: currencyOf(idToName[txs[i].accountId]!));
  }

  // Starting balance: what makes the last known balance come out right.
  final moved = <String, int>{};
  for (final t in txs) {
    moved[t.accountId] = (moved[t.accountId] ?? 0) + t.signedMinor;
  }
  final accounts = <Account>[
    for (final (i, name) in accountNames.indexed)
      Account(
        id: _accountId(name),
        name: name,
        type: _accountType(name),
        colorValue: categoryPalette[(i + 5) % categoryPalette.length],
        currency: currencyOf(name),
        initialMinor: _initial(
          txs.where((t) => t.accountId == _accountId(name)),
          balanceRows[name],
        ),
        sortOrder: 100 + i,
      ),
  ];

  final usedColors = <int>[];
  final categories = <AppCategory>[
    for (final (i, (kind, name)) in categoryKeys.indexed)
      AppCategory(
        id: _categoryId(kind, name),
        name: name,
        colorValue: () {
          final c = suggestColor(usedColors);
          usedColors.add(c);
          if (usedColors.length == categoryPalette.length) usedColors.clear();
          return c;
        }(),
        kind: kind,
        sortOrder: (kind == CategoryKind.income ? 1000 : 0) + i,
      ),
  ];

  txs.sort((a, b) => b.date.compareTo(a.date));
  return ImportData(
    accounts: accounts,
    categories: categories,
    transactions: txs,
    transferCount: 0,
    fromTable: true,
    singleAccountId: singleAccount ? accounts.first.id : null,
    skippedTransfers: skippedTransfers,
  );
}

/// Balance before the first imported entry, from a "balance after" column:
/// the latest row's balance minus that row and everything before it.
int _initial(
  Iterable<MoneyTransaction> txs,
  ({DateTime date, int balance, int index})? last,
) {
  if (last == null) return 0;
  final upTo = txs.where((t) => !t.date.isAfter(last.date));
  return last.balance - upTo.fold(0, (a, t) => a + t.signedMinor);
}

String _accountId(String name) => 'tbl_acc_${_hash(name.toLowerCase())}';
String _categoryId(CategoryKind k, String name) =>
    'tbl_cat_${k.name}_${_hash(name.toLowerCase())}';

/// FNV-1a, as hex: short, stable ids.
String _hash(String s) {
  var h = 0x811c9dc5;
  for (final c in utf8.encode(s)) {
    h ^= c;
    h = (h * 0x01000193) & 0xFFFFFFFF;
  }
  return h.toRadixString(16).padLeft(8, '0');
}

AccountType _accountType(String name) {
  final n = name.toLowerCase();
  if (_has(n, ['cash', 'готів', 'налич', 'гаманець', 'кошел'])) {
    return AccountType.cash;
  }
  if (_has(n, [
    'card',
    'картк',
    'карта',
    'mono',
    'privat',
    'приват',
    'bank',
    'банк',
    'visa',
    'master',
  ])) {
    return AccountType.card;
  }
  return AccountType.other;
}

/// Signed minor units from "1 234,56", "-12.5", "(7.00)", "₴ 100" or an
/// Excel number such as "12.345000000000001".
int? _amount(String s) {
  final t = s.trim();
  if (t.isEmpty) return null;
  if (RegExp(r'^-?\d+\.\d+(E-?\d+)?$', caseSensitive: false).hasMatch(t) ||
      RegExp(r'^-?\d+$').hasMatch(t)) {
    final d = double.tryParse(t);
    if (d != null) return (d * 100).round();
  }
  return parseWalletAmount(t)?.minor;
}

String? _currency(String s) {
  final t = s.trim();
  if (RegExp(r'^[A-Za-z]{3}$').hasMatch(t)) return t.toUpperCase();
  if (t.isEmpty) return null;
  final c = parseWalletAmount('1 $t')?.currency;
  return c;
}

/// True unless some date in the file can only be month-first (e.g.
/// 12/31/2024).
bool _dayFirst(List<String> dates) {
  for (final d in dates) {
    final m = RegExp(r'^(\d{1,2})[./-](\d{1,2})[./-]\d{2,4}').firstMatch(d);
    if (m == null) continue;
    final a = int.parse(m.group(1)!), b = int.parse(m.group(2)!);
    if (a > 12) return true;
    if (b > 12) return false;
  }
  return true;
}

/// A date (and time) in the usual export formats, or an Excel serial day.
DateTime? _date(String s, String time, bool dayFirst) {
  final t = s.trim();
  if (t.isEmpty) return null;

  // Excel stores dates as days since 1899-12-30.
  final serial = double.tryParse(t);
  if (serial != null) {
    if (serial < 20000 || serial > 80000) return null;
    final ms = (serial * Duration.millisecondsPerDay).round();
    final d = DateTime.utc(1899, 12, 30).add(Duration(milliseconds: ms));
    return _withTime(
      DateTime(d.year, d.month, d.day, d.hour, d.minute, d.second),
      time,
    );
  }

  int y, mo, d;
  var rest = '';
  final iso = RegExp(
    r'^(\d{4})[-./](\d{1,2})[-./](\d{1,2})(.*)$',
  ).firstMatch(t);
  final local = RegExp(
    r'^(\d{1,2})[-./](\d{1,2})[-./](\d{2,4})(.*)$',
  ).firstMatch(t);
  if (iso != null) {
    y = int.parse(iso.group(1)!);
    mo = int.parse(iso.group(2)!);
    d = int.parse(iso.group(3)!);
    rest = iso.group(4)!;
  } else if (local != null) {
    final a = int.parse(local.group(1)!), b = int.parse(local.group(2)!);
    (d, mo) = dayFirst ? (a, b) : (b, a);
    y = int.parse(local.group(3)!);
    if (y < 100) y += 2000;
    rest = local.group(4)!;
  } else {
    final parsed = DateTime.tryParse(t);
    return parsed == null ? null : _withTime(parsed.toLocal(), time);
  }
  if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;

  // An ISO time with a zone ("…T10:00:00Z") is converted to local time.
  if (RegExp(r'^T.*(Z|[+-]\d{2}:?\d{2})$').hasMatch(rest)) {
    final p = DateTime.tryParse(t);
    if (p != null) return p.toLocal();
  }
  final day = DateTime(y, mo, d);
  final clock = _clock(rest.isNotEmpty ? rest : time);
  if (clock == null) return DateTime(y, mo, d, 12);
  return day.add(clock);
}

DateTime _withTime(DateTime d, String time) {
  final c = _clock(time);
  if (c == null) {
    return d.hour == 0 && d.minute == 0
        ? DateTime(d.year, d.month, d.day, 12)
        : d;
  }
  return DateTime(d.year, d.month, d.day).add(c);
}

/// "14:05", "14:05:33", "2:05 PM", "T14:05:33.000".
Duration? _clock(String s) {
  final m = RegExp(
    r'(\d{1,2}):(\d{2})(?::(\d{2}))?\s*([AaPp][Mm])?',
  ).firstMatch(s);
  if (m == null) return null;
  var h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2)!), sec = int.tryParse(m.group(3) ?? '') ?? 0;
  final ampm = m.group(4)?.toLowerCase();
  if (ampm == 'pm' && h < 12) h += 12;
  if (ampm == 'am' && h == 12) h = 0;
  if (h > 23 || min > 59) return null;
  return Duration(hours: h, minutes: min, seconds: sec);
}
