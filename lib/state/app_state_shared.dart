part of 'app_state.dart';

/// Shared wallets: accounts that live in iCloud and that several people
/// see and change (ios/Runner/SharedWallets.swift does the CloudKit part).
///
/// Locally a shared wallet is an ordinary account (id `sw_<zone>`) with its
/// transactions, so balances, statistics and the lists work as for any
/// account. Changes made here go to an outbox that is uploaded as soon as
/// possible; a sync pulls every wallet from iCloud and replaces the local
/// copy, keeping changes that are still waiting in the outbox.
mixin _SharedWallets on ChangeNotifier {
  Repository get _repo;
  SharedWalletsApi? get _cloud;
  List<Account> get accounts;
  List<MoneyTransaction> get transactions;
  Account? accountById(String? id);
  AppCategory? categoryById(String? id);
  List<AppCategory> get categories;
  String newId();

  String? _cloudUserId;
  bool _cloudChecked = false;
  String? _sharedError;
  Timer? _sharedTimer;

  /// Wallets just joined by a link: synced (and not taken for removed)
  /// until iCloud lists them too.
  final _joinedRefs = <String, CloudWalletRef>{};
  final _joins = StreamController<SharedJoin>.broadcast();

  /// What went wrong with a zone in the last sync, for the join message.
  final _zoneIssues = <String, String>{};
  String? _sharedErrorDetail;

  /// Results of opening invitation links, for a message on screen.
  Stream<SharedJoin> get sharedJoins => _joins.stream;

  /// Shared wallets exist on this platform at all (iOS).
  bool get sharedWalletsSupported => _cloud != null;

  /// Signed in to iCloud. False until the first check has finished.
  bool get cloudAvailable => _cloudUserId != null;

  /// The iCloud check has run at least once.
  bool get cloudChecked => _cloudChecked;

  /// Code of the last failed sync ('offline', 'noAccount' ...), or null.
  String? get sharedError =>
      _sharedError ?? (_uploadError != null ? 'cloud' : null);

  /// iOS's words about [sharedError], to find the cause.
  String? get sharedErrorDetail => _sharedErrorDetail ?? _uploadError;

  /// Why the last change could not be saved in iCloud (it was dropped).
  String? _uploadError;

  /// Our iCloud user id (remembered, so it is known offline too).
  String? get myCloudId => _cloudUserId ?? _st['userId'] as String?;

  /// The name the others see us by.
  String get mySharedName => (_st['myName'] as String?) ?? '';

  Map<String, dynamic> get _st => _repo.sharedState;

  Future<void> _saveSt(Map<String, dynamic> changes) =>
      _repo.saveSharedState({..._st, ...changes});

  List<Map<String, dynamic>> get _outbox => [
    for (final o in (_st['outbox'] as List? ?? const []))
      (o as Map).cast<String, dynamic>(),
  ];

  Map<String, dynamic> _meta(String accountId) =>
      ((_st['wallets'] as Map?)?[accountId] as Map?)?.cast<String, dynamic>() ??
      {};

  Future<void> _saveMeta(String accountId, Map<String, dynamic>? meta) {
    final all = {...((_st['wallets'] as Map?) ?? const {})};
    if (meta == null) {
      all.remove(accountId);
    } else {
      all[accountId] = meta;
    }
    return _saveSt({'wallets': all});
  }

  static CloudWalletRef? _refOf(Account? a) {
    final zone = a?.sharedZone;
    if (zone == null) return null;
    return CloudWalletRef(zone, a!.sharedOwner ?? Account.ownOwnerName);
  }

  // ---------- Reading ----------

  /// Members of a shared wallet: iCloud user id -> name.
  Map<String, String> sharedMembers(String accountId) => {
    for (final e in ((_meta(accountId)['members'] as Map?) ?? const {}).entries)
      e.key as String: e.value as String,
  };

  /// Money handed over directly between members, newest first.
  List<Settlement> settlementsOf(String accountId) => [
    for (final s in (_meta(accountId)['settles'] as List? ?? const []))
      if (s is Map)
        Settlement(
          id: s['id'] as String,
          fromId: s['fromId'] as String,
          toId: s['toId'] as String,
          amountMinor: _int(s['amountMinor']),
          date: DateTime.fromMillisecondsSinceEpoch(_int(s['dateAt'])),
        ),
  ]..sort((a, b) => b.date.compareTo(a.date));

  /// Who put in how much and who owes whom.
  ({List<MemberBalance> members, List<Debt> debts}) sharedBalancesOf(
    String accountId,
  ) {
    final a = accountById(accountId);
    return sharedBalances(
      members: sharedMembers(accountId),
      transactions: [
        for (final t in transactions)
          if (t.accountId == accountId) t,
      ],
      settlements: settlementsOf(accountId),
      createdBy: _meta(accountId)['createdBy'] as String?,
      initialMinor: a?.initialMinor ?? 0,
    );
  }

  /// Name of a member of a wallet, '?' if unknown.
  String memberName(String accountId, String userId) {
    final m = sharedMembers(accountId)[userId];
    if (m != null && m.isNotEmpty) return m;
    for (final t in transactions) {
      if (t.accountId == accountId && t.authorId == userId) {
        if (t.authorName case final n?) return n;
      }
    }
    return '?';
  }

  // ---------- Changing ----------

  /// The name the others see; saved into every wallet we are in.
  Future<void> setMySharedName(String name) async {
    name = name.trim();
    if (name.isEmpty || name == mySharedName) return;
    await _saveSt({'myName': name});
    final me = myCloudId;
    if (me != null) {
      for (final a in accounts.where((a) => a.isShared)) {
        await _queue(a, 'save', 'Member', me, {'name': name});
        await _saveMeta(a.id, {
          ..._meta(a.id),
          'members': {...sharedMembers(a.id), me: name},
        });
      }
    }
    notifyListeners();
    unawaited(_flushOutbox());
  }

  /// Creates a shared wallet in iCloud. Null when it worked.
  Future<CloudException?> createSharedWallet({
    required String name,
    required String currency,
    int initialMinor = 0,
  }) async {
    final cloud = _cloud;
    if (cloud == null) return const CloudException('noAccount');
    try {
      final me = _cloudUserId ?? await cloud.userId();
      if (me == null) return const CloudException('noAccount');
      _cloudUserId = me;
      final zone = '${SharedWalletsApi.zonePrefix}${newId()}';
      final now = DateTime.now().millisecondsSinceEpoch;
      final ref = await cloud.create(
        zone: zone,
        wallet: {
          'name': name,
          'currency': currency,
          'initialMinor': initialMinor,
          'createdBy': me,
          'createdAt': now,
        },
        member: {'id': me, 'name': mySharedName, 'joinedAt': now},
      );
      final id = 'sw_$zone';
      await _repo.replaceSharedWallet(
        Account(
          id: id,
          name: name,
          type: AccountType.other,
          colorValue: 0xFF111111,
          currency: currency,
          initialMinor: initialMinor,
          sortOrder: _nextAccountOrder,
          sharedZone: ref.zone,
          sharedOwner: ref.owner,
        ),
        const [],
      );
      await _saveMeta(id, {
        'members': {me: mySharedName},
        'createdBy': me,
      });
      notifyListeners();
      _startSharedTimer();
      return null;
    } on CloudException catch (e) {
      return e;
    }
  }

  /// Opens the share sheet with an invitation link to the wallet.
  Future<CloudException?> inviteToSharedWallet(
    String accountId, {
    String? message,
  }) async {
    final a = accountById(accountId), ref = _refOf(a), cloud = _cloud;
    if (ref == null || cloud == null) return const CloudException('gone');
    try {
      await cloud.invite(ref, title: a!.name, message: message);
      return null;
    } on CloudException catch (e) {
      return e;
    }
  }

  /// The creator deletes the wallet for everyone, anyone else leaves it.
  Future<CloudException?> leaveSharedWallet(String accountId) async {
    final a = accountById(accountId), ref = _refOf(a), cloud = _cloud;
    if (ref == null || cloud == null) return const CloudException('gone');
    try {
      await cloud.leave(ref);
    } on CloudException catch (e) {
      if (!e.isGone) return e;
    }
    await _repo.deleteAccount(accountId);
    await _saveMeta(accountId, null);
    await _saveSt({
      'outbox': [
        for (final o in _outbox)
          if (o['zone'] != ref.zone) o,
      ],
    });
    notifyListeners();
    return null;
  }

  Future<void> renameSharedWallet(String accountId, String name) async {
    final a = accountById(accountId);
    name = name.trim();
    if (a == null || !a.isShared || name.isEmpty) return;
    final renamed = a.copyWith(name: name);
    await _repo.upsertAccount(renamed);
    await _queue(renamed, 'save', 'Wallet', 'wallet', {'name': name});
    notifyListeners();
    unawaited(_flushOutbox());
  }

  /// [fromId] gave [toId] [amountMinor] directly (outside the wallet).
  Future<void> addSettlement(
    String accountId, {
    required String fromId,
    required String toId,
    required int amountMinor,
  }) async {
    final a = accountById(accountId);
    if (a == null || amountMinor <= 0) return;
    final s = {
      'id': newId(),
      'fromId': fromId,
      'toId': toId,
      'amountMinor': amountMinor,
      'dateAt': DateTime.now().millisecondsSinceEpoch,
      'authorId': myCloudId ?? '',
    };
    final meta = _meta(accountId);
    await _saveMeta(accountId, {
      ...meta,
      'settles': [...(meta['settles'] as List? ?? const []), s],
    });
    await _queue(a, 'save', 'Settle', s['id'] as String, {...s}..remove('id'));
    notifyListeners();
    unawaited(_flushOutbox());
  }

  Future<void> deleteSettlement(String accountId, String id) async {
    final a = accountById(accountId);
    if (a == null) return;
    final meta = _meta(accountId);
    await _saveMeta(accountId, {
      ...meta,
      'settles': [
        for (final s in (meta['settles'] as List? ?? const []))
          if (s is Map && s['id'] != id) s,
      ],
    });
    await _queue(a, 'delete', 'Settle', id, null);
    notifyListeners();
    unawaited(_flushOutbox());
  }

  int get _nextAccountOrder =>
      accounts.fold(-1, (m, a) => a.sortOrder > m ? a.sortOrder : m) + 1;

  // ---------- Transactions of shared wallets ----------
  // AppState writes every transaction through these, so a change to a shared
  // wallet also goes to iCloud.

  MoneyTransaction _stamp(MoneyTransaction t) =>
      t.withAuthor(myCloudId, mySharedName.isEmpty ? null : mySharedName);

  Future<void> _addTx(MoneyTransaction t) async {
    final a = accountById(t.accountId);
    if (a != null && a.isShared) t = _stamp(t);
    await _repo.addTransaction(t);
    if (a != null && a.isShared) {
      await _queue(a, 'save', 'Entry', t.id, _entryFields(t));
      unawaited(_flushOutbox());
    }
  }

  Future<void> _updateTx(MoneyTransaction t) async {
    MoneyTransaction? before;
    for (final x in transactions) {
      if (x.id == t.id) before = x;
    }
    final a = accountById(t.accountId);
    if (a != null && a.isShared && t.authorId == null) t = _stamp(t);
    await _repo.updateTransaction(t);
    var queued = false;
    if (before != null && before.accountId != t.accountId) {
      final b = accountById(before.accountId);
      if (b != null && b.isShared) {
        await _queue(b, 'delete', 'Entry', t.id, null);
        queued = true;
      }
    }
    if (a != null && a.isShared) {
      await _queue(a, 'save', 'Entry', t.id, _entryFields(t));
      queued = true;
    }
    if (queued) unawaited(_flushOutbox());
  }

  Future<void> _deleteTx(String id) async {
    MoneyTransaction? t;
    for (final x in transactions) {
      if (x.id == id) t = x;
    }
    await _repo.deleteTransaction(id);
    final a = accountById(t?.accountId);
    if (a != null && a.isShared) {
      await _queue(a, 'delete', 'Entry', id, null);
      unawaited(_flushOutbox());
    }
  }

  Map<String, Object?> _entryFields(MoneyTransaction t) {
    final c = categoryById(t.categoryId);
    return {
      'kind': t.type.name,
      'amountMinor': t.amountMinor,
      'currency': t.currency,
      'categoryId': t.categoryId ?? '',
      // Custom categories have other ids on other phones: matched by name.
      'categoryName': c?.name ?? '',
      'merchant': t.merchant ?? '',
      'note': t.note ?? '',
      'dateAt': t.date.millisecondsSinceEpoch,
      'transferId': t.transferId ?? '',
      'source': t.source.name,
      'authorId': t.authorId ?? '',
      'authorName': t.authorName ?? '',
    };
  }

  MoneyTransaction? _txFromEntry(
    Map<String, Object?> e,
    Account account,
    Map<String, String> members,
  ) {
    String? str(String k) {
      final v = e[k];
      return v is String && v.isNotEmpty ? v : null;
    }

    final amount = _int(e['amountMinor']);
    final id = str('id');
    if (amount <= 0 || id == null) return null;
    final type = e['kind'] == 'income' ? TxType.income : TxType.expense;
    final author = str('authorId');
    return MoneyTransaction(
      id: id,
      amountMinor: amount,
      type: type,
      accountId: account.id,
      categoryId: _matchCategory(str('categoryId'), str('categoryName'), type),
      merchant: str('merchant'),
      note: str('note'),
      date: DateTime.fromMillisecondsSinceEpoch(_int(e['dateAt'])),
      source: TxSource.values.asNameMap()[e['source']] ?? TxSource.manual,
      currency: account.currency,
      transferId: str('transferId'),
      authorId: author,
      authorName: members[author] ?? str('authorName'),
    );
  }

  /// Our category for one from another phone: the same id (built-in ones
  /// are the same everywhere), else one of ours with the same name.
  String? _matchCategory(String? id, String? name, TxType type) {
    final kind = type == TxType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    final c = categoryById(id);
    if (c != null && c.kind == kind) return c.id;
    if (name == null) return null;
    final n = name.trim().toLowerCase();
    for (final c in categories) {
      if (c.kind == kind && c.name.trim().toLowerCase() == n) return c.id;
    }
    return null;
  }

  static int _int(Object? v) => v is num ? v.toInt() : 0;

  // ---------- Outbox ----------

  /// Remembers a change for iCloud. A newer change to the same record
  /// replaces an older one that was not uploaded yet.
  Future<void> _queue(
    Account a,
    String op,
    String type,
    String id,
    Map<String, Object?>? fields,
  ) {
    final ref = _refOf(a)!;
    return _saveSt({
      'outbox': [
        for (final o in _outbox)
          if (!(o['zone'] == ref.zone && o['type'] == type && o['id'] == id)) o,
        {
          'op': op,
          'zone': ref.zone,
          'owner': ref.owner,
          'type': type,
          'id': id,
          'fields': ?fields,
        },
      ],
    });
  }

  Future<void>? _flushing;

  Future<void> _flushOutbox() {
    final running = _flushing;
    if (running != null) return running.then((_) => _flushOutbox());
    return _flushing = _doFlush().whenComplete(() => _flushing = null);
  }

  /// Uploads waiting changes in order. Stops at the first one that fails
  /// for a reason that may pass (offline...), to try again on next sync.
  Future<void> _doFlush() async {
    final cloud = _cloud;
    if (cloud == null) return;
    while (true) {
      final ops = _outbox;
      if (ops.isEmpty) return;
      final o = ops.first;
      final ref = CloudWalletRef(o['zone'] as String, o['owner'] as String);
      try {
        if (o['op'] == 'delete') {
          await cloud.delete(ref, o['id'] as String);
        } else {
          await cloud.save(
            ref,
            o['type'] as String,
            o['id'] as String,
            (o['fields'] as Map).cast<String, Object?>(),
          );
        }
        _uploadError = null;
      } on CloudException catch (e) {
        // The wallet is gone, or the change can never be saved: drop it.
        if (!e.isGone && e.code != 'cloud') {
          _sharedError = e.code;
          return;
        }
        if (e.code == 'cloud') _uploadError = e.message ?? 'cloud';
      }
      final sent = jsonEncode(o);
      await _saveSt({
        'outbox': [
          for (final x in _outbox)
            if (jsonEncode(x) != sent) x,
        ],
      });
    }
  }

  // ---------- Sync ----------

  Future<void>? _sharedSyncing;
  bool _syncAgain = false;

  /// Uploads waiting changes, then pulls every shared wallet from iCloud.
  /// Asked while a sync runs: one more sync follows it, so a change that
  /// came in meanwhile (e.g. a wallet just joined) is not missed.
  Future<void> syncShared() {
    if (_sharedSyncing != null) {
      _syncAgain = true;
      return _sharedSyncing!;
    }
    return _sharedSyncing = () async {
      do {
        _syncAgain = false;
        await _doSharedSync();
      } while (_syncAgain);
    }().whenComplete(() => _sharedSyncing = null);
  }

  Future<void> _joinedSharedWallet(CloudWalletRef ref) async {
    _joinedRefs[ref.zone] = ref;
    // iCloud may need a moment before the joined zone shows up in full.
    for (var i = 0; i < 5; i++) {
      await syncShared();
      final a = accountById('sw_${ref.zone}');
      if (a != null) {
        _joins.add(SharedJoin(name: a.name, accountId: a.id));
        return;
      }
      if (_sharedError != null && _sharedError != 'offline') break;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    _joinedRefs.remove(ref.zone);
    _joins.add(
      SharedJoin(
        error: _sharedError ?? 'cloud',
        detail: _zoneIssues[ref.zone] ?? _sharedErrorDetail,
      ),
    );
  }

  void _joinSharedWalletFailed(String code, String? detail) =>
      _joins.add(SharedJoin(error: code, detail: detail));

  Future<void> _doSharedSync() async {
    final cloud = _cloud;
    if (cloud == null) return;
    try {
      final me = await cloud.userId();
      _cloudChecked = true;
      _cloudUserId = me;
      if (me == null) {
        _sharedError = 'noAccount';
        notifyListeners();
        return;
      }
      if (_st['userId'] != me) await _saveSt({'userId': me});
      await _flushOutbox();
      final refs = await cloud.list();
      for (final j in List.of(_joinedRefs.values)) {
        if (refs.any((r) => r.zone == j.zone)) {
          _joinedRefs.remove(j.zone);
        } else {
          refs.add(j);
        }
      }
      final seen = <String>{};
      for (final ref in refs) {
        try {
          _zoneIssues.remove(ref.zone);
          await _apply(ref, await cloud.fetch(ref), me);
          seen.add('sw_${ref.zone}');
        } on CloudException catch (e) {
          if (!e.isGone) rethrow;
          _zoneIssues[ref.zone] = 'fetch ${ref.owner}: ${e.message}';
          _joinedRefs.remove(ref.zone);
        }
      }
      // Deleted by their creator, or we were removed.
      for (final a in List.of(accounts)) {
        if (a.isShared && !seen.contains(a.id)) {
          await _repo.deleteAccount(a.id);
          await _saveMeta(a.id, null);
        }
      }
      _sharedError = null;
      _sharedErrorDetail = null;
      _startSharedTimer();
    } on CloudException catch (e) {
      _cloudChecked = true;
      _sharedError = e.code;
      _sharedErrorDetail = e.message;
    }
    notifyListeners();
    // Member records added while applying.
    if (_outbox.isNotEmpty) unawaited(_flushOutbox());
  }

  Future<void> _apply(CloudWalletRef ref, CloudSnapshot snap, String me) async {
    final w = snap.wallet;
    if (w.isEmpty) {
      final mine = accountById('sw_${ref.zone}');
      if (ref.owner == Account.ownOwnerName && mine != null) {
        await _reupload(mine, me);
        return;
      }
      // Created a moment ago, not all there yet.
      _zoneIssues[ref.zone] =
          'no Wallet record (${snap.members.length} members, '
          '${snap.entries.length} entries)';
      return;
    }
    final id = 'sw_${ref.zone}';
    final old = accountById(id);
    final account = Account(
      id: id,
      name: (w['name'] as String?) ?? '',
      type: AccountType.other,
      colorValue: 0xFF111111,
      currency: (w['currency'] as String?) ?? old?.currency ?? 'EUR',
      initialMinor: _int(w['initialMinor']),
      includeInTotal: old?.includeInTotal ?? true,
      sortOrder: old?.sortOrder ?? _nextAccountOrder,
      sharedZone: ref.zone,
      sharedOwner: ref.owner,
    );
    final members = {
      for (final m in snap.members)
        if (m['id'] case final String uid) uid: (m['name'] as String?) ?? '?',
    };

    // Changes made here that iCloud does not have yet win.
    final pending = [
      for (final o in _outbox)
        if (o['zone'] == ref.zone) o,
    ];
    bool pendingFor(String type, String rid) =>
        pending.any((o) => o['type'] == type && o['id'] == rid);
    final txs = <String, MoneyTransaction>{};
    for (final e in snap.entries) {
      final t = _txFromEntry(e, account, members);
      if (t != null) txs[t.id] = t;
    }
    for (final o in pending.where((o) => o['type'] == 'Entry')) {
      final rid = o['id'] as String;
      txs.remove(rid);
      if (o['op'] == 'save') {
        for (final t in transactions) {
          if (t.id == rid) txs[rid] = t;
        }
      }
    }
    final settles = [
      for (final s in snap.settles)
        if (!pendingFor('Settle', s['id'] as String)) s,
      for (final s in (_meta(id)['settles'] as List? ?? const []))
        if (s is Map &&
            pending.any(
              (o) =>
                  o['type'] == 'Settle' &&
                  o['op'] == 'save' &&
                  o['id'] == s['id'],
            ))
          s,
    ];
    var name = account.name;
    if (pendingFor('Wallet', 'wallet')) name = old?.name ?? name;

    await _repo.replaceSharedWallet(
      account.copyWith(name: name),
      txs.values.toList(),
    );
    await _saveMeta(id, {
      'members': members,
      'settles': settles,
      'createdBy': w['createdBy'],
      'shareUrl': ?snap.shareUrl,
    });

    // Just joined: tell the others who we are.
    if (!members.containsKey(me) && mySharedName.isNotEmpty) {
      await _queue(account, 'save', 'Member', me, {
        'name': mySharedName,
        'joinedAt': DateTime.now().millisecondsSinceEpoch,
      });
      await _saveMeta(id, {
        ..._meta(id),
        'members': {...members, me: mySharedName},
      });
    }
  }

  /// Our own wallet whose records never reached iCloud (saved by an older
  /// version that did not notice failed saves): sends all of it again.
  Future<void> _reupload(Account a, String me) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _queue(a, 'save', 'Wallet', 'wallet', {
      'name': a.name,
      'currency': a.currency,
      'initialMinor': a.initialMinor,
      'createdBy': me,
      'createdAt': now,
    });
    await _queue(a, 'save', 'Member', me, {
      'id': me,
      'name': mySharedName,
      'joinedAt': now,
    });
    for (final t in transactions.where((t) => t.accountId == a.id)) {
      await _queue(a, 'save', 'Entry', t.id, _entryFields(t));
    }
    for (final s in (_meta(a.id)['settles'] as List? ?? const [])) {
      if (s is Map && s['id'] is String) {
        await _queue(
          a,
          'save',
          'Settle',
          s['id'] as String,
          {...s.cast<String, Object?>()}..remove('id'),
        );
      }
    }
  }

  /// While the app is open and there is a shared wallet, pull every 20 s.
  void _startSharedTimer() {
    if (_sharedTimer != null || !accounts.any((a) => a.isShared)) return;
    _sharedTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (accounts.any((a) => a.isShared)) {
        syncShared();
      } else {
        _stopSharedTimer();
      }
    });
  }

  void _stopSharedTimer() {
    _sharedTimer?.cancel();
    _sharedTimer = null;
  }
}

/// Outcome of opening an invitation link: the joined wallet, or an error
/// code (see CloudException).
class SharedJoin {
  const SharedJoin({this.name, this.accountId, this.error, this.detail});

  final String? name;
  final String? accountId;
  final String? error;

  /// iOS's own words about the error, shown so the cause can be found.
  final String? detail;
}
