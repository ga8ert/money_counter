import 'package:flutter/material.dart';

enum AccountType { card, cash, investment, other }

extension AccountTypeX on AccountType {
  IconData get icon => switch (this) {
    AccountType.card => Icons.credit_card_rounded,
    AccountType.cash => Icons.payments_outlined,
    AccountType.investment => Icons.trending_up_rounded,
    AccountType.other => Icons.account_balance_wallet_outlined,
  };
}

class Account {
  final String id;

  /// Empty for built-in accounts: the UI shows a localized default name.
  final String name;
  final AccountType type;
  final int colorValue;

  /// Початковий залишок у мінорних одиницях (може бути від'ємним).
  final int initialMinor;

  /// ISO code the account is kept in. Its balance, starting balance and
  /// transactions are all in this currency.
  final String currency;

  /// Чи входить рахунок у загальний баланс.
  final bool includeInTotal;
  final int sortOrder;

  /// Shared wallets live in iCloud (CloudKit): the record zone that holds
  /// them and its owner (CKCurrentUserDefaultName when it is our own).
  /// Null for an ordinary account kept only on this phone.
  final String? sharedZone;
  final String? sharedOwner;

  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.colorValue,
    required this.currency,
    this.initialMinor = 0,
    this.includeInTotal = true,
    this.sortOrder = 0,
    this.sharedZone,
    this.sharedOwner,
  });

  Color get color => Color(colorValue);

  bool get isShared => sharedZone != null;

  /// This phone's user created the shared wallet (and may delete it).
  bool get isSharedOwner => isShared && sharedOwner == ownOwnerName;

  /// What CloudKit calls the current user as a zone owner.
  static const ownOwnerName = '__defaultOwner__';

  IconData get icon => isShared ? Icons.group_outlined : type.icon;

  Account copyWith({
    String? name,
    AccountType? type,
    int? colorValue,
    String? currency,
    int? initialMinor,
    bool? includeInTotal,
    int? sortOrder,
  }) => Account(
    id: id,
    name: name ?? this.name,
    type: type ?? this.type,
    colorValue: colorValue ?? this.colorValue,
    currency: currency ?? this.currency,
    initialMinor: initialMinor ?? this.initialMinor,
    includeInTotal: includeInTotal ?? this.includeInTotal,
    sortOrder: sortOrder ?? this.sortOrder,
    sharedZone: sharedZone,
    sharedOwner: sharedOwner,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'colorValue': colorValue,
    'currency': currency,
    'initialMinor': initialMinor,
    'includeInTotal': includeInTotal,
    'sortOrder': sortOrder,
    if (sharedZone != null) 'sharedZone': sharedZone,
    if (sharedOwner != null) 'sharedOwner': sharedOwner,
  };

  factory Account.fromJson(Map<String, dynamic> j) => Account(
    id: j['id'] as String,
    name: j['name'] as String,
    type: AccountType.values.byName(j['type'] as String),
    colorValue: j['colorValue'] as int,
    // Empty for accounts saved before per-account currencies; the repository
    // fills in the app currency on load.
    currency: (j['currency'] as String?) ?? '',
    initialMinor: (j['initialMinor'] as int?) ?? 0,
    includeInTotal: (j['includeInTotal'] as bool?) ?? true,
    sortOrder: (j['sortOrder'] as int?) ?? 0,
    sharedZone: j['sharedZone'] as String?,
    sharedOwner: j['sharedOwner'] as String?,
  );
}
