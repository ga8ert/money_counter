/// A Wallet payment received from Shortcuts that is not a transaction yet:
/// it still needs an account and a category.
class PendingImport {
  final String id;

  /// Text exactly as Shortcuts sent it, kept for display and re-parsing.
  final String rawAmount;

  /// Minor units as Wallet reports them: positive = purchase (expense),
  /// negative = refund (income). Null if the amount could not be read.
  final int? amountMinor;

  /// ISO code if the amount text showed one.
  final String? currency;
  final String? merchant;

  /// Card name as Wallet reports it; used to find the account.
  final String? card;
  final DateTime receivedAt;

  const PendingImport({
    required this.id,
    required this.rawAmount,
    required this.receivedAt,
    this.amountMinor,
    this.currency,
    this.merchant,
    this.card,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'rawAmount': rawAmount,
    'amountMinor': amountMinor,
    'currency': currency,
    'merchant': merchant,
    'card': card,
    'receivedAt': receivedAt.toIso8601String(),
  };

  factory PendingImport.fromJson(Map<String, dynamic> j) => PendingImport(
    id: j['id'] as String,
    rawAmount: j['rawAmount'] as String,
    amountMinor: j['amountMinor'] as int?,
    currency: j['currency'] as String?,
    merchant: j['merchant'] as String?,
    card: j['card'] as String?,
    receivedAt: DateTime.parse(j['receivedAt'] as String),
  );
}
