import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('it'),
    Locale('nl'),
    Locale('pl'),
    Locale('uk'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Azix'**
  String get appTitle;

  /// No description provided for @totalBalance.
  ///
  /// In en, this message translates to:
  /// **'Total balance'**
  String get totalBalance;

  /// No description provided for @monthSummary.
  ///
  /// In en, this message translates to:
  /// **'This month: {income}  ·  {expense}'**
  String monthSummary(String income, String expense);

  /// No description provided for @income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get income;

  /// No description provided for @expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get expense;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @noTransactions.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet'**
  String get noTransactions;

  /// No description provided for @noCategory.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get noCategory;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @choose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get choose;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get accounts;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteHint;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @newAccount.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get newAccount;

  /// No description provided for @accountNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountNameHint;

  /// No description provided for @initialBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Starting balance (0)'**
  String get initialBalanceHint;

  /// No description provided for @includeInTotal.
  ///
  /// In en, this message translates to:
  /// **'Include in total balance'**
  String get includeInTotal;

  /// No description provided for @excludedFromTotal.
  ///
  /// In en, this message translates to:
  /// **'Not included in total'**
  String get excludedFromTotal;

  /// No description provided for @addAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get addAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'All transactions of this account will be deleted too.'**
  String get deleteAccountBody;

  /// No description provided for @accountTypeCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get accountTypeCard;

  /// No description provided for @accountTypeCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get accountTypeCash;

  /// No description provided for @accountTypeInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get accountTypeInvestment;

  /// No description provided for @accountTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get accountTypeOther;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get currency;

  /// No description provided for @currencyNote.
  ///
  /// In en, this message translates to:
  /// **'The total balance and monthly totals are shown in this currency. Accounts in other currencies are converted at the National Bank of Ukraine rate.'**
  String get currencyNote;

  /// No description provided for @mainCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get mainCurrency;

  /// No description provided for @ratesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Rates as of {date}'**
  String ratesUpdated(String date);

  /// No description provided for @ratesNotLoaded.
  ///
  /// In en, this message translates to:
  /// **'Exchange rates not loaded yet – they need an internet connection.'**
  String get ratesNotLoaded;

  /// No description provided for @missingRate.
  ///
  /// In en, this message translates to:
  /// **'Not counted, no exchange rate yet: {currencies}'**
  String missingRate(String currencies);

  /// No description provided for @walletPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Wallet payment to sort} other{{count} Wallet payments to sort}}'**
  String walletPending(int count);

  /// No description provided for @walletInboxTitle.
  ///
  /// In en, this message translates to:
  /// **'New from Wallet'**
  String get walletInboxTitle;

  /// No description provided for @unknownMerchant.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get unknownMerchant;

  /// No description provided for @importAmountUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read the amount \"{raw}\" – please enter it.'**
  String importAmountUnreadable(String raw);

  /// No description provided for @rememberChoice.
  ///
  /// In en, this message translates to:
  /// **'Sort automatically next time'**
  String get rememberChoice;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @newCategory.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get newCategory;

  /// No description provided for @group.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get group;

  /// No description provided for @noGroup.
  ///
  /// In en, this message translates to:
  /// **'No group'**
  String get noGroup;

  /// No description provided for @newGroup.
  ///
  /// In en, this message translates to:
  /// **'New group'**
  String get newGroup;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get color;

  /// No description provided for @colorFromGroup.
  ///
  /// In en, this message translates to:
  /// **'Colour comes from the group {group}'**
  String colorFromGroup(String group);

  /// No description provided for @deleteCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete category?'**
  String get deleteCategoryTitle;

  /// No description provided for @deleteCategoryBody.
  ///
  /// In en, this message translates to:
  /// **'Its transactions stay, but without a category.'**
  String get deleteCategoryBody;

  /// No description provided for @deleteGroupTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete group?'**
  String get deleteGroupTitle;

  /// No description provided for @deleteGroupBody.
  ///
  /// In en, this message translates to:
  /// **'Its categories stay and get their own colours back.'**
  String get deleteGroupBody;

  /// No description provided for @emptyGroup.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get emptyGroup;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get addCategory;

  /// No description provided for @addGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get addGroup;

  /// No description provided for @groupLiving.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get groupLiving;

  /// No description provided for @groupLife.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle'**
  String get groupLife;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catFun.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get catFun;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOtherIncome;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get year;

  /// No description provided for @net.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get net;

  /// No description provided for @expensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get expensesByCategory;

  /// No description provided for @noTransactionsDay.
  ///
  /// In en, this message translates to:
  /// **'No transactions this day'**
  String get noTransactionsDay;

  /// No description provided for @noTransactionsPeriod.
  ///
  /// In en, this message translates to:
  /// **'No transactions in this period'**
  String get noTransactionsPeriod;

  /// No description provided for @statsCountedNote.
  ///
  /// In en, this message translates to:
  /// **'Only accounts included in the total balance are counted.'**
  String get statsCountedNote;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'As on the phone'**
  String get languageSystem;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'As on the phone'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @walletConnect.
  ///
  /// In en, this message translates to:
  /// **'Apple Wallet'**
  String get walletConnect;

  /// No description provided for @walletConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add card payments automatically'**
  String get walletConnectSubtitle;

  /// No description provided for @walletIntro.
  ///
  /// In en, this message translates to:
  /// **'Your iPhone can send every Apple Pay payment to the app. Set it up once in the Shortcuts app – it takes about a minute.'**
  String get walletIntro;

  /// No description provided for @walletAddShortcut.
  ///
  /// In en, this message translates to:
  /// **'Add the shortcut'**
  String get walletAddShortcut;

  /// No description provided for @walletOpenShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts'**
  String get walletOpenShortcuts;

  /// No description provided for @walletStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts → the Automation tab → tap +.'**
  String get walletStep1;

  /// No description provided for @walletStep2.
  ///
  /// In en, this message translates to:
  /// **'Choose Transaction (Wallet).'**
  String get walletStep2;

  /// No description provided for @walletStep3.
  ///
  /// In en, this message translates to:
  /// **'Select your cards, leave all categories on, choose Run Immediately, then Next.'**
  String get walletStep3;

  /// No description provided for @walletStep4Action.
  ///
  /// In en, this message translates to:
  /// **'Tap New Blank Automation → Add Action, search for “Azix” and pick “Add Wallet payment”.'**
  String get walletStep4Action;

  /// No description provided for @walletStep5Action.
  ///
  /// In en, this message translates to:
  /// **'Fill each field without typing: tap the field → Select Variable → tap “Receive transaction as input” at the top. Then tap the blue “Shortcut Input” that appeared in the field and choose: Amount → Amount, Merchant → Merchant, Card → Card or Pass.'**
  String get walletStep5Action;

  /// No description provided for @walletStep4Shortcut.
  ///
  /// In en, this message translates to:
  /// **'Pick “Run Shortcut” → “Azix” and pass Shortcut Input to it.'**
  String get walletStep4Shortcut;

  /// No description provided for @walletStep6.
  ///
  /// In en, this message translates to:
  /// **'Tap the checkmark at the top right.'**
  String get walletStep6;

  /// No description provided for @walletCheck.
  ///
  /// In en, this message translates to:
  /// **'Check: pay with Apple Pay once – the payment appears on the home screen. Payments from remembered cards and shops are filed automatically.'**
  String get walletCheck;

  /// No description provided for @walletNote.
  ///
  /// In en, this message translates to:
  /// **'iOS 17 or newer. The app does not need to be open.'**
  String get walletNote;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @importBackup.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get importBackup;

  /// No description provided for @importBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'History from another money app or your bank'**
  String get importBackupSubtitle;

  /// No description provided for @importReading.
  ///
  /// In en, this message translates to:
  /// **'Reading the file…'**
  String get importReading;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find transactions in this file.'**
  String get importFailed;

  /// No description provided for @importSummary.
  ///
  /// In en, this message translates to:
  /// **'{accounts} accounts, {categories} categories, {transactions} transactions and {transfers} transfers from {from} to {to}.'**
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  );

  /// No description provided for @importReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace my data'**
  String get importReplace;

  /// No description provided for @importReplaceNote.
  ///
  /// In en, this message translates to:
  /// **'Removes the accounts, categories and history in the app now, and makes {currency} the main currency, as in the backup.'**
  String importReplaceNote(String currency);

  /// No description provided for @importAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to my data'**
  String get importAdd;

  /// No description provided for @importAddNote.
  ///
  /// In en, this message translates to:
  /// **'What you have stays. Importing the same file again updates its entries instead of duplicating them.'**
  String get importAddNote;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} entries'**
  String importDone(int count);

  /// No description provided for @transfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transfer;

  /// No description provided for @fromAccount.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get fromAccount;

  /// No description provided for @toAccount.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get toAccount;

  /// No description provided for @received.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get received;

  /// No description provided for @transferBetweenAccounts.
  ///
  /// In en, this message translates to:
  /// **'Transfer between accounts'**
  String get transferBetweenAccounts;

  /// No description provided for @transactionDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get transactionDate;

  /// No description provided for @merchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant'**
  String get merchant;

  /// No description provided for @source.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get source;

  /// No description provided for @sourceManual.
  ///
  /// In en, this message translates to:
  /// **'By hand'**
  String get sourceManual;

  /// No description provided for @sourceShortcut.
  ///
  /// In en, this message translates to:
  /// **'Apple Wallet'**
  String get sourceShortcut;

  /// No description provided for @sourceImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get sourceImported;

  /// No description provided for @deleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get deleteTransactionTitle;

  /// No description provided for @deleteTransferBody.
  ///
  /// In en, this message translates to:
  /// **'Both sides of the transfer will be deleted.'**
  String get deleteTransferBody;

  /// No description provided for @noRateToMove.
  ///
  /// In en, this message translates to:
  /// **'No exchange rate to convert into this account\'s currency.'**
  String get noRateToMove;

  /// No description provided for @merchants.
  ///
  /// In en, this message translates to:
  /// **'Shops'**
  String get merchants;

  /// No description provided for @merchantsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Which category each shop\'s payments go to'**
  String get merchantsSubtitle;

  /// No description provided for @noMerchants.
  ///
  /// In en, this message translates to:
  /// **'No shops yet. A shop appears here when you sort an Apple Wallet payment with “Sort automatically next time” on.'**
  String get noMerchants;

  /// No description provided for @forgetMerchant.
  ///
  /// In en, this message translates to:
  /// **'Forget this shop'**
  String get forgetMerchant;

  /// No description provided for @forgetMerchantNote.
  ///
  /// In en, this message translates to:
  /// **'The next payment from it will be asked about again.'**
  String get forgetMerchantNote;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @importReplaceNoteKeep.
  ///
  /// In en, this message translates to:
  /// **'Removes the accounts, categories and history in the app now.'**
  String get importReplaceNoteKeep;

  /// No description provided for @importNewAccount.
  ///
  /// In en, this message translates to:
  /// **'New account “{name}”'**
  String importNewAccount(String name);

  /// No description provided for @importSkippedTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers between accounts are left out: {count}.'**
  String importSkippedTransfers(int count);

  /// No description provided for @aboutDeveloper.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get aboutDeveloper;

  /// No description provided for @aboutTagline.
  ///
  /// In en, this message translates to:
  /// **'We build apps that connect people'**
  String get aboutTagline;

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'A small studio making social apps, games and privacy-friendly utilities for iPhone, Android and Mac.'**
  String get aboutText;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @exportDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save everything to a file to restore it later'**
  String get exportDataSubtitle;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Saved. To restore, use Import data and pick this file.'**
  String get exportDone;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save the file.'**
  String get exportFailed;

  /// No description provided for @sharedWallet.
  ///
  /// In en, this message translates to:
  /// **'Shared wallet'**
  String get sharedWallet;

  /// No description provided for @newSharedWallet.
  ///
  /// In en, this message translates to:
  /// **'New shared wallet'**
  String get newSharedWallet;

  /// No description provided for @sharedWalletIntro.
  ///
  /// In en, this message translates to:
  /// **'One balance with other people: everyone adds their top-ups and expenses, and everyone sees them. Kept in iCloud; invite people with a link.'**
  String get sharedWalletIntro;

  /// No description provided for @sharedWalletNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name, e.g. Family'**
  String get sharedWalletNameHint;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourName;

  /// No description provided for @yourNameNote.
  ///
  /// In en, this message translates to:
  /// **'The other members see you by this name.'**
  String get yourNameNote;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get invite;

  /// No description provided for @inviteMessage.
  ///
  /// In en, this message translates to:
  /// **'Join the shared wallet “{name}” in Azix:'**
  String inviteMessage(String name);

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get members;

  /// No description provided for @youSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} (you)'**
  String youSuffix(String name);

  /// No description provided for @memberSummary.
  ///
  /// In en, this message translates to:
  /// **'Put in {deposited} · share of expenses {share}'**
  String memberSummary(String deposited, String share);

  /// No description provided for @debts.
  ///
  /// In en, this message translates to:
  /// **'Who owes whom'**
  String get debts;

  /// No description provided for @allSettled.
  ///
  /// In en, this message translates to:
  /// **'Everyone is even'**
  String get allSettled;

  /// No description provided for @settleUp.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get settleUp;

  /// No description provided for @settleUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as settled?'**
  String get settleUpTitle;

  /// No description provided for @settleUpBody.
  ///
  /// In en, this message translates to:
  /// **'{from} gave {to} {amount} directly, outside the wallet.'**
  String settleUpBody(String from, String to, String amount);

  /// No description provided for @settlements.
  ///
  /// In en, this message translates to:
  /// **'Settled directly'**
  String get settlements;

  /// No description provided for @topUp.
  ///
  /// In en, this message translates to:
  /// **'Top up'**
  String get topUp;

  /// No description provided for @addedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by'**
  String get addedBy;

  /// No description provided for @leaveWallet.
  ///
  /// In en, this message translates to:
  /// **'Leave wallet'**
  String get leaveWallet;

  /// No description provided for @leaveWalletBody.
  ///
  /// In en, this message translates to:
  /// **'The wallet disappears from this phone. The other members keep it.'**
  String get leaveWalletBody;

  /// No description provided for @deleteWalletForAll.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get deleteWalletForAll;

  /// No description provided for @deleteSharedWalletBody.
  ///
  /// In en, this message translates to:
  /// **'The wallet and all its transactions are deleted for every member.'**
  String get deleteSharedWalletBody;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @noICloud.
  ///
  /// In en, this message translates to:
  /// **'Sign in to iCloud in the iPhone Settings to use shared wallets.'**
  String get noICloud;

  /// No description provided for @cloudOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection to iCloud. Changes will be sent once you are online.'**
  String get cloudOffline;

  /// No description provided for @cloudFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach iCloud. Try again.'**
  String get cloudFailed;

  /// No description provided for @joinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join the shared wallet.'**
  String get joinFailed;

  /// No description provided for @memberPot.
  ///
  /// In en, this message translates to:
  /// **'Topped up {toppedUp} · spent {spent}'**
  String memberPot(String toppedUp, String spent);

  /// No description provided for @sharedPotNote.
  ///
  /// In en, this message translates to:
  /// **'The money in the wallet is shared: everyone sees how much each person topped up and spent.'**
  String get sharedPotNote;

  /// No description provided for @sharedSplitNote.
  ///
  /// In en, this message translates to:
  /// **'Expenses are split equally between the members. Top-ups count for whoever made them.'**
  String get sharedSplitNote;

  /// No description provided for @sharedMembersCount.
  ///
  /// In en, this message translates to:
  /// **'Members: {count}'**
  String sharedMembersCount(int count);

  /// No description provided for @sharedBadge.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get sharedBadge;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @safeToday.
  ///
  /// In en, this message translates to:
  /// **'Safe to spend today'**
  String get safeToday;

  /// No description provided for @overToday.
  ///
  /// In en, this message translates to:
  /// **'Over today\'s budget'**
  String get overToday;

  /// No description provided for @budgetPerDay.
  ///
  /// In en, this message translates to:
  /// **'{perDay} a day · {left} left this month'**
  String budgetPerDay(String perDay, String left);

  /// No description provided for @budgetMonthOver.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget exceeded by {amount}'**
  String budgetMonthOver(String amount);

  /// No description provided for @setBudget.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly budget'**
  String get setBudget;

  /// No description provided for @monthlyBudget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get monthlyBudget;

  /// No description provided for @budgetNote.
  ///
  /// In en, this message translates to:
  /// **'How much you plan to spend in a month. Azix spreads what is left over the remaining days and shows how much you can spend today, in the app and in the widget.'**
  String get budgetNote;

  /// No description provided for @budgetSuggestion.
  ///
  /// In en, this message translates to:
  /// **'You usually spend about {amount} a month'**
  String budgetSuggestion(String amount);

  /// No description provided for @removeBudget.
  ///
  /// In en, this message translates to:
  /// **'Remove budget'**
  String get removeBudget;

  /// No description provided for @budgetOff.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get budgetOff;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'cs',
    'de',
    'en',
    'fr',
    'it',
    'nl',
    'pl',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'uk':
      return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
