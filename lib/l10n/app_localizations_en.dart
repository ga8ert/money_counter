// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Total balance';

  @override
  String monthSummary(String income, String expense) {
    return 'This month: $income  ·  $expense';
  }

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get history => 'History';

  @override
  String get noTransactions => 'No transactions yet';

  @override
  String get noCategory => 'Uncategorized';

  @override
  String get category => 'Category';

  @override
  String get choose => 'Choose';

  @override
  String get account => 'Account';

  @override
  String get accounts => 'Accounts';

  @override
  String get noteHint => 'Note (optional)';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get newAccount => 'New account';

  @override
  String get accountNameHint => 'Name';

  @override
  String get initialBalanceHint => 'Starting balance (0)';

  @override
  String get includeInTotal => 'Include in total balance';

  @override
  String get excludedFromTotal => 'Not included in total';

  @override
  String get addAccount => 'Account';

  @override
  String get deleteAccountTitle => 'Delete account?';

  @override
  String get deleteAccountBody =>
      'All transactions of this account will be deleted too.';

  @override
  String get accountTypeCard => 'Card';

  @override
  String get accountTypeCash => 'Cash';

  @override
  String get accountTypeInvestment => 'Investments';

  @override
  String get accountTypeOther => 'Other';

  @override
  String get settings => 'Settings';

  @override
  String get currency => 'Currency';

  @override
  String get currencyNote =>
      'The total balance and monthly totals are shown in this currency. Accounts in other currencies are converted at the National Bank of Ukraine rate.';

  @override
  String get mainCurrency => 'Main currency';

  @override
  String ratesUpdated(String date) {
    return 'Rates as of $date';
  }

  @override
  String get ratesNotLoaded =>
      'Exchange rates not loaded yet – they need an internet connection.';

  @override
  String missingRate(String currencies) {
    return 'Not counted, no exchange rate yet: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wallet payments to sort',
      one: '1 Wallet payment to sort',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'New from Wallet';

  @override
  String get unknownMerchant => 'Payment';

  @override
  String importAmountUnreadable(String raw) {
    return 'Couldn\'t read the amount \"$raw\" – please enter it.';
  }

  @override
  String get rememberChoice => 'Sort automatically next time';

  @override
  String get discard => 'Discard';

  @override
  String get categories => 'Categories';

  @override
  String get newCategory => 'New category';

  @override
  String get group => 'Group';

  @override
  String get noGroup => 'No group';

  @override
  String get newGroup => 'New group';

  @override
  String get color => 'Colour';

  @override
  String colorFromGroup(String group) {
    return 'Colour comes from the group $group';
  }

  @override
  String get deleteCategoryTitle => 'Delete category?';

  @override
  String get deleteCategoryBody =>
      'Its transactions stay, but without a category.';

  @override
  String get deleteGroupTitle => 'Delete group?';

  @override
  String get deleteGroupBody =>
      'Its categories stay and get their own colours back.';

  @override
  String get emptyGroup => 'No categories yet';

  @override
  String get addCategory => 'Category';

  @override
  String get addGroup => 'Group';

  @override
  String get groupLiving => 'Household';

  @override
  String get groupLife => 'Lifestyle';

  @override
  String get catFood => 'Food';

  @override
  String get catHome => 'Home';

  @override
  String get catTransport => 'Transport';

  @override
  String get catFun => 'Entertainment';

  @override
  String get catHealth => 'Health';

  @override
  String get catOther => 'Other';

  @override
  String get catSalary => 'Salary';

  @override
  String get catOtherIncome => 'Other';

  @override
  String get statistics => 'Statistics';

  @override
  String get month => 'Month';

  @override
  String get year => 'Year';

  @override
  String get net => 'Net';

  @override
  String get expensesByCategory => 'Expenses by category';

  @override
  String get noTransactionsDay => 'No transactions this day';

  @override
  String get noTransactionsPeriod => 'No transactions in this period';

  @override
  String get statsCountedNote =>
      'Only accounts included in the total balance are counted.';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'As on the phone';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'As on the phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle => 'Add card payments automatically';

  @override
  String get walletIntro =>
      'Your iPhone can send every Apple Pay payment to the app. Set it up once in the Shortcuts app – it takes about a minute.';

  @override
  String get walletAddShortcut => 'Add the shortcut';

  @override
  String get walletOpenShortcuts => 'Open Shortcuts';

  @override
  String get walletStep1 => 'Open Shortcuts → the Automation tab → tap +.';

  @override
  String get walletStep2 => 'Choose Transaction (Wallet).';

  @override
  String get walletStep3 =>
      'Select your cards, leave all categories on, choose Run Immediately, then Next.';

  @override
  String get walletStep4Action =>
      'Tap New Blank Automation → Add Action, search for “Azix” and pick “Add Wallet payment”.';

  @override
  String get walletStep5Action =>
      'Fill each field without typing: tap the field → Select Variable → tap “Receive transaction as input” at the top. Then tap the blue “Shortcut Input” that appeared in the field and choose: Amount → Amount, Merchant → Merchant, Card → Card or Pass.';

  @override
  String get walletStep4Shortcut =>
      'Pick “Run Shortcut” → “Azix” and pass Shortcut Input to it.';

  @override
  String get walletStep6 => 'Tap the checkmark at the top right.';

  @override
  String get walletCheck =>
      'Check: pay with Apple Pay once – the payment appears on the home screen. Payments from remembered cards and shops are filed automatically.';

  @override
  String get walletNote => 'iOS 17 or newer. The app does not need to be open.';

  @override
  String get day => 'Day';

  @override
  String get today => 'Today';

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String get importBackup => 'Import data';

  @override
  String get importBackupSubtitle =>
      'History from another money app or your bank';

  @override
  String get importReading => 'Reading the file…';

  @override
  String get importFailed => 'Couldn\'t find transactions in this file.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return '$accounts accounts, $categories categories, $transactions transactions and $transfers transfers from $from to $to.';
  }

  @override
  String get importReplace => 'Replace my data';

  @override
  String importReplaceNote(String currency) {
    return 'Removes the accounts, categories and history in the app now, and makes $currency the main currency, as in the backup.';
  }

  @override
  String get importAdd => 'Add to my data';

  @override
  String get importAddNote =>
      'What you have stays. Importing the same file again updates its entries instead of duplicating them.';

  @override
  String importDone(int count) {
    return 'Imported $count entries';
  }

  @override
  String get transfer => 'Transfer';

  @override
  String get fromAccount => 'From account';

  @override
  String get toAccount => 'To account';

  @override
  String get received => 'Received';

  @override
  String get transferBetweenAccounts => 'Transfer between accounts';

  @override
  String get transactionDate => 'Date';

  @override
  String get merchant => 'Merchant';

  @override
  String get source => 'Added';

  @override
  String get sourceManual => 'By hand';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Imported';

  @override
  String get deleteTransactionTitle => 'Delete transaction?';

  @override
  String get deleteTransferBody =>
      'Both sides of the transfer will be deleted.';

  @override
  String get noRateToMove =>
      'No exchange rate to convert into this account\'s currency.';

  @override
  String get merchants => 'Shops';

  @override
  String get merchantsSubtitle => 'Which category each shop\'s payments go to';

  @override
  String get noMerchants =>
      'No shops yet. A shop appears here when you sort an Apple Wallet payment with “Sort automatically next time” on.';

  @override
  String get forgetMerchant => 'Forget this shop';

  @override
  String get forgetMerchantNote =>
      'The next payment from it will be asked about again.';

  @override
  String get appearance => 'Appearance';

  @override
  String get importReplaceNoteKeep =>
      'Removes the accounts, categories and history in the app now.';

  @override
  String importNewAccount(String name) {
    return 'New account “$name”';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Transfers between accounts are left out: $count.';
  }

  @override
  String get aboutDeveloper => 'Developer';

  @override
  String get aboutTagline => 'We build apps that connect people';

  @override
  String get aboutText =>
      'A small studio making social apps, games and privacy-friendly utilities for iPhone, Android and Mac.';

  @override
  String get exportData => 'Export data';

  @override
  String get exportDataSubtitle =>
      'Save everything to a file to restore it later';

  @override
  String get exportDone =>
      'Saved. To restore, use Import data and pick this file.';

  @override
  String get exportFailed => 'Couldn\'t save the file.';

  @override
  String get sharedWallet => 'Shared wallet';

  @override
  String get newSharedWallet => 'New shared wallet';

  @override
  String get sharedWalletIntro =>
      'One balance with other people: everyone adds their top-ups and expenses, and everyone sees them. Kept in iCloud; invite people with a link.';

  @override
  String get sharedWalletNameHint => 'Name, e.g. Family';

  @override
  String get yourName => 'Your name';

  @override
  String get yourNameNote => 'The other members see you by this name.';

  @override
  String get create => 'Create';

  @override
  String get invite => 'Invite';

  @override
  String inviteMessage(String name) {
    return 'Join the shared wallet “$name” in Azix:';
  }

  @override
  String get members => 'Members';

  @override
  String youSuffix(String name) {
    return '$name (you)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Put in $deposited · share of expenses $share';
  }

  @override
  String get debts => 'Who owes whom';

  @override
  String get allSettled => 'Everyone is even';

  @override
  String get settleUp => 'Settled';

  @override
  String get settleUpTitle => 'Mark as settled?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from gave $to $amount directly, outside the wallet.';
  }

  @override
  String get settlements => 'Settled directly';

  @override
  String get topUp => 'Top up';

  @override
  String get addedBy => 'Added by';

  @override
  String get leaveWallet => 'Leave wallet';

  @override
  String get leaveWalletBody =>
      'The wallet disappears from this phone. The other members keep it.';

  @override
  String get deleteWalletForAll => 'Delete for everyone';

  @override
  String get deleteSharedWalletBody =>
      'The wallet and all its transactions are deleted for every member.';

  @override
  String get rename => 'Rename';

  @override
  String get noICloud =>
      'Sign in to iCloud in the iPhone Settings to use shared wallets.';

  @override
  String get cloudOffline =>
      'No connection to iCloud. Changes will be sent once you are online.';

  @override
  String get cloudFailed => 'Couldn\'t reach iCloud. Try again.';

  @override
  String get joinFailed => 'Couldn\'t join the shared wallet.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Topped up $toppedUp · spent $spent';
  }

  @override
  String get sharedPotNote =>
      'The money in the wallet is shared: everyone sees how much each person topped up and spent.';

  @override
  String get sharedSplitNote =>
      'Expenses are split equally between the members. Top-ups count for whoever made them.';

  @override
  String sharedMembersCount(int count) {
    return 'Members: $count';
  }

  @override
  String get sharedBadge => 'Shared';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get safeToday => 'Safe to spend today';

  @override
  String get overToday => 'Over today\'s budget';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay a day · $left left this month';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Monthly budget exceeded by $amount';
  }

  @override
  String get setBudget => 'Set a monthly budget';

  @override
  String get monthlyBudget => 'Monthly budget';

  @override
  String get budgetNote =>
      'How much you plan to spend in a month. Azix spreads what is left over the remaining days and shows how much you can spend today, in the app and in the widget.';

  @override
  String budgetSuggestion(String amount) {
    return 'You usually spend about $amount a month';
  }

  @override
  String get removeBudget => 'Remove budget';

  @override
  String get budgetOff => 'Not set';
}
