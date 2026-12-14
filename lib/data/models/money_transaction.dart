enum TxType { income, expense }

/// imported: brought in from another app's backup.
enum TxSource { manual, shortcut, imported }

class MoneyTransaction {
  final String id;

  /// Сума в мінорних одиницях (копійки/центи), завжди додатна.
  final int amountMinor;
  final TxType type;
  final String accountId;
  final String? categoryId;
  final String? merchant;
  final String? note;
  final DateTime date;
  final TxSource source;
  final String currency;

  /// Set on both halves of a transfer between accounts (the money leaving
  /// one account is an expense, arriving at the other an income). Transfers
  /// move balances but are not counted as income or spending.
  final String? transferId;

  /// Who added it, in a shared wallet: iCloud user id and the name they
  /// go by there. Null for ordinary accounts.
  final String? authorId;
  final String? authorName;

  const MoneyTransaction({
    required this.id,
    required this.amountMinor,
    required this.type,
    required this.accountId,
    required this.date,
    this.categoryId,
    this.merchant,
    this.note,
    this.source = TxSource.manual,
    this.currency = 'UAH',
    this.transferId,
    this.authorId,
    this.authorName,
  });

  bool get isTransfer => transferId != null;

  /// Зі знаком: витрати від'ємні, надходження додатні.
  int get signedMinor => type == TxType.income ? amountMinor : -amountMinor;

  MoneyTransaction copyWith({
    int? amountMinor,
    TxType? type,
    String? accountId,
    String? categoryId,
    String? merchant,
    String? note,
    DateTime? date,
    String? currency,
  }) => MoneyTransaction(
    id: id,
    amountMinor: amountMinor ?? this.amountMinor,
    type: type ?? this.type,
    accountId: accountId ?? this.accountId,
    categoryId: categoryId ?? this.categoryId,
    merchant: merchant ?? this.merchant,
    note: note ?? this.note,
    date: date ?? this.date,
    source: source,
    currency: currency ?? this.currency,
    transferId: transferId,
    authorId: authorId,
    authorName: authorName,
  );

  /// Same transaction marked as added by [id] / [name] (shared wallets).
  MoneyTransaction withAuthor(String? id, String? name) => MoneyTransaction(
    id: this.id,
    amountMinor: amountMinor,
    type: type,
    accountId: accountId,
    categoryId: categoryId,
    merchant: merchant,
    note: note,
    date: date,
    source: source,
    currency: currency,
    transferId: transferId,
    authorId: id,
    authorName: name,
  );

  /// Same transaction with another note; null or blank clears it.
  MoneyTransaction withNote(String? note) {
    final n = note?.trim();
    return MoneyTransaction(
      id: id,
      amountMinor: amountMinor,
      type: type,
      accountId: accountId,
      categoryId: categoryId,
      merchant: merchant,
      note: n == null || n.isEmpty ? null : n,
      date: date,
      source: source,
      currency: currency,
      transferId: transferId,
      authorId: authorId,
      authorName: authorName,
    );
  }

  /// Окремо, бо copyWith не вміє виставляти null.
  MoneyTransaction withoutCategory() => MoneyTransaction(
    id: id,
    amountMinor: amountMinor,
    type: type,
    accountId: accountId,
    categoryId: null,
    merchant: merchant,
    note: note,
    date: date,
    source: source,
    currency: currency,
    transferId: transferId,
    authorId: authorId,
    authorName: authorName,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMinor': amountMinor,
    'type': type.name,
    'accountId': accountId,
    'categoryId': categoryId,
    'merchant': merchant,
    'note': note,
    'date': date.toIso8601String(),
    'source': source.name,
    'currency': currency,
    if (transferId != null) 'transferId': transferId,
    if (authorId != null) 'authorId': authorId,
    if (authorName != null) 'authorName': authorName,
  };

  factory MoneyTransaction.fromJson(Map<String, dynamic> j) => MoneyTransaction(
    id: j['id'] as String,
    amountMinor: j['amountMinor'] as int,
    type: TxType.values.byName(j['type'] as String),
    // Старі записи без рахунку потрапляють на «Картку».
    accountId: (j['accountId'] as String?) ?? 'a_card',
    categoryId: j['categoryId'] as String?,
    merchant: j['merchant'] as String?,
    note: j['note'] as String?,
    date: DateTime.parse(j['date'] as String),
    source: TxSource.values.byName(j['source'] as String),
    currency: (j['currency'] as String?) ?? 'UAH',
    transferId: j['transferId'] as String?,
    authorId: j['authorId'] as String?,
    authorName: j['authorName'] as String?,
  );
}
