import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/app_category.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/services/file_import.dart';
import 'package:money_counter/services/import_data.dart';
import 'package:money_counter/services/table_import.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ImportData> _read(String text, {String name = 'export.csv'}) =>
    readImportFile(
      Uint8List.fromList(utf8.encode(text)),
      fileName: name,
      fallbackCurrency: 'UAH',
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bank statement: signed amounts, one account, balance', () async {
    // monobank-style: newest first, quoted, comma separated.
    final d = await _read(
      '"Дата i час операції","Деталі операції","MCC",'
      '"Сума в валюті картки (UAH)","Сума в валюті операції","Валюта",'
      '"Курс","Сума комісій (UAH)","Сума кешбеку (UAH)",'
      '"Залишок після операції"\n'
      '"05.11.2026 18:40:12","Сільпо","5411","-250.50","-250.50","UAH",'
      '"—","0.00","2.50","1749.50"\n'
      '"01.11.2026 09:00:00","Зарплата","4829","2000.00","2000.00","UAH",'
      '"—","0.00","0.00","2000.00"\n',
      name: 'mono_black.csv',
    );
    expect(d.accounts.single.name, 'mono_black');
    expect(d.accounts.single.currency, 'UAH');
    expect(d.singleAccountId, d.accounts.single.id);
    expect(d.accounts.single.initialMinor, 0);
    final silpo = d.transactions.first;
    expect((silpo.type, silpo.amountMinor), (TxType.expense, 25050));
    expect(silpo.note, 'Сільпо');
    expect(silpo.date, DateTime(2026, 11, 5, 18, 40, 12));
    expect(d.transactions.last.type, TxType.income);
  });

  test('money app export: type and category columns, semicolons', () async {
    final d = await _read(
      'Date;Account;Category;Amount;Currency;Note;Type\n'
      '2026-10-01;Cash;Food;12,50;EUR;lunch;Expense\n'
      '2026-10-02;Cash;Food;3,00;EUR;;Expense\n'
      '2026-10-03;Card;Salary;1 000,00;EUR;;Income\n'
      '2026-10-04;Card;;50,00;EUR;;Transfer\n',
    );
    expect(d.accounts.map((a) => (a.name, a.currency)), [
      ('Cash', 'EUR'),
      ('Card', 'EUR'),
    ]);
    expect(d.categories.map((c) => (c.name, c.kind)), [
      ('Food', CategoryKind.expense),
      ('Salary', CategoryKind.income),
    ]);
    expect(d.transactionCount, 3);
    expect(d.skippedTransfers, 1);
    expect(d.singleAccountId, isNull);
    final salary = d.transactions.firstWhere((t) => t.type == TxType.income);
    expect(salary.amountMinor, 100000);
  });

  test('positive-only amounts are spending; US dates month-first', () async {
    final d = await _read(
      'date,category,amount\n'
      '12/31/2025,Gifts,40\n'
      '1/2/2026,Food,7.25\n',
    );
    expect(d.transactions.every((t) => t.type == TxType.expense), isTrue);
    expect(
      d.transactions.map((t) => t.date),
      containsAll([DateTime(2025, 12, 31, 12), DateTime(2026, 1, 2, 12)]),
    );
  });

  test('Windows-1251 and separate income / expense columns', () {
    final cp = <int>[
      ...[0xC4, 0xE0, 0xF2, 0xE0], 0x3B, // Дата;
      ...[0xCA, 0xE0, 0xF2, 0xE5, 0xE3, 0xEE, 0xF0, 0xB3, 0xFF], 0x3B,
      ...[0xC4, 0xEE, 0xF5, 0xB3, 0xE4], 0x3B, // Дохід
      ...[0xC2, 0xE8, 0xF2, 0xF0, 0xE0, 0xF2, 0xE0], 0x0A, // Витрата
      ...ascii.encode('03.02.2026;'), 0xC0, ...ascii.encode(';;15\n'),
      ...ascii.encode('04.02.2026;'), 0xC1, ...ascii.encode(';100;\n'),
    ];
    final d = mapTable(
      readCsvBytes(Uint8List.fromList(cp)),
      fileName: 'x.csv',
      fallbackCurrency: 'UAH',
    );
    expect(d.categories.map((c) => c.name), ['А', 'Б']);
    expect(d.transactions.map((t) => t.signedMinor), [10000, -1500]);
  });

  test('Excel workbook', () async {
    String xml(String s) => '<?xml version="1.0"?>$s';
    final archive = Archive()
      ..add(
        ArchiveFile.string(
          'xl/workbook.xml',
          xml(
            '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" '
            'xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">'
            '<sheets><sheet name="Data" sheetId="1" r:id="rId1"/></sheets></workbook>',
          ),
        ),
      )
      ..add(
        ArchiveFile.string(
          'xl/_rels/workbook.xml.rels',
          xml(
            '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
            '<Relationship Id="rId1" Target="worksheets/data.xml"/></Relationships>',
          ),
        ),
      )
      ..add(
        ArchiveFile.string(
          'xl/sharedStrings.xml',
          xml(
            '<sst><si><t>Period</t></si><si><t>Category</t></si>'
            '<si><t>Amount</t></si><si><t>Income/Expense</t></si>'
            '<si><t>Taxi</t></si><si><t>Exp.</t></si></sst>',
          ),
        ),
      )
      ..add(
        ArchiveFile.string(
          'xl/worksheets/data.xml',
          xml(
            '<worksheet><sheetData>'
            '<row r="1"><c r="A1" t="s"><v>0</v></c><c r="B1" t="s"><v>1</v></c>'
            '<c r="C1" t="s"><v>2</v></c><c r="D1" t="s"><v>3</v></c></row>'
            // 46000.75 = 2025-12-09 18:00
            '<row r="2"><c r="A2"><v>46000.75</v></c><c r="B2" t="s"><v>4</v></c>'
            '<c r="C2"><v>123.40000000000001</v></c><c r="D2" t="s"><v>5</v></c></row>'
            '</sheetData></worksheet>',
          ),
        ),
      );
    final d = await readImportFile(
      Uint8List.fromList(ZipEncoder().encodeBytes(archive)),
      fileName: 'book.xlsx',
      fallbackCurrency: 'PLN',
    );
    final t = d.transactions.single;
    expect((t.amountMinor, t.type, t.currency), (12340, TxType.expense, 'PLN'));
    expect(t.date, DateTime(2025, 12, 9, 18));
    expect(d.categories.single.name, 'Taxi');
  });

  test('not a table of transactions', () async {
    await expectLater(_read('hello\nworld\n'), throwsA(isA<ImportException>()));
  });

  test('adding a table reuses accounts and categories by name', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
    await repo.init();
    final state = AppState(repo);
    final food = state.categoriesOf(CategoryKind.expense).first;
    final accounts = state.accounts.length;

    var d = await _read('date,category,amount\n2026-01-05,food,-5\n');
    d = d.intoAccount(state.accounts.first);
    d = d.reuseExisting(
      accounts: state.accounts,
      categories: state.categories,
      accountName: (a) => a.name,
      categoryName: (c) => c.id == food.id ? 'Food' : c.id,
    );
    await state.importBackup(d, replace: false);
    // Imported twice: same ids, no duplicates.
    await state.importBackup(d, replace: false);

    expect(state.accounts.length, accounts);
    final t = state.transactions.single;
    expect(t.accountId, state.accounts.first.id);
    expect(t.categoryId, food.id);
  });
}
