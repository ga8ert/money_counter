import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:money_counter/core/amount_parser.dart';
import 'package:money_counter/data/local_repository.dart';
import 'package:money_counter/data/models/money_transaction.dart';
import 'package:money_counter/data/models/pending_import.dart';
import 'package:money_counter/services/wallet_inbox.dart';
import 'package:money_counter/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('parseWalletAmount', () {
    void check(String raw, int minor, String? currency) {
      final r = parseWalletAmount(raw);
      expect(r, isNotNull, reason: raw);
      expect(r!.minor, minor, reason: raw);
      expect(r.currency, currency, reason: raw);
    }

    test('common formats', () {
      check('₴1 234,50', 123450, 'UAH');
      check('1 234,50 ₴', 123450, 'UAH');
      check(r'$12.99', 1299, 'USD');
      check('1,234.50 USD', 123450, 'USD');
      check('UAH 120.00', 12000, 'UAH');
      check('12,5 €', 1250, 'EUR');
      check('-4,00 €', -400, 'EUR');
      check('−₴85', -8500, 'UAH');
      check('1.234.567', 123456700, null);
      check('1,234', 123400, null);
      check('250', 25000, null);
      check('99,90 zł', 9990, 'PLN');
    });

    test('no number', () {
      expect(parseWalletAmount(''), isNull);
      expect(parseWalletAmount('₴'), isNull);
    });
  });

  test('decodeInboxItem', () {
    final p = decodeInboxItem({
      'id': 'x',
      'amount': '₴85,00',
      'merchant': '  Сільпо ',
      'card': '',
      'receivedAt': '2026-12-04T10:00:00Z',
    });
    expect(p.amountMinor, 8500);
    expect(p.currency, 'UAH');
    expect(p.merchant, 'Сільпо');
    expect(p.card, isNull);
  });

  group('sorting payments', () {
    late LocalRepository repo;
    late AppState state;

    PendingImport pay(
      String id,
      String amount, {
      String? merchant = 'Сільпо',
      String? card = 'MONO',
    }) => decodeInboxItem({
      'id': id,
      'amount': amount,
      'merchant': merchant,
      'card': card,
      'receivedAt': '2026-12-04T12:07:00Z',
    });

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      repo = LocalRepository(deviceLocale: const Locale('uk'));
      await repo.init();
      state = AppState(repo);
    });

    test('unknown card/shop waits for the dialog', () async {
      await repo.addPendingImports([pay('1', '101')]);
      expect(await state.autoResolveImports(), 0);
      expect(state.pendingImports, hasLength(1));
      expect(state.transactions, isEmpty);
    });

    test(
      'dialog choice is recorded and remembered for the next ones',
      () async {
        await repo.addPendingImports([
          pay('1', '101'),
          pay('2', '45,50', merchant: ' сільпо '), // same shop, other spelling
          pay('3', '20', merchant: 'АТБ'), // other shop: still needs dialog
        ]);
        await state.resolveImport(
          state.pendingImports.first,
          amountMinor: 10100,
          type: TxType.expense,
          accountId: 'a_card',
          categoryId: 'c_food',
        );

        expect(
          state.transactions.map((t) => t.id),
          unorderedEquals(['1', '2']),
        );
        final second = state.transactions.firstWhere((t) => t.id == '2');
        expect(second.amountMinor, 4550);
        expect(second.type, TxType.expense);
        expect(second.accountId, 'a_card');
        expect(second.categoryId, 'c_food');
        expect(state.balanceOf('a_card'), -14650);
        expect(state.pendingImports.single.id, '3');

        // Rules survive a restart.
        final reopened = LocalRepository(deviceLocale: const Locale('uk'));
        await reopened.init();
        expect(reopened.cardRules, {'mono': 'a_card'});
        expect(reopened.merchantRules, {'сільпо': 'c_food'});
      },
    );

    test('without "remember", nothing is learned', () async {
      await repo.addPendingImports([pay('1', '101'), pay('2', '5')]);
      await state.resolveImport(
        state.pendingImports.first,
        amountMinor: 10100,
        type: TxType.expense,
        accountId: 'a_card',
        categoryId: 'c_food',
        rememberCard: false,
        rememberMerchant: false,
      );
      expect(state.pendingImports.single.id, '2');
    });

    test('refund is income and needs an income category', () async {
      await repo.setCardRule('mono', 'a_card');
      await repo.setMerchantRule('сільпо', 'c_food'); // expense category
      await repo.addPendingImports([pay('r', '-12,00'), pay('p', '30')]);
      await state.autoResolveImports();
      // Purchase went in by itself; refund cannot use an expense category.
      expect(state.transactions.single.id, 'p');
      expect(AppState.importType(state.pendingImports.single), TxType.income);
    });

    test('rule pointing to a deleted account is ignored', () async {
      await repo.setCardRule('mono', 'gone');
      await repo.setMerchantRule('сільпо', 'c_food');
      await repo.addPendingImports([pay('1', '10')]);
      expect(await state.autoResolveImports(), 0);
    });

    test('discard drops a payment without a transaction', () async {
      await repo.addPendingImports([pay('1', '10')]);
      await state.discardImport('1');
      expect(state.pendingImports, isEmpty);
      expect(state.transactions, isEmpty);
    });
  });

  group('sync from the native inbox', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    const channel = MethodChannel('money_counter/wallet_inbox');
    late List<String> nativeInbox;

    setUp(() {
      nativeInbox = [
        '{"id":"1","amount":"₴85,00","merchant":"Сільпо","card":"Mono",'
            '"receivedAt":"2026-12-04T10:00:00Z"}',
        'not json',
      ];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            switch (call.method) {
              case 'peek':
                return List<String>.of(nativeInbox);
              case 'ack':
                final ids = ((call.arguments as Map)['ids'] as List).toSet();
                nativeInbox.removeWhere(
                  (j) => ids.any((id) => j.contains('"id":"$id"')),
                );
                return null;
            }
            return null;
          });
    });

    test('stores payments, acks them, and survives a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final repo = LocalRepository(deviceLocale: const Locale('uk'));
      await repo.init();
      final state = AppState(repo, walletInbox: WalletInbox());

      await state.syncWalletInbox();
      expect(state.pendingImports.single.merchant, 'Сільпо');
      expect(nativeInbox, ['not json']); // stored one was released

      // Same item delivered twice (e.g. ack failed) is not duplicated.
      nativeInbox.add(
        '{"id":"1","amount":"₴85,00","receivedAt":"2026-12-04T10:00:00Z"}',
      );
      await state.syncWalletInbox();
      expect(state.pendingImports, hasLength(1));

      final reopened = LocalRepository(deviceLocale: const Locale('uk'));
      await reopened.init();
      expect(reopened.pendingImports.single.amountMinor, 8500);
    });
  });
}
