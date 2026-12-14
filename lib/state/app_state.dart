import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' show Color, ThemeMode;
import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/widgets.dart';
import 'package:uuid/uuid.dart';

import '../services/app_icon.dart';
import '../core/import_rules.dart';
import '../data/models/account.dart';
import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import '../data/models/money_transaction.dart';
import '../data/models/pending_import.dart';
import '../data/repository.dart';
import '../core/currency.dart';
import '../services/exchange_rates.dart';
import '../services/azix_backup.dart';
import '../services/import_data.dart';
import '../services/shared_wallets.dart';
import '../services/wallet_inbox.dart';
import '../core/shared_balances.dart';

part 'app_state_shared.dart';

class AppState extends ChangeNotifier with _SharedWallets {
  AppState(
    this._repo, {
    WalletInbox? walletInbox,
    RatesFetcher? fetchRates,
    SharedWalletsApi? cloud,
  }) : _inbox = walletInbox,
       _fetchRates = fetchRates,
       _cloud = cloud;

  @override
  final Repository _repo;
  @override
  final SharedWalletsApi? _cloud;
  final WalletInbox? _inbox;
  final RatesFetcher? _fetchRates;
  final _uuid = const Uuid();
  AppLifecycleListener? _lifecycle;

  // ---------- Wallet import ----------

  List<PendingImport> get pendingImports => _repo.pendingImports;

  /// Background work: pulls Wallet payments and exchange rates now, again
  /// whenever the app comes back to the foreground, and Wallet payments as
  /// soon as iOS reports one while the app is open.
  void start() {
    if (_lifecycle != null) return;
    _inbox?.listen(syncWalletInbox);
    _cloud?.listen(
      syncShared,
      onJoined: _joinedSharedWallet,
      onJoinFailed: _joinSharedWalletFailed,
    );
    _lifecycle = AppLifecycleListener(
      onResume: () {
        syncWalletInbox();
        refreshRates();
        syncShared();
      },
      // No pulling from iCloud in the background.
      onHide: _stopSharedTimer,
    );
    syncWalletInbox();
    refreshRates();
    syncShared();
    // Tell the platform which icon to keep (Android applies it on leaving).
    AppIcon.apply(theme);
  }

  Future<void>? _syncing;

  Future<void> syncWalletInbox() {
    // One run at a time; a call during a run waits for it, then runs again.
    final running = _syncing;
    if (running != null) return running.then((_) => syncWalletInbox());
    return _syncing = _doSync().whenComplete(() => _syncing = null);
  }

  Future<void> _doSync() async {
    final inbox = _inbox;
    if (inbox == null) return;
    final items = await inbox.peek();
    if (items.isNotEmpty) {
      await _repo.addPendingImports(items);
      // Only now that they are stored here may iOS forget them.
      await inbox.ack(items.map((e) => e.id));
    }
    await autoResolveImports();
    notifyListeners();
  }

  /// Wallet sends purchases as positive amounts and refunds as negative.
  static TxType importType(PendingImport p) =>
      (p.amountMinor ?? 0) < 0 ? TxType.income : TxType.expense;

  /// Account remembered for this payment's card, if it still exists.
  String? accountForImport(PendingImport p) {
    final card = p.card;
    if (card == null) return null;
    return accountById(_repo.cardRules[ruleKey(card)])?.id;
  }

  /// Category remembered for this payment's merchant, if it still exists
  /// and fits the payment (expense category for a purchase, etc.).
  String? categoryForImport(PendingImport p, {TxType? type}) {
    final merchant = p.merchant;
    if (merchant == null) return null;
    final c = categoryById(_repo.merchantRules[ruleKey(merchant)]);
    final kind = (type ?? importType(p)) == TxType.income
        ? CategoryKind.income
        : CategoryKind.expense;
    return c?.kind == kind ? c!.id : null;
  }

