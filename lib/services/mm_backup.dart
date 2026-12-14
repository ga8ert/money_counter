import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:sqflite/sqflite.dart';

import '../data/models/account.dart';
import '../data/models/app_category.dart';
import '../data/models/money_transaction.dart';
import 'import_data.dart';

/// Tables read from the backup's database, as rows.
typedef MmRows = Map<String, List<Map<String, Object?>>>;

const _tables = [
  'account',
  'account_balance',
  'category',
  'transaction',
  'transfer',
  'sync_link',
  'syncable_settings',
];

/// Reads a `.mmbackup` file: a few padding bytes, then a zip with the
/// other app's SQLite database (MyFinance.db) inside.
Future<ImportData> readMmBackup(Uint8List bytes) async {
  final db = _extractDatabase(bytes);
  final dir = await Directory.systemTemp.createTemp('mmbackup');
  try {
    final path = '${dir.path}/backup.db';
    await File(path).writeAsBytes(db, flush: true);
    final database = await openDatabase(
      path,
      readOnly: true,
      singleInstance: false,
    );
    final rows = <String, List<Map<String, Object?>>>{};
    try {
      for (final t in _tables) {
        try {
          rows[t] = await database.rawQuery('SELECT * FROM "$t"');
        } on DatabaseException {
          rows[t] = const [];
        }
      }
    } finally {
      await database.close();
    }
    if ((rows['account'] ?? const []).isEmpty) {
      throw const ImportException('no accounts');
    }
    return mapMmBackup(rows);
  } finally {
    await dir.delete(recursive: true);
  }
}

Uint8List _extractDatabase(Uint8List bytes) {
  // Skip whatever comes before the zip's first local file header ("PK\3\4").
  var start = -1;
  for (var i = 0; i + 3 < bytes.length && i < 4096; i++) {
    if (bytes[i] == 0x50 &&
        bytes[i + 1] == 0x4B &&
        bytes[i + 2] == 0x03 &&
        bytes[i + 3] == 0x04) {
      start = i;
      break;
    }
  }
  if (start == -1) throw const ImportException('not a zip');
  final Archive archive;
  try {
    archive = ZipDecoder().decodeBytes(Uint8List.sublistView(bytes, start));
  } catch (_) {
    throw const ImportException('broken zip');
  }
  for (final f in archive.files) {
    if (f.isFile && f.name.toLowerCase().endsWith('.db')) {
      final data = f.readBytes();
      if (data != null) return data;
    }
  }
  throw const ImportException('no database');
}

/// Names of the other app's built-in categories, which it stores untitled.
const _builtInCategoryNames = <String, String>{
  'DefaultProducts': 'Продукти',
  'DefaultCafe': 'Кафе',
  'DefaultHealth': 'Здоров\'я',
  'DefaultLeisure': 'Дозвілля',
  'DefaultTransport': 'Транспорт',
  'DefaultEducation': 'Освіта',
  'DefaultPresents': 'Подарунки',
  'DefaultFamily': 'Сім\'я',
  'DefaultSport': 'Спорт',
  'DefaultHome': 'Дім',
  'DefaultSalary': 'Зарплата',
  'DefaultPresent': 'Подарунки',
  'DefaultPercents': 'Відсотки',
  'other_expense': 'Інше',
  'other_income': 'Інше',
};

const idPrefix = 'mm_';

