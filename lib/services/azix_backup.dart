import 'dart:convert';
import 'dart:typed_data';

import '../data/models/account.dart';
import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import '../data/models/money_transaction.dart';
import 'import_data.dart';

/// This app's own backup: one JSON file with everything needed to restore
/// the app on another phone or after a reinstall.
const azixBackupFormat = 'azix-backup';
const azixBackupVersion = 1;

Uint8List writeAzixBackup({
  required String currency,
  required List<Account> accounts,
  required List<AppCategory> categories,
  required List<CategoryGroup> groups,
  required List<MoneyTransaction> transactions,
  required Map<String, String> cardRules,
  required Map<String, String> merchantRules,
  DateTime? now,
}) {
  final json = {
    'format': azixBackupFormat,
    'version': azixBackupVersion,
    'exportedAt': (now ?? DateTime.now()).toIso8601String(),
    'currency': currency,
    'accounts': [for (final a in accounts) a.toJson()],
    'categories': [for (final c in categories) c.toJson()],
    'groups': [for (final g in groups) g.toJson()],
    'transactions': [for (final t in transactions) t.toJson()],
    'cardRules': cardRules,
    'merchantRules': merchantRules,
  };
  return Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent(' ').convert(json)),
  );
}

/// The backup in [bytes], or null if it is not one of ours.
ImportData? readAzixBackup(Uint8List bytes) {
  var start = 0;
  while (start < bytes.length && bytes[start] <= 0x20) {
    start++;
  }
  // UTF-8 BOM, in case another app rewrote the file.
  if (bytes.length >= start + 3 &&
      bytes[start] == 0xEF &&
      bytes[start + 1] == 0xBB &&
      bytes[start + 2] == 0xBF) {
    start += 3;
  }
  if (start >= bytes.length || bytes[start] != 0x7B /* { */ ) return null;
  final Object? json;
  try {
    json = jsonDecode(utf8.decode(Uint8List.sublistView(bytes, start)));
  } on FormatException {
    return null;
  }
  if (json is! Map || json['format'] != azixBackupFormat) return null;
  final Map<dynamic, dynamic> data = json;
  if ((data['version'] as num? ?? 0) > azixBackupVersion) {
    throw const ImportException('backup from a newer version');
  }
  try {
    List<T> list<T>(String key, T Function(Map<String, dynamic>) read) => [
      for (final e in (data[key] as List? ?? const []))
        read((e as Map).cast<String, dynamic>()),
    ];
    final txs = list('transactions', MoneyTransaction.fromJson)
      ..sort((a, b) => b.date.compareTo(a.date));
    final transferIds = {
      for (final t in txs)
        if (t.transferId != null) t.transferId!,
    };
    return ImportData(
      accounts: list('accounts', Account.fromJson),
      categories: list('categories', AppCategory.fromJson),
      groups: list('groups', CategoryGroup.fromJson),
      transactions: txs,
      transferCount: transferIds.length,
      mainCurrency: data['currency'] as String?,
      cardRules: (data['cardRules'] as Map? ?? const {}).cast<String, String>(),
      merchantRules: (data['merchantRules'] as Map? ?? const {})
          .cast<String, String>(),
    );
  } catch (_) {
    throw const ImportException('broken backup');
  }
}