  /// Turns every pending payment with a known amount, account and category
  /// into a transaction. Returns how many were recorded.
  Future<int> autoResolveImports() async {
    var done = 0;
    for (final p in List.of(_repo.pendingImports)) {
      final amount = p.amountMinor;
      final accountId = accountForImport(p);
      final categoryId = categoryForImport(p);
      if (amount == null || amount == 0) continue;
      if (accountId == null || categoryId == null) continue;
      await _recordImport(
        p,
        amountMinor: amount.abs(),
        type: importType(p),
        accountId: accountId,
        categoryId: categoryId,
      );
      done++;
    }
    if (done > 0) notifyListeners();
    return done;
  }

  /// Records a payment the way the user chose in the dialog, optionally
  /// remembering the card/merchant so the next ones go in by themselves.
  Future<void> resolveImport(
    PendingImport p, {
    required int amountMinor,
    required TxType type,
    required String accountId,
    required String categoryId,
    bool rememberCard = true,
    bool rememberMerchant = true,

    /// Currency the amount is in; defaults to what Wallet reported.
    String? currency,
  }) async {
    if (rememberCard && p.card != null) {
      await _repo.setCardRule(ruleKey(p.card!), accountId);
    }
    if (rememberMerchant && p.merchant != null) {
      await _repo.setMerchantRule(ruleKey(p.merchant!), categoryId);
    }
    await _recordImport(
      p,
      amountMinor: amountMinor,
      type: type,
      accountId: accountId,
      categoryId: categoryId,
      currency: currency,
    );
    // New rules may place other waiting payments from the same card/shop.
    await autoResolveImports();
    notifyListeners();
  }

  Future<void> discardImport(String id) async {
    await _repo.removePendingImport(id);
    notifyListeners();
  }

  Future<void> _recordImport(
    PendingImport p, {
    required int amountMinor,
    required TxType type,
    required String accountId,
    required String categoryId,
    String? currency,
  }) async {
    final alreadyRecorded = transactions.any((t) => t.id == p.id);
    final accountCur = accountCurrency(accountId);
    // Paid in another currency: book it in the account's currency.
    amountMinor = _intoAccount(amountMinor, currency ?? p.currency, accountId);
    if (!alreadyRecorded) {
      await _addTx(
        MoneyTransaction(
          // Same id as the payment: a payment can never be recorded twice.
          id: p.id,
          amountMinor: amountMinor,
          type: type,
          accountId: accountId,
          categoryId: categoryId,
          merchant: p.merchant,
          date: p.receivedAt,
          source: TxSource.shortcut,
          currency: accountCur,
        ),
      );
    }
    await _repo.removePendingImport(p.id);
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    _stopSharedTimer();
    _joins.close();
    super.dispose();
  }

  @override
  List<MoneyTransaction> get transactions => _repo.transactions;
  @override
  List<AppCategory> get categories => _repo.categories;
  List<CategoryGroup> get groups => _repo.groups;
  @override
  List<Account> get accounts => _repo.accounts;

  // ---------- Currency ----------

  String get currency => _repo.currency;

  /// The budget follows the main currency (converted at today's rate).
  Future<void> setCurrency(String code) async {
    if (code == currency) return;
    final budget = monthlyBudget;
    if (budget != null) {
      final converted = convert(budget, currency, code);
      await _repo.setMonthlyBudget(
        converted == null ? null : _round(converted),
      );
    }
    await _repo.setCurrency(code);
    notifyListeners();
  }

  // ---------- Budget: safe to spend today ----------

  /// Planned spending per month in the main currency (minor units).
  int? get monthlyBudget => _repo.monthlyBudget;

  Future<void> setMonthlyBudget(int? minor) async {
    await _repo.setMonthlyBudget(minor);
    notifyListeners();
  }

  /// Whole currency units, to hundreds above 1000 (a friendly figure).
  static int _round(int minor) {
    final units = minor / 100;
    final step = units >= 1000 ? 100 : 10;
    return ((units / step).round() * step * 100).toInt();
  }