/// Turns the backup's rows into this app's accounts, categories and
/// transactions. Ids are derived from the backup's, so importing the same
/// backup again overwrites instead of duplicating.
ImportData mapMmBackup(MmRows rows) {
  List<Map<String, Object?>> t(String name) => rows[name] ?? const [];

  // Which account / category each entry belongs to.
  final links = <String, Map<String, String>>{};
  for (final l in t('sync_link')) {
    if (_int(l['isRemoved']) == 1) continue;
    final entity = _str(l['entityUid']), type = _str(l['otherType']);
    final other = _str(l['otherUid']);
    if (entity == null || type == null || other == null) continue;
    (links[entity] ??= {})[type] = other;
  }

  // ---- Accounts ----
  final accountRows = {
    for (final a in t('account'))
      if (_str(a['uid']) != null) _str(a['uid'])!: a,
  };
  final usedAccounts = <String>{
    for (final e in links.values) ...[
      ?e['Account'],
      ?e['FromAccount'],
      ?e['ToAccount'],
    ],
  };
  final keptAccounts = <String, Map<String, Object?>>{
    for (final e in accountRows.entries)
      if (_int(e.value['isRemoved']) != 1 || usedAccounts.contains(e.key))
        e.key: e.value,
  };
  String accountCurrency(String uid) =>
      _str(keptAccounts[uid]?['currencyCode'])?.toUpperCase() ?? 'EUR';

  // ---- Categories ----
  final categoryRows = {
    for (final c in t('category'))
      if (_str(c['uid']) != null) _str(c['uid'])!: c,
  };
  final usedCategories = {for (final e in links.values) ?e['Category']};
  final categories = <AppCategory>[];
  for (final e in categoryRows.entries) {
    final c = e.value;
    if (_int(c['isRemoved']) == 1 && !usedCategories.contains(e.key)) continue;
    final title = _str(c['title']);
    categories.add(
      AppCategory(
        id: '$idPrefix${e.key}',
        name: (title == null || title.isEmpty)
            ? (_builtInCategoryNames[e.key] ?? e.key)
            : title,
        colorValue: _color(c['color']),
        kind: _str(c['type']) == 'Income'
            ? CategoryKind.income
            : CategoryKind.expense,
        // Income after expenses, each in the backup's order.
        sortOrder:
            (_str(c['type']) == 'Income' ? 1000 : 0) +
            (_int(c['position']) ?? 0),
      ),
    );
  }
  categories.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  for (var i = 0; i < categories.length; i++) {
    categories[i] = categories[i].copyWith(sortOrder: i);
  }
  final categoryIds = {for (final c in categories) c.id};

  // ---- Transactions ----
  final txs = <MoneyTransaction>[];
  for (final r in t('transaction')) {
    if (_int(r['isRemoved']) == 1) continue;
    final uid = _str(r['uid']);
    if (uid == null) continue;
    final accountUid = links[uid]?['Account'];
    if (accountUid == null || !keptAccounts.containsKey(accountUid)) continue;
    final accCur = accountCurrency(accountUid);
    // Paid in the account's currency: only the "real" amount is filled in.
    final realCur = _str(r['realCurrencyCode'])?.toUpperCase();
    final amount =
        _int(r['amountInAccountCurrency']) ??
        (realCur == null || realCur.isEmpty || realCur == accCur
            ? _int(r['amountInRealCurrency'])
            : null);
    if (amount == null || amount == 0) continue;
    var type = _str(r['type']) == 'Income' ? TxType.income : TxType.expense;
    if (amount < 0) {
      type = type == TxType.income ? TxType.expense : TxType.income;
    }
    final categoryId = links[uid]?['Category'];
    txs.add(
      MoneyTransaction(
        id: '$idPrefix$uid',
        amountMinor: amount.abs(),
        type: type,
        accountId: '$idPrefix$accountUid',
        categoryId:
            categoryId != null && categoryIds.contains('$idPrefix$categoryId')
            ? '$idPrefix$categoryId'
            : null,
        note: _nonEmpty(_str(r['comment'])),
        date: _date(r['date'], r['created']),
        source: TxSource.imported,
        currency: accCur,
      ),
    );
  }

  // ---- Transfers: an expense on one account, an income on the other ----
  var transfers = 0;
  for (final r in t('transfer')) {
    if (_int(r['isRemoved']) == 1) continue;
    final uid = _str(r['uid']);
    if (uid == null) continue;
    final from = links[uid]?['FromAccount'], to = links[uid]?['ToAccount'];
    if (from == null || to == null) continue;
    if (!keptAccounts.containsKey(from) || !keptAccounts.containsKey(to)) {
      continue;
    }
    final out = _int(r['fromAmount']);
    // Same currency on both ends: only the "from" amount is filled in.
    final inn = _int(r['toAmount']) ?? out;
    if (out == null || inn == null || out == 0) continue;
    final date = _date(r['date'], r['created']);
    final note = _nonEmpty(_str(r['comment']));
    final id = '$idPrefix$uid';
    txs
      ..add(
        MoneyTransaction(
          id: '${id}_out',
          amountMinor: out.abs(),
          type: TxType.expense,
          accountId: '$idPrefix$from',
          note: note,
          date: date,
          source: TxSource.imported,
          currency: accountCurrency(from),
          transferId: id,
        ),
      )
      ..add(
        MoneyTransaction(
          id: '${id}_in',
          amountMinor: inn.abs(),
          type: TxType.income,
          accountId: '$idPrefix$to',
          note: note,
          date: date,
          source: TxSource.imported,
          currency: accountCurrency(to),
          transferId: id,
        ),
      );
    transfers++;
  }

  // ---- Accounts, with a starting balance that makes today's balance match
  // the backup's ----
  final moved = <String, int>{};
  for (final tx in txs) {
    moved[tx.accountId] = (moved[tx.accountId] ?? 0) + tx.signedMinor;
  }
  final balances = {
    for (final b in t('account_balance'))
      if (_str(b['uid']) != null) _str(b['uid'])!: _int(b['value']) ?? 0,
  };
  final accounts = <Account>[
    for (final e in keptAccounts.entries)
      Account(
        id: '$idPrefix${e.key}',
        name: _str(e.value['title']) ?? '',
        type: _accountType(_str(e.value['icon'])),
        colorValue: _color(e.value['color']),
        currency: accountCurrency(e.key),
        initialMinor: balances.containsKey(e.key)
            ? balances[e.key]! - (moved['$idPrefix${e.key}'] ?? 0)
            : 0,
        includeInTotal: _int(e.value['ignoreInBalance']) != 1,
        sortOrder: _int(e.value['position']) ?? 0,
      ),
  ]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  String? mainCurrency;
  for (final s in t('syncable_settings')) {
    if (_str(s['uid']) == 'defaultCurrencyCode') {
      mainCurrency = _nonEmpty(_str(s['value']))?.toUpperCase();
    }
  }

  txs.sort((a, b) => b.date.compareTo(a.date));
  return ImportData(
    accounts: accounts,
    categories: categories,
    transactions: txs,
    transferCount: transfers,
    mainCurrency: mainCurrency,
  );
}

