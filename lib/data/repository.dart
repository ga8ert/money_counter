import 'models/account.dart';
import 'models/app_category.dart';
import 'models/category_group.dart';
import 'models/money_transaction.dart';
import 'models/pending_import.dart';

abstract class Repository {
  Future<void> init();

  /// Main currency (ISO 4217): the total balance and month totals are shown
  /// in it, converted from each account's own currency.
  String get currency;
  Future<void> setCurrency(String code);

  /// App language code chosen in settings; null = follow the phone.
  String? get language;
  Future<void> setLanguage(String? code);

  /// App theme chosen in settings ('light', 'dark'); null = follow the phone.
  String? get theme;
  Future<void> setTheme(String? mode);

  /// Planned spending per month, in minor units of the main currency;
  /// null = no budget (the "safe to spend today" figure is hidden).
  int? get monthlyBudget;
  Future<void> setMonthlyBudget(int? minor);

  /// Cached exchange rates: hryvnias per one unit of each currency
  /// (UAH itself is 1). Empty until fetched once.
  Map<String, double> get uahRates;
  DateTime? get ratesUpdatedAt;
  Future<void> saveRates(Map<String, double> rates, DateTime at);

  List<MoneyTransaction> get transactions;
  List<AppCategory> get categories;
  List<CategoryGroup> get groups;
  List<Account> get accounts;

  Future<void> addTransaction(MoneyTransaction tx);
  Future<void> updateTransaction(MoneyTransaction tx);
  Future<void> deleteTransaction(String id);

  Future<void> upsertCategory(AppCategory c);
  Future<void> deleteCategory(String id);

  Future<void> upsertGroup(CategoryGroup g);
  Future<void> deleteGroup(String id);

  Future<void> upsertAccount(Account a);

  /// Видаляє рахунок разом з його транзакціями.
  Future<void> deleteAccount(String id);

  /// Stores a whole set brought in from a backup in one go. Items whose id
  /// is already stored are overwritten, so importing the same backup twice
  /// does not duplicate anything. With [replace], every account, category,
  /// group, transaction and card / shop rule kept so far is dropped first.
  Future<void> importData({
    required List<Account> accounts,
    required List<AppCategory> categories,
    required List<MoneyTransaction> transactions,
    List<CategoryGroup> groups = const [],
    Map<String, String> cardRules = const {},
    Map<String, String> merchantRules = const {},
    bool replace = false,
  });

  /// Wallet payments waiting to be turned into transactions.
  List<PendingImport> get pendingImports;

  /// Adds the ones whose id is not stored yet.
  Future<void> addPendingImports(List<PendingImport> items);
  Future<void> removePendingImport(String id);

  /// Remembered choices for Wallet import, keyed by ruleKey(name):
  /// card name -> account id, merchant name -> category id.
  Map<String, String> get cardRules;
  Map<String, String> get merchantRules;
  Future<void> setCardRule(String key, String accountId);
  Future<void> setMerchantRule(String key, String categoryId);
  Future<void> removeMerchantRule(String key);

  /// Shared wallets (iCloud): the sync bookkeeping kept between launches
  /// (our name, changes not uploaded yet, members and settle-ups), as JSON.
  Map<String, dynamic> get sharedState;
  Future<void> saveSharedState(Map<String, dynamic> state);

  /// Puts a shared wallet as iCloud has it: the account and exactly these
  /// transactions (any other transaction of that account is dropped).
  Future<void> replaceSharedWallet(Account account, List<MoneyTransaction> txs);
}