  /// Average spending of the last three full months that had any, rounded;
  /// null when there is no history yet. Offered as a starting budget.
  int? get suggestedBudget {
    final now = DateTime.now();
    final months = <int>[];
    for (var i = 1; i <= 3; i++) {
      final from = DateTime(now.year, now.month - i);
      final spent = totalsBetween(from, DateTime(from.year, from.month + 1));
      if (spent.expense > 0) months.add(spent.expense);
    }
    if (months.isEmpty) return null;
    return _round(months.reduce((a, b) => a + b) ~/ months.length);
  }

  /// How much can still be spent today to stay within the monthly budget:
  /// what is left of the budget before today, spread evenly over the days
  /// left (today included), minus what was spent today. Spending is what
  /// the statistics count (included accounts, no transfers). Null without
  /// a budget.
  ({int today, int perDay, int monthLeft, int spentToday, int spentMonth})?
  safeToSpend({DateTime? now}) {
    final budget = monthlyBudget;
    if (budget == null) return null;
    final n = now ?? DateTime.now();
    final monthStart = DateTime(n.year, n.month);
    final todayStart = DateTime(n.year, n.month, n.day);
    final tomorrow = DateTime(n.year, n.month, n.day + 1);
    final before = totalsBetween(monthStart, todayStart).expense;
    final today = totalsBetween(todayStart, tomorrow).expense;
    final daysLeft = DateTime(n.year, n.month + 1, 0).day - n.day + 1;
    final perDay = ((budget - before) / daysLeft).floor();
    return (
      today: perDay - today,
      perDay: perDay,
      monthLeft: budget - before - today,
      spentToday: today,
      spentMonth: before + today,
    );
  }

  // ---------- Language ----------

  /// Language code chosen in settings; null = same as the phone.
  String? get language => _repo.language;

  /// Locale forced by the user, or null to resolve from the phone.
  Locale? get locale => language == null ? null : Locale(language!);

  Future<void> setLanguage(String? code) async {
    if (code == language) return;
    await _repo.setLanguage(code);
    notifyListeners();
  }

  // ---------- Theme ----------

  /// 'light' / 'dark' when chosen in settings; null = same as the phone.
  String? get theme => _repo.theme;

  ThemeMode get themeMode => switch (theme) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  /// Also switches the home-screen icon to match (see AppIcon).
  Future<void> setTheme(String? mode) async {
    if (mode == theme) return;
    await _repo.setTheme(mode);
    notifyListeners();
    await AppIcon.apply(mode);
  }

  // ---------- Exchange rates ----------

  DateTime? get ratesUpdatedAt => _repo.ratesUpdatedAt;

  /// Fetches today's rates unless the cached ones are fresh. Failures
  /// (no network etc.) are silent: the cached rates keep working.
  Future<void> refreshRates({bool force = false}) async {
    final fetch = _fetchRates;
    if (fetch == null) return;
    final last = _repo.ratesUpdatedAt;
    if (!force &&
        last != null &&
        DateTime.now().difference(last) < const Duration(hours: 12)) {
      return;
    }
    try {
      final rates = await fetch();
      if (rates.isEmpty) return;
      await _repo.saveRates(rates, DateTime.now());
      notifyListeners();
    } catch (_) {
      // Keep what we have.
    }
  }

  /// [minor] typed in [from] as the account's own currency. Without a rate
  /// the number is kept as is (better than losing the entry).
  int _intoAccount(int minor, String? from, String accountId) {
    final to = accountCurrency(accountId);
    if (from == null || from == to) return minor;
    return convertMinor(minor, from, to, _repo.uahRates) ?? minor;
  }

  /// [minor] of [from] in the main currency; null if no rate is known.
  int? toMain(int minor, String from) =>
      convertMinor(minor, from, currency, _repo.uahRates);

  String accountCurrency(String? accountId) =>
      accountById(accountId)?.currency ?? currency;

  // ---------- Баланси ----------

  /// Баланс одного рахунку у його власній валюті:
  /// початковий залишок + усі його транзакції.
  int balanceOf(String accountId) {
    final acc = accountById(accountId);
    var sum = acc?.initialMinor ?? 0;
    for (final t in transactions) {
      if (t.accountId == accountId) sum += t.signedMinor;
    }
    return sum;
  }