AccountType _accountType(String? icon) => switch (icon) {
  'cards' || 'card' || 'euro' || 'bank' || 'credit_card' => AccountType.card,
  'cash' || 'dollar' || 'zcash' || 'wallet' || 'coins' => AccountType.cash,
  'ton' ||
  'tether' ||
  'bitcoin' ||
  'graph' ||
  'piggy_bank' => AccountType.investment,
  _ => AccountType.other,
};

/// The backup keeps a calendar day and, separately, when the entry was made
/// (UTC). Use that time of day when it falls on the same day, else noon.
DateTime _date(Object? day, Object? created) {
  final d = DateTime.tryParse(_str(day) ?? '');
  final c = DateTime.tryParse(_str(created) ?? '')?.toLocal();
  if (d == null) return c ?? DateTime.now();
  if (c != null && c.year == d.year && c.month == d.month && c.day == d.day) {
    return c;
  }
  return DateTime(d.year, d.month, d.day, 12);
}

int _color(Object? v) {
  final c = _int(v);
  if (c == null || c == 0) return 0xFF90A4AE;
  return c & 0xFFFFFFFF | 0xFF000000;
}

String? _str(Object? v) => v?.toString();

String? _nonEmpty(String? s) {
  final t = s?.trim();
  return t == null || t.isEmpty ? null : t;
}

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.round(),
  String s => int.tryParse(s.trim()),
  _ => null,
};
