import 'dart:convert';
import 'dart:ui';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/currency.dart';
import 'default_accounts.dart';
import 'default_categories.dart';
import 'models/account.dart';
import 'models/app_category.dart';
import 'models/category_group.dart';
import 'models/money_transaction.dart';
import 'models/pending_import.dart';
import 'repository.dart';

class LocalRepository implements Repository {
  LocalRepository({required this.deviceLocale});

  /// Used only to pick the currency on a fresh install.
  final Locale deviceLocale;

  static const _kTx = 'transactions_v1';
  static const _kCats = 'categories_v1';
  static const _kGroups = 'groups_v1';
  static const _kAccounts = 'accounts_v1';
  static const _kCurrency = 'currency_v1';
  static const _kPending = 'pending_imports_v1';

  final List<PendingImport> _pending = [];

  @override
  List<PendingImport> get pendingImports => List.unmodifiable(_pending);

  @override
  Future<void> addPendingImports(List<PendingImport> items) async {
    final known = _pending.map((e) => e.id).toSet();
    final fresh = items.where((e) => known.add(e.id)).toList();
    if (fresh.isEmpty) return;
    _pending
      ..addAll(fresh)
      ..sort((a, b) => a.receivedAt.compareTo(b.receivedAt));
    await _savePending();
  }

  @override
  Future<void> removePendingImport(String id) async {
    _pending.removeWhere((e) => e.id == id);
    await _savePending();
  }

  static const _kLanguage = 'language_v1';

  @override
  String? get language => _prefs.getString(_kLanguage);

  @override
  Future<void> setLanguage(String? code) async {
    if (code == null) {
      await _prefs.remove(_kLanguage);
    } else {
      await _prefs.setString(_kLanguage, code);
    }
  }

  static const _kTheme = 'theme_v1';

  @override
  String? get theme => _prefs.getString(_kTheme);

  @override
  Future<void> setTheme(String? mode) async {
    if (mode == null) {
      await _prefs.remove(_kTheme);
    } else {
      await _prefs.setString(_kTheme, mode);
    }
  }

  static const _kBudget = 'monthly_budget_v1';

  @override
  int? get monthlyBudget => _prefs.getInt(_kBudget);

  @override
  Future<void> setMonthlyBudget(int? minor) async {
    if (minor == null || minor <= 0) {
      await _prefs.remove(_kBudget);
    } else {
      await _prefs.setInt(_kBudget, minor);
    }
  }

  static const _kRates = 'fx_rates_v1';

  Map<String, double> _rates = const {};
  DateTime? _ratesUpdatedAt;

  @override
  Map<String, double> get uahRates => _rates;
  @override
  DateTime? get ratesUpdatedAt => _ratesUpdatedAt;

  @override
  Future<void> saveRates(Map<String, double> rates, DateTime at) async {
    _rates = Map.unmodifiable(rates);
    _ratesUpdatedAt = at;
    await _prefs.setString(
      _kRates,
      jsonEncode({'rates': rates, 'updatedAt': at.toIso8601String()}),
    );
  }

  static const _kCardRules = 'card_rules_v1';
  static const _kMerchantRules = 'merchant_rules_v1';

  final Map<String, String> _cardRules = {};
  final Map<String, String> _merchantRules = {};

  @override
  Map<String, String> get cardRules => Map.unmodifiable(_cardRules);
  @override
  Map<String, String> get merchantRules => Map.unmodifiable(_merchantRules);

  @override
  Future<void> setCardRule(String key, String accountId) async {
    _cardRules[key] = accountId;
    await _prefs.setString(_kCardRules, jsonEncode(_cardRules));
  }

  @override
  Future<void> setMerchantRule(String key, String categoryId) async {
    _merchantRules[key] = categoryId;
    await _prefs.setString(_kMerchantRules, jsonEncode(_merchantRules));
  }

  @override
  Future<void> removeMerchantRule(String key) async {
    _merchantRules.remove(key);
    await _prefs.setString(_kMerchantRules, jsonEncode(_merchantRules));
  }

