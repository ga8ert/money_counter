import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/core/import_rules.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/app_category.dart';
import 'package:money_counter/data/models/category_group.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/services/file_import.dart';
import 'package:money_counter/services/import_data.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<(AppState, LocalRepository)> _fresh() async {
  SharedPreferences.setMockInitialValues({});
  final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
  await repo.init();
  return (AppState(repo), repo);
}

Future<ImportData> _read(Uint8List b) =>
    readImportFile(b, fileName: 'Azix.json', fallbackCurrency: 'UAH');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('export, then restore on a fresh install: everything is back', () async {
    final (a, _) = await _fresh();
    final cat = a.categoriesOf(CategoryKind.expense).first;
    await a.saveGroup(
      const CategoryGroup(id: 'g_x', name: 'Mine', colorValue: 0xFF123456),
    );
    await a.addManual(
      amountMinor: 1234,
      type: TxType.expense,
      accountId: 'a_card',
      categoryId: cat.id,
      note: 'обід',
    );
    await a.addTransfer(fromId: 'a_card', toId: 'a_cash', amountMinor: 500);
    await a.setMerchantCategory(ruleKey('Silpo'), cat.id);
    await a.setCurrency('EUR');
    final bytes = a.exportBackup();

    final (b, repoB) = await _fresh();
    final data = await _read(bytes);
    expect(data.transactionCount, 1);
    expect(data.transferCount, 1);
    await b.importBackup(data, replace: true);

    expect(b.currency, 'EUR');
    expect(
      jsonEncode([for (final t in b.transactions) t.toJson()]),
      jsonEncode([for (final t in a.transactions) t.toJson()]),
    );
    expect(b.accounts.map((x) => x.id), a.accounts.map((x) => x.id));
    expect(b.categories.length, a.categories.length);
    expect(b.groupById('g_x')?.name, 'Mine');
    expect(repoB.merchantRules[ruleKey('Silpo')], cat.id);
    expect(b.balanceOf('a_card'), a.balanceOf('a_card'));
  });

  test('restoring into the same app adds nothing twice', () async {
    final (a, _) = await _fresh();
    await a.addManual(
      amountMinor: 100,
      type: TxType.income,
      accountId: 'a_cash',
    );
    final data = await _read(a.exportBackup());
    final accounts = a.accounts.length, cats = a.categories.length;
    await a.importBackup(data, replace: false);
    expect(a.transactions.length, 1);
    expect((a.accounts.length, a.categories.length), (accounts, cats));
  });

  test('other JSON is not taken for a backup', () async {
    await expectLater(
      _read(Uint8List.fromList(utf8.encode('{"hello": 1}'))),
      throwsA(isA<ImportException>()),
    );
  });
}