  /// Balance of an account in the main currency; null if no rate is known.
  int? balanceInMain(String accountId) =>
      toMain(balanceOf(accountId), accountCurrency(accountId));

  /// Загальний баланс у головній валюті: тільки рахунки з увімкненим
  /// includeInTotal; рахунки в інших валютах конвертуються за курсом.
  /// Рахунки, для валюти яких курсу ще немає, пропускаються
  /// (див. [currenciesMissingRate]).
  int get totalBalanceMinor => accounts
      .where((a) => a.includeInTotal)
      .fold(0, (sum, a) => sum + (balanceInMain(a.id) ?? 0));

  /// Currencies of counted accounts that could not be converted yet.
  Set<String> get currenciesMissingRate => {
    for (final a in accounts)
      if (a.includeInTotal && toMain(0, a.currency) == null) a.currency,
  };

  /// Надходження і витрати за поточний місяць у головній валюті
  /// (теж лише по врахованих рахунках).
  ({int income, int expense}) get monthTotals {
    final now = DateTime.now();
    return totalsBetween(
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1),
    );
  }

  // ---------- Statistics ----------
  // Everything below is in the main currency and counts only accounts that
  // are included in the total balance.

  /// Transactions of counted accounts with their amount in the main
  /// currency (null if there is no rate for the account's currency).
  Iterable<({MoneyTransaction tx, int? main})> get _counted sync* {
    final included = {
      for (final a in accounts)
        if (a.includeInTotal) a.id: a.currency,
    };
    for (final t in transactions) {
      // Money moved between own accounts is neither earned nor spent.
      if (t.isTransfer) continue;
      final cur = included[t.accountId];
      if (cur == null) continue;
      yield (tx: t, main: toMain(t.amountMinor, cur));
    }
  }

  /// Amount of one transaction in the main currency, or null without a rate.
  int? mainAmountOf(MoneyTransaction t) =>
      toMain(t.amountMinor, accountCurrency(t.accountId));

  /// Totals for [from] (inclusive) .. [to] (exclusive).
  ({int income, int expense}) totalsBetween(DateTime from, DateTime to) {
    var income = 0, expense = 0;
    for (final (:tx, :main) in _counted) {
      if (tx.date.isBefore(from) || !tx.date.isBefore(to)) continue;
      if (tx.type == TxType.income) {
        income += main ?? 0;
      } else {
        expense += main ?? 0;
      }
    }
    return (income: income, expense: expense);
  }

  /// Totals per day of a month: index 0 is the 1st.
  List<({int income, int expense})> dailyTotals(int year, int month) {
    final days = DateTime(year, month + 1, 0).day;
    final income = List.filled(days, 0), expense = List.filled(days, 0);
    for (final (:tx, :main) in _counted) {
      if (tx.date.year != year || tx.date.month != month) continue;
      final i = tx.date.day - 1;
      if (tx.type == TxType.income) {
        income[i] += main ?? 0;
      } else {
        expense[i] += main ?? 0;
      }
    }
    return [
      for (var i = 0; i < days; i++) (income: income[i], expense: expense[i]),
    ];
  }

  /// Totals per month of a year: index 0 is January.
  List<({int income, int expense})> monthlyTotals(int year) => [
    for (var m = 1; m <= 12; m++)
      totalsBetween(DateTime(year, m), DateTime(year, m + 1)),
  ];

  /// Expenses of a period per category id (null = uncategorized),
  /// largest first.
  List<({String? categoryId, int amount})> expensesByCategory(
    DateTime from,
    DateTime to,
  ) {
    final sums = <String?, int>{};
    for (final (:tx, :main) in _counted) {
      if (tx.type != TxType.expense) continue;
      if (tx.date.isBefore(from) || !tx.date.isBefore(to)) continue;
      final id = categoryById(tx.categoryId)?.id;
      sums[id] = (sums[id] ?? 0) + (main ?? 0);
    }
    return [
      for (final e in sums.entries)
        if (e.value > 0) (categoryId: e.key, amount: e.value),
    ]..sort((a, b) => b.amount.compareTo(a.amount));
  }

  /// Transactions of counted accounts on one calendar day, newest first.
  List<MoneyTransaction> transactionsOn(DateTime day) {
    final included = {
      for (final a in accounts)
        if (a.includeInTotal) a.id,
    };
    return [
      for (final t in transactions)
        if (!t.isTransfer &&
            included.contains(t.accountId) &&
            t.date.year == day.year &&
            t.date.month == day.month &&
            t.date.day == day.day)
          t,
    ];
  }

  /// The only colour in the UI: a category's own, or its group's colour
  /// when it belongs to a group (so a group reads as one colour).
  Color categoryColor(AppCategory c) {
    final groupId = c.groupId;
    if (groupId != null) {
      for (final g in groups) {
        if (g.id == groupId) return g.color;
      }
    }
    return c.color;
  }

  @override
  Account? accountById(String? id) {
    if (id == null) return null;
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  AppCategory? categoryById(String? id) {
    if (id == null) return null;
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Рахунок за замовчуванням: перша «Картка», інакше перший у списку.
  String get defaultAccountId {
    for (final a in accounts) {
      if (a.type == AccountType.card) return a.id;
    }
    return accounts.isEmpty ? '' : accounts.first.id;
  }

  // ---------- Shops (merchant → category rules) ----------

  /// Every remembered shop with its category, named the way it last
  /// appeared in a payment. Rules whose category is gone are left out.
  List<({String key, String name, AppCategory category})> get merchants {
    final names = <String, String>{};
    // Newest first, so the first spelling met is the latest one.
    for (final t in transactions) {
      final m = t.merchant;
      if (m != null) names.putIfAbsent(ruleKey(m), () => m.trim());
    }
    final list = [
      for (final MapEntry(:key, :value) in _repo.merchantRules.entries)
        if (categoryById(value) case final c?)
          (key: key, name: names[key] ?? key, category: c),
    ];
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return list;
  }

  /// Payments from this shop go to [categoryId] from now on.
  Future<void> setMerchantCategory(String key, String categoryId) async {
    await _repo.setMerchantRule(key, categoryId);
    notifyListeners();
  }

  /// The next payment from this shop will be asked about again.
  Future<void> forgetMerchant(String key) async {
    await _repo.removeMerchantRule(key);
    notifyListeners();
  }

  // ---------- Транзакції ----------

  Future<void> addManual({
    required int amountMinor,
    required TxType type,
    required String accountId,
    String? categoryId,
    String? note,
    DateTime? date,

    /// Currency the amount was typed in; converted into the account's.
    String? currency,
  }) async {
    final tx = MoneyTransaction(
      id: _uuid.v4(),
      amountMinor: _intoAccount(amountMinor, currency, accountId),
      type: type,
      accountId: accountId,
      categoryId: categoryId,
      note: note,
      date: date ?? DateTime.now(),
      source: TxSource.manual,
      currency: accountCurrency(accountId),
    );
    await _addTx(tx);
    notifyListeners();
  }

  /// Moves money between two own accounts: an expense on [fromId] and an
  /// income on [toId], linked by one transferId. [amountMinor] is typed in
  /// [currency] (default: the source account's). [receivedMinor] is what
  /// arrives, in the target account's currency; without it the amount is
  /// converted at the current rate. Returns false if that is impossible.
  Future<bool> addTransfer({
    required String fromId,
    required String toId,
    required int amountMinor,
    String? currency,
    int? receivedMinor,
    String? note,
    DateTime? date,
  }) async {
    if (fromId == toId) return false;
    final cur = currency ?? accountCurrency(fromId);
    final out = convert(amountMinor, cur, accountCurrency(fromId));
    final inn =
        receivedMinor ?? convert(amountMinor, cur, accountCurrency(toId));
    if (out == null || inn == null || out <= 0 || inn <= 0) return false;
    final id = _uuid.v4();
    final when = date ?? DateTime.now();
    await _addTx(
      MoneyTransaction(
        id: '${id}_out',
        amountMinor: out,
        type: TxType.expense,
        accountId: fromId,
        note: note,
        date: when,
        currency: accountCurrency(fromId),
        transferId: id,
      ),
    );
    await _addTx(
      MoneyTransaction(
        id: '${id}_in',
        amountMinor: inn,
        type: TxType.income,
        accountId: toId,
        note: note,
        date: when,
        currency: accountCurrency(toId),
        transferId: id,
      ),
    );
    notifyListeners();
    return true;
  }

  /// [minor] of [from] in [to] at the current rate; null without a rate.
  int? convert(int minor, String from, String to) =>
      from == to ? minor : convertMinor(minor, from, to, _repo.uahRates);

  Future<void> addFromShortcut({
    required int amountMinor,
    required TxType type,
    String? accountId,
    String? merchant,
    String? categoryId,
    DateTime? date,
  }) async {
    final account = accountId ?? defaultAccountId;
    final tx = MoneyTransaction(
      id: _uuid.v4(),
      amountMinor: amountMinor,
      type: type,
      accountId: account,
      categoryId: categoryId,
      merchant: merchant,
      date: date ?? DateTime.now(),
      source: TxSource.shortcut,
      currency: accountCurrency(account),
    );
    await _addTx(tx);
    notifyListeners();
  }

  /// Saves [tx]. Both halves of a transfer keep the same date and note.
  Future<void> updateTransaction(MoneyTransaction tx) async {
    await _updateTx(tx);
    if (tx.transferId != null) {
      for (final t in List.of(transactions)) {
        if (t.transferId != tx.transferId || t.id == tx.id) continue;
        await _updateTx(t.copyWith(date: tx.date).withNote(tx.note));
      }
    }
    notifyListeners();
  }

  /// Gives this one transaction another category. Shop rules stay as they
  /// are: those are changed in Settings → Shops.
  Future<void> setTransactionCategory(MoneyTransaction tx, String categoryId) =>
      updateTransaction(tx.copyWith(categoryId: categoryId));

  /// Moves [tx] to another account, converting the amount into that
  /// account's currency. False when there is no rate to convert with.
  Future<bool> moveTransaction(MoneyTransaction tx, String accountId) async {
    if (tx.isTransfer || accountById(accountId) == null) return false;
    final to = accountCurrency(accountId);
    final minor = convert(tx.amountMinor, tx.currency, to);
    if (minor == null) return false;
    await updateTransaction(
      tx.copyWith(accountId: accountId, amountMinor: minor, currency: to),
    );
    return true;
  }

  /// Deleting either half of a transfer deletes the whole transfer.
  Future<void> deleteTransaction(String id) async {
    String? transferId;
    for (final t in transactions) {
      if (t.id == id) transferId = t.transferId;
    }
    final ids = transferId == null
        ? [id]
        : [
            for (final t in transactions)
              if (t.transferId == transferId) t.id,
          ];
    for (final i in ids) {
      await _deleteTx(i);
    }
    notifyListeners();
  }

  /// The other account of a transfer, as seen from [tx]'s half.
  Account? transferCounterpart(MoneyTransaction tx) {
    final id = tx.transferId;
    if (id == null) return null;
    for (final t in transactions) {
      if (t.transferId == id && t.id != tx.id) return accountById(t.accountId);
    }
    return null;
  }

  // ---------- Export ----------

  /// Everything the app keeps, as this app's backup file.
  /// Shared wallets are left out: they are kept in iCloud.
  Uint8List exportBackup() => writeAzixBackup(
    currency: currency,
    accounts: [
      for (final a in accounts)
        if (!a.isShared) a,
    ],
    categories: categories,
    groups: groups,
    transactions: [
      for (final t in transactions)
        if (accountById(t.accountId)?.isShared != true) t,
    ],
    cardRules: _repo.cardRules,
    merchantRules: _repo.merchantRules,
  );

  // ---------- Import from a backup ----------

  /// Brings in accounts, categories and history from another app's backup.
  /// With [replace], everything kept so far is dropped and the main currency
  /// becomes the backup's; otherwise the backup is added to what is here.
  Future<void> importBackup(ImportData data, {required bool replace}) async {
    var accounts = data.accounts, categories = data.categories;
    var groups = data.groups;
    if (!replace) {
      // New items go after what is already here, in the file's order;
      // items already here (same id) keep their place.
      final haveAcc = {for (final a in this.accounts) a.id};
      final haveCat = {for (final c in this.categories) c.id};
      final haveGroup = {for (final g in this.groups) g.id};
      final a0 =
          this.accounts.fold(-1, (m, a) => a.sortOrder > m ? a.sortOrder : m) +
          1;
      final c0 = nextCategoryOrder, g0 = nextGroupOrder;
      accounts = [
        for (final a in accounts)
          haveAcc.contains(a.id) ? a : a.copyWith(sortOrder: a0 + a.sortOrder),
      ];
      categories = [
        for (final c in categories)
          haveCat.contains(c.id) ? c : c.copyWith(sortOrder: c0 + c.sortOrder),
      ];
      groups = [
        for (final g in groups)
          haveGroup.contains(g.id)
              ? g
              : g.copyWith(sortOrder: g0 + g.sortOrder),
      ];
    }
    await _repo.importData(
      accounts: accounts,
      categories: categories,
      transactions: data.transactions,
      groups: groups,
      cardRules: data.cardRules,
      merchantRules: data.merchantRules,
      replace: replace,
    );
    final main = data.mainCurrency;
    if (replace && main != null && supportedCurrencies.contains(main)) {
      await _repo.setCurrency(main);
    }
    notifyListeners();
    // Accounts in new currencies need rates for the totals.
    await refreshRates(force: true);
  }

  // ---------- Рахунки ----------

  Future<void> saveAccount(Account a) async {
    await _repo.upsertAccount(a);
    notifyListeners();
  }

  Future<void> setIncludeInTotal(String id, bool value) async {
    final a = accountById(id);
    if (a == null) return;
    await _repo.upsertAccount(a.copyWith(includeInTotal: value));
    notifyListeners();
  }

  /// Останній рахунок видалити не можна. Повертає false, якщо не вдалось.
  /// A shared wallet is left (or deleted for everyone by its creator).
  Future<bool> deleteAccount(String id) async {
    if (accountById(id)?.isShared == true) {
      return await leaveSharedWallet(id) == null;
    }
    if (accounts.length <= 1) return false;
    await _repo.deleteAccount(id);
    notifyListeners();
    return true;
  }

  // ---------- Категорії та групи ----------

  CategoryGroup? groupById(String? id) {
    if (id == null) return null;
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  List<CategoryGroup> get sortedGroups =>
      List.of(groups)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  /// Categories of one kind in display order.
  List<AppCategory> categoriesOf(CategoryKind kind) =>
      categories.where((c) => c.kind == kind).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  int get nextCategoryOrder =>
      categories.fold(-1, (m, c) => c.sortOrder > m ? c.sortOrder : m) + 1;

  int get nextGroupOrder =>
      groups.fold(-1, (m, g) => g.sortOrder > m ? g.sortOrder : m) + 1;

  /// Colours already in use, for picking a fresh one for something new.
  Iterable<int> get usedColors => [
    ...categories.where((c) => c.groupId == null).map((c) => c.colorValue),
    ...groups.map((g) => g.colorValue),
  ];

  Future<void> saveCategory(AppCategory c) async {
    await _repo.upsertCategory(c);
    notifyListeners();
  }

  Future<void> deleteCategory(String id) async {
    await _repo.deleteCategory(id);
    notifyListeners();
  }

  Future<void> saveGroup(CategoryGroup g) async {
    await _repo.upsertGroup(g);
    notifyListeners();
  }

  Future<void> deleteGroup(String id) async {
    await _repo.deleteGroup(id);
    notifyListeners();
  }

  @override
  String newId() => _uuid.v4();
}