  Map<String, String> _readMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map).cast<String, String>();
    } catch (_) {
      return {};
    }
  }

  Future<void> _savePending() => _prefs.setString(
    _kPending,
    jsonEncode(_pending.map((e) => e.toJson()).toList()),
  );

  late SharedPreferences _prefs;
  late String _currency;

  @override
  String get currency => _currency;

  @override
  Future<void> setCurrency(String code) async {
    _currency = code;
    await _prefs.setString(_kCurrency, code);
  }

  final List<MoneyTransaction> _tx = [];
  final List<AppCategory> _cats = [];
  final List<CategoryGroup> _groups = [];
  final List<Account> _accounts = [];

  @override
  List<MoneyTransaction> get transactions => List.unmodifiable(_tx);
  @override
  List<AppCategory> get categories => List.unmodifiable(_cats);
  @override
  List<CategoryGroup> get groups => List.unmodifiable(_groups);
  @override
  List<Account> get accounts => List.unmodifiable(_accounts);

  @override
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    // Builds before currency selection stored no currency and meant UAH.
    final isLegacyInstall = _prefs.containsKey(_kAccounts);

    _tx
      ..clear()
      ..addAll(_readList(_kTx, MoneyTransaction.fromJson));
    _cats
      ..clear()
      ..addAll(_readList(_kCats, AppCategory.fromJson));
    _groups
      ..clear()
      ..addAll(_readList(_kGroups, CategoryGroup.fromJson));
    _accounts
      ..clear()
      ..addAll(_readList(_kAccounts, Account.fromJson));
    _pending
      ..clear()
      ..addAll(_readList(_kPending, PendingImport.fromJson));
    _cardRules
      ..clear()
      ..addAll(_readMap(_kCardRules));
    _merchantRules
      ..clear()
      ..addAll(_readMap(_kMerchantRules));
    try {
      final raw = _prefs.getString(_kShared);
      _shared = raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      _shared = {};
    }

    if (_cats.isEmpty && _groups.isEmpty) {
      _cats.addAll(defaultCategories);
      _groups.addAll(defaultGroups);
      await _saveCats();
      await _saveGroups();
    }

    final storedCurrency = _prefs.getString(_kCurrency);
    if (storedCurrency != null) {
      _currency = storedCurrency;
    } else {
      await setCurrency(
        isLegacyInstall ? 'UAH' : defaultCurrencyFor(deviceLocale),
      );
    }

    if (_accounts.isEmpty) {
      _accounts.addAll(defaultAccounts);
    }
    // New accounts, and ones saved before accounts had their own currency,
    // are kept in the app currency.
    if (_accounts.any((a) => a.currency.isEmpty)) {
      for (var i = 0; i < _accounts.length; i++) {
        if (_accounts[i].currency.isEmpty) {
          _accounts[i] = _accounts[i].copyWith(currency: _currency);
        }
      }
      await _saveAccounts();
    }

    await _migrateLegacyDefaultNames();

    final fx = _prefs.getString(_kRates);
    if (fx != null) {
      try {
        final j = jsonDecode(fx) as Map<String, dynamic>;
        _rates = (j['rates'] as Map).map(
          (k, v) => MapEntry(k as String, (v as num).toDouble()),
        );
        _ratesUpdatedAt = DateTime.parse(j['updatedAt'] as String);
      } catch (_) {
        // Corrupt cache: rates will be fetched again.
      }
    }

    _tx.sort((a, b) => b.date.compareTo(a.date));
    _accounts.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
  }

  /// Built-in items saved by older builds carry hard-coded Ukrainian names.
  /// Clear the ones the user never renamed so they follow the UI language.
  Future<void> _migrateLegacyDefaultNames() async {
    bool isLegacy(String id, String name) =>
        name.isNotEmpty && legacyDefaultNames[id] == name;

    var cats = false, groups = false, accounts = false;
    for (var i = 0; i < _cats.length; i++) {
      if (isLegacy(_cats[i].id, _cats[i].name)) {
        _cats[i] = _cats[i].copyWith(name: '');
        cats = true;
      }
    }
    for (var i = 0; i < _groups.length; i++) {
      if (isLegacy(_groups[i].id, _groups[i].name)) {
        _groups[i] = _groups[i].copyWith(name: '');
        groups = true;
      }
    }
    for (var i = 0; i < _accounts.length; i++) {
      if (isLegacy(_accounts[i].id, _accounts[i].name)) {
        _accounts[i] = _accounts[i].copyWith(name: '');
        accounts = true;
      }
    }
    if (cats) await _saveCats();
    if (groups) await _saveGroups();
    if (accounts) await _saveAccounts();
  }

  List<T> _readList<T>(String key, T Function(Map<String, dynamic>) from) {
    final raw = _prefs.getString(key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list.map((e) => from(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveTx() =>
      _prefs.setString(_kTx, jsonEncode(_tx.map((e) => e.toJson()).toList()));
  Future<void> _saveCats() => _prefs.setString(
    _kCats,
    jsonEncode(_cats.map((e) => e.toJson()).toList()),
  );
  Future<void> _saveGroups() => _prefs.setString(
    _kGroups,
    jsonEncode(_groups.map((e) => e.toJson()).toList()),
  );
  Future<void> _saveAccounts() => _prefs.setString(
    _kAccounts,
    jsonEncode(_accounts.map((e) => e.toJson()).toList()),
  );

  // ---------- Транзакції ----------

  @override
  Future<void> addTransaction(MoneyTransaction tx) async {
    _tx.add(tx);
    _tx.sort((a, b) => b.date.compareTo(a.date));
    await _saveTx();
  }

  @override
  Future<void> updateTransaction(MoneyTransaction tx) async {
    final i = _tx.indexWhere((e) => e.id == tx.id);
    if (i == -1) return;
    _tx[i] = tx;
    _tx.sort((a, b) => b.date.compareTo(a.date));
    await _saveTx();
  }

  @override
  Future<void> deleteTransaction(String id) async {
    _tx.removeWhere((e) => e.id == id);
    await _saveTx();
  }

  // ---------- Категорії ----------

  @override
  Future<void> upsertCategory(AppCategory c) async {
    final i = _cats.indexWhere((e) => e.id == c.id);
    if (i == -1) {
      _cats.add(c);
    } else {
      _cats[i] = c;
    }
    await _saveCats();
  }

  @override
  Future<void> deleteCategory(String id) async {
    _cats.removeWhere((e) => e.id == id);
    for (var i = 0; i < _tx.length; i++) {
      if (_tx[i].categoryId == id) {
        _tx[i] = _tx[i].withoutCategory();
      }
    }
    await _saveCats();
    await _saveTx();
  }

  // ---------- Групи ----------

  @override
  Future<void> upsertGroup(CategoryGroup g) async {
    final i = _groups.indexWhere((e) => e.id == g.id);
    if (i == -1) {
      _groups.add(g);
    } else {
      _groups[i] = g;
    }
    await _saveGroups();
  }

  @override
  Future<void> deleteGroup(String id) async {
    _groups.removeWhere((e) => e.id == id);
    for (var i = 0; i < _cats.length; i++) {
      if (_cats[i].groupId == id) {
        _cats[i] = _cats[i].copyWith(groupId: null);
      }
    }
    await _saveGroups();
    await _saveCats();
  }

  // ---------- Рахунки ----------

  @override
  Future<void> upsertAccount(Account a) async {
    final i = _accounts.indexWhere((e) => e.id == a.id);
    if (i == -1) {
      _accounts.add(a);
    } else {
      _accounts[i] = a;
    }
    _accounts.sort((x, y) => x.sortOrder.compareTo(y.sortOrder));
    await _saveAccounts();
  }

  @override
  Future<void> deleteAccount(String id) async {
    _accounts.removeWhere((e) => e.id == id);
    _tx.removeWhere((e) => e.accountId == id);
    await _saveAccounts();
    await _saveTx();
  }

  // ---------- Імпорт ----------

  @override
  Future<void> importData({
    required List<Account> accounts,
    required List<AppCategory> categories,
    required List<MoneyTransaction> transactions,
    List<CategoryGroup> groups = const [],
    Map<String, String> cardRules = const {},
    Map<String, String> merchantRules = const {},
    bool replace = false,
  }) async {
    if (replace) {
      _accounts.clear();
      _cats.clear();
      _groups.clear();
      _tx.clear();
      _cardRules.clear();
      _merchantRules.clear();
    }
    void upsert<T>(List<T> into, List<T> items, String Function(T) id) {
      final at = {for (var i = 0; i < into.length; i++) id(into[i]): i};
      for (final item in items) {
        final i = at[id(item)];
        if (i == null) {
          at[id(item)] = into.length;
          into.add(item);
        } else {
          into[i] = item;
        }
      }
    }

    upsert(_accounts, accounts, (a) => a.id);
    upsert(_cats, categories, (c) => c.id);
    upsert(_tx, transactions, (t) => t.id);
    upsert(_groups, groups, (g) => g.id);
    _cardRules.addAll(cardRules);
    _merchantRules.addAll(merchantRules);
    _accounts.sort((x, y) => x.sortOrder.compareTo(y.sortOrder));
    _tx.sort((a, b) => b.date.compareTo(a.date));
    await _saveAccounts();
    await _saveCats();
    await _saveGroups();
    await _saveTx();
    await _prefs.setString(_kCardRules, jsonEncode(_cardRules));
    await _prefs.setString(_kMerchantRules, jsonEncode(_merchantRules));
  }

  // ---------- Shared wallets ----------

  static const _kShared = 'shared_wallets_v1';

  Map<String, dynamic> _shared = {};

  @override
  Map<String, dynamic> get sharedState => _shared;

  @override
  Future<void> saveSharedState(Map<String, dynamic> state) async {
    _shared = state;
    await _prefs.setString(_kShared, jsonEncode(state));
  }

  @override
  Future<void> replaceSharedWallet(
    Account account,
    List<MoneyTransaction> txs,
  ) async {
    final i = _accounts.indexWhere((e) => e.id == account.id);
    if (i == -1) {
      _accounts.add(account);
    } else {
      _accounts[i] = account;
    }
    _accounts.sort((x, y) => x.sortOrder.compareTo(y.sortOrder));
    _tx
      ..removeWhere((t) => t.accountId == account.id)
      ..addAll(txs)
      ..sort((a, b) => b.date.compareTo(a.date));
    await _saveAccounts();
    await _saveTx();
  }
}
