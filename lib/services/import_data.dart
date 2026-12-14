import '../data/models/account.dart';
import '../data/models/app_category.dart';
import '../data/models/category_group.dart';
import '../data/models/money_transaction.dart';

/// What an imported file holds, already in this app's models.
class ImportData {
  const ImportData({
    required this.accounts,
    required this.categories,
    required this.transactions,
    required this.transferCount,
    this.mainCurrency,
    this.fromTable = false,
    this.singleAccountId,
    this.skippedTransfers = 0,
    this.groups = const [],
    this.cardRules = const {},
    this.merchantRules = const {},
  });

  /// Only in this app's own backups: category groups and the remembered
  /// card → account and shop → category rules.
  final List<CategoryGroup> groups;
  final Map<String, String> cardRules;
  final Map<String, String> merchantRules;

  /// Transfer rows of a table, left out: a table rarely says which account
  /// the money went to.
  final int skippedTransfers;

  final List<Account> accounts;
  final List<AppCategory> categories;

  /// Transfers come in as two transactions each (see
  /// [MoneyTransaction.transferId]).
  final List<MoneyTransaction> transactions;
  final int transferCount;

  /// The other app's default currency, if it says.
  final String? mainCurrency;

  /// Read from a table (CSV, Excel): accounts and categories are only
  /// names there, so they are matched to existing ones by name.
  final bool fromTable;

  /// The table has no account column: everything is in this one account,
  /// which the user may swap for an existing one.
  final String? singleAccountId;

  int get transactionCount => transactions.length - 2 * transferCount;

  DateTime? get firstDate => transactions.isEmpty
      ? null
      : transactions.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
  DateTime? get lastDate => transactions.isEmpty
      ? null
      : transactions.map((t) => t.date).reduce((a, b) => a.isAfter(b) ? a : b);

  /// Uses existing accounts and categories with the same names (case
  /// ignored) instead of creating new ones. [accountName] and
  /// [categoryName] give the names as the user sees them.
  ImportData reuseExisting({
    required List<Account> accounts,
    required List<AppCategory> categories,
    required String Function(Account) accountName,
    required String Function(AppCategory) categoryName,
  }) {
    String key(String s) => s.trim().toLowerCase();
    final accByName = {for (final a in accounts) key(accountName(a)): a};
    final catByName = {
      for (final c in categories) (c.kind, key(categoryName(c))): c,
    };
    final accMap = <String, Account>{};
    for (final a in this.accounts) {
      final hit = accByName[key(a.name)];
      // Amounts are not converted, so only an account in the same currency.
      if (hit != null && hit.currency == a.currency) accMap[a.id] = hit;
    }
    final catMap = <String, String>{};
    for (final c in this.categories) {
      final hit = catByName[(c.kind, key(c.name))];
      if (hit != null) catMap[c.id] = hit.id;
    }
    return ImportData(
      accounts: [
        for (final a in this.accounts)
          if (!accMap.containsKey(a.id)) a,
      ],
      categories: [
        for (final c in this.categories)
          if (!catMap.containsKey(c.id)) c,
      ],
      transactions: [
        for (final t in transactions)
          _move(
            t,
            accountId: accMap[t.accountId]?.id,
            currency: accMap[t.accountId]?.currency,
            categoryId: catMap[t.categoryId],
          ),
      ],
      transferCount: transferCount,
      mainCurrency: mainCurrency,
      fromTable: fromTable,
      skippedTransfers: skippedTransfers,
      singleAccountId: accMap.containsKey(singleAccountId)
          ? null
          : singleAccountId,
    );
  }

  /// Puts everything of [singleAccountId] into [account] instead.
  ImportData intoAccount(Account account) {
    final from = singleAccountId;
    if (from == null) return this;
    return ImportData(
      accounts: [
        for (final a in accounts)
          if (a.id != from) a,
      ],
      categories: categories,
      transactions: [
        for (final t in transactions)
          t.accountId == from
              ? _move(t, accountId: account.id, currency: account.currency)
              : t,
      ],
      transferCount: transferCount,
      mainCurrency: mainCurrency,
      fromTable: fromTable,
      skippedTransfers: skippedTransfers,
    );
  }

  static MoneyTransaction _move(
    MoneyTransaction t, {
    String? accountId,
    String? currency,
    String? categoryId,
  }) => t.copyWith(
    accountId: accountId,
    currency: currency,
    categoryId: categoryId,
  );
}

/// The file is not one we can read.
class ImportException implements Exception {
  const ImportException(this.message);
  final String message;
  @override
  String toString() => 'ImportException: $message';
}
