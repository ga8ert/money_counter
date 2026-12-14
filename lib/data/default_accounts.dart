import 'models/account.dart';

// Names are empty on purpose: the UI shows them in the phone's language.
// Currency is empty here; the repository sets the app currency when seeding.

const defaultAccounts = <Account>[
  Account(
    id: 'a_card',
    name: '',
    currency: '',
    type: AccountType.card,
    colorValue: 0xFF64B5F6,
    sortOrder: 0,
  ),
  Account(
    id: 'a_cash',
    name: '',
    currency: '',
    type: AccountType.cash,
    colorValue: 0xFF81C784,
    sortOrder: 1,
  ),
  Account(
    id: 'a_invest',
    name: '',
    currency: '',
    type: AccountType.investment,
    colorValue: 0xFFBA68C8,
    includeInTotal: false,
    sortOrder: 2,
  ),
];
