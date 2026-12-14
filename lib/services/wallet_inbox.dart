import 'dart:convert';

import 'package:flutter/services.dart';

import '../core/amount_parser.dart';
import '../data/models/pending_import.dart';

/// Reads payments that the iOS "Add Wallet payment" action stored
/// (ios/Runner/WalletInbox.swift). Does nothing on other platforms.
class WalletInbox {
  static const _channel = MethodChannel('money_counter/wallet_inbox');

  /// Called when a payment arrives while the app is running.
  void listen(void Function() onChanged) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'changed') onChanged();
    });
  }

  /// Waiting payments. They stay in the native inbox until [ack].
  Future<List<PendingImport>> peek() async {
    try {
      final raw = await _channel.invokeListMethod<String>('peek') ?? const [];
      return [for (final json in raw) ?_decode(json)];
    } on MissingPluginException {
      return const []; // not iOS
    }
  }

  Future<void> ack(Iterable<String> ids) async {
    try {
      await _channel.invokeMethod('ack', {'ids': ids.toList()});
    } on MissingPluginException {
      // not iOS
    }
  }

  static PendingImport? _decode(String json) {
    try {
      return decodeInboxItem(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

/// One native inbox item -> PendingImport. Public for tests.
PendingImport decodeInboxItem(Map<String, dynamic> j) {
  final rawAmount = (j['amount'] as String?) ?? '';
  final parsed = parseWalletAmount(rawAmount);
  String? clean(Object? v) {
    final s = (v as String?)?.trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  return PendingImport(
    id: j['id'] as String,
    rawAmount: rawAmount,
    amountMinor: parsed?.minor,
    currency: parsed?.currency,
    merchant: clean(j['merchant']),
    card: clean(j['card']),
    receivedAt:
        DateTime.tryParse((j['receivedAt'] as String?) ?? '')?.toLocal() ??
        DateTime.now(),
  );
}
