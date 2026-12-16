import 'package:flutter/services.dart';

/// One shared wallet in iCloud: its record zone and the zone's owner.
class CloudWalletRef {
  const CloudWalletRef(this.zone, this.owner);

  final String zone;
  final String owner;

  Map<String, Object?> get args => {'zone': zone, 'owner': owner};
}

/// Everything stored in one wallet's zone, as plain field maps (each with
/// its record name under 'id'; dates in milliseconds under keys ending in
/// "At").
class CloudSnapshot {
  const CloudSnapshot({
    required this.wallet,
    required this.members,
    required this.entries,
    required this.settles,
    this.shareUrl,
  });

  final Map<String, Object?> wallet;
  final List<Map<String, Object?>> members;
  final List<Map<String, Object?>> entries;
  final List<Map<String, Object?>> settles;
  final String? shareUrl;
}

/// Why a cloud call failed: 'noAccount' (not signed in to iCloud),
/// 'offline', 'gone' (the wallet was deleted or we were removed),
/// 'quota', 'cloud' (anything else).
class CloudException implements Exception {
  const CloudException(this.code, [this.message]);

  final String code;
  final String? message;

  bool get isOffline => code == 'offline';
  bool get isGone => code == 'gone';

  @override
  String toString() => 'CloudException($code, $message)';
}

/// Shared wallets in iCloud (ios/Runner/SharedWallets.swift). Only iOS has
/// it; elsewhere [status] reports iCloud as unavailable.
class SharedWalletsApi {
  static const _channel = MethodChannel('money_counter/shared_wallets');

  /// Every wallet's record zone is named so (the rest is a uuid).
  static const zonePrefix = 'wallet-';

  /// [onChanged]: something changed in the cloud that the app should pull.
  /// [onJoined]: the user opened an invitation link and joined that wallet.
  /// [onJoinFailed]: joining failed, with the CloudException code and
  /// iOS's description of the error.
  void listen(
    void Function() onChanged, {
    void Function(CloudWalletRef ref)? onJoined,
    void Function(String code, String? detail)? onJoinFailed,
  }) {
    _channel.setMethodCallHandler((call) async {
      final a = call.arguments is Map ? call.arguments as Map : const {};
      switch (call.method) {
        case 'changed':
          onChanged();
        case 'joined':
          onJoined?.call(
            CloudWalletRef(a['zone'] as String, a['owner'] as String),
          );
        case 'joinFailed':
          onJoinFailed?.call(
            a['code'] as String? ?? 'cloud',
            a['message'] as String?,
          );
      }
    });
  }

  /// Our iCloud user id, or null when iCloud is not available.
  Future<String?> userId() async {
    final r = await _call<Map>('status');
    if (r == null || r['available'] != true) return null;
    return r['userId'] as String?;
  }

  Future<List<CloudWalletRef>> list() async {
    final r = await _call<List>('list') ?? const [];
    return [
      for (final m in r.cast<Map>())
        CloudWalletRef(m['zone'] as String, m['owner'] as String),
    ];
  }

  /// Creates the wallet's zone with its Wallet and our Member record.
  Future<CloudWalletRef> create({
    required String zone,
    required Map<String, Object?> wallet,
    required Map<String, Object?> member,
  }) async {
    final owner = await _call<String>('create', {
      'zone': zone,
      'wallet': wallet,
      'member': member,
    });
    return CloudWalletRef(zone, owner ?? '__defaultOwner__');
  }

  Future<CloudSnapshot> fetch(CloudWalletRef ref) async {
    final r = await _call<Map>('fetch', ref.args) ?? const {};
    List<Map<String, Object?>> list(String key) => [
      for (final m in (r[key] as List? ?? const []).cast<Map>())
        m.cast<String, Object?>(),
    ];
    return CloudSnapshot(
      wallet: (r['wallet'] as Map?)?.cast<String, Object?>() ?? const {},
      members: list('members'),
      entries: list('entries'),
      settles: list('settles'),
      shareUrl: r['shareUrl'] as String?,
    );
  }

  /// Creates or overwrites one record with [fields].
  Future<void> save(
    CloudWalletRef ref,
    String type,
    String id,
    Map<String, Object?> fields,
  ) => _call<void>('save', {
    ...ref.args,
    'type': type,
    'id': id,
    'fields': fields,
  });

  Future<void> delete(CloudWalletRef ref, String id) =>
      _call<void>('delete', {...ref.args, 'id': id});

  /// Opens the share sheet with the wallet's invitation link.
  Future<void> invite(CloudWalletRef ref, {String? title, String? message}) =>
      _call<void>('invite', {
        ...ref.args,
        'title': ?title,
        'message': ?message,
      });

  /// The owner deletes the wallet for everyone; anyone else leaves it.
  Future<void> leave(CloudWalletRef ref) => _call<void>('leave', ref.args);

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      throw const CloudException('noAccount', 'not supported here');
    } on PlatformException catch (e) {
      throw CloudException(e.code, e.message);
    }
  }
}
