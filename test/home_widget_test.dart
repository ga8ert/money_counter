import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/main.dart';
import 'package:money_counter/services/home_widget_sync.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({});
  final repo = LocalRepository(deviceLocale: const Locale('uk', 'UA'));
  await repo.init();
  return AppState(repo);
}

void main() {
  setUpAll(() => initializeDateFormatting());

  test('widget data is formatted in the app language', () async {
    final s = await _state();
    await s.addManual(
      amountMinor: 4200,
      type: TxType.expense,
      accountId: 'a_card',
      categoryId: 'c_food',
      date: DateTime.now(),
    );
    final d = buildWidgetData(s, const Locale('uk'));
    expect(d['balanceLabel'], 'Загальний баланс');
    expect(d['expenseLabel'], 'Витрата');
    expect(d['balance'], contains('42'));
    expect(d['expense'], startsWith('−'));
    final recent = d['recent']! as List;
    expect(recent, hasLength(1));
    expect((recent.first as Map)['color'], matches(RegExp(r'^#[0-9a-f]{6}$')));
    expect(d['theme'], isNull);

    final en = buildWidgetData(s, const Locale('en'));
    expect(en['incomeLabel'], 'Income');
  });

  testWidgets('widget buttons open the add sheet with the right type', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    late AppState state;
    await tester.runAsync(() async => state = await _state());
    final links = StreamController<Uri>();
    addTearDown(links.close);

    await tester.pumpWidget(SpendApp(state: state, links: links.stream));
    await tester.pumpAndSettle();

    links.add(Uri.parse('moneycounter://add?type=income'));
    await tester.pumpAndSettle();
    final sheet = tester.widget<SegmentedButton<TxType?>>(
      find.byType(SegmentedButton<TxType?>),
    );
    expect(sheet.selected, {TxType.income});

    // A second tap (expense) replaces the open sheet.
    links.add(Uri.parse('moneycounter://add?type=expense'));
    await tester.pumpAndSettle();
    expect(find.byType(SegmentedButton<TxType?>), findsOneWidget);
    expect(
      tester
          .widget<SegmentedButton<TxType?>>(
            find.byType(SegmentedButton<TxType?>),
          )
          .selected,
      {TxType.expense},
    );
  });
}
