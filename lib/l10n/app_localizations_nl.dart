// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Totaal saldo';

  @override
  String monthSummary(String income, String expense) {
    return 'Deze maand: $income  ·  $expense';
  }

  @override
  String get income => 'Inkomsten';

  @override
  String get expense => 'Uitgave';

  @override
  String get history => 'Geschiedenis';

  @override
  String get noTransactions => 'Nog geen transacties';

  @override
  String get noCategory => 'Zonder categorie';

  @override
  String get category => 'Categorie';

  @override
  String get choose => 'Kies';

  @override
  String get account => 'Rekening';

  @override
  String get accounts => 'Rekeningen';

  @override
  String get noteHint => 'Notitie (optioneel)';

  @override
  String get save => 'Bewaar';

  @override
  String get cancel => 'Annuleer';

  @override
  String get delete => 'Verwijder';

  @override
  String get newAccount => 'Nieuwe rekening';

  @override
  String get accountNameHint => 'Naam';

  @override
  String get initialBalanceHint => 'Beginsaldo (0)';

  @override
  String get includeInTotal => 'Meetellen in totaal saldo';

  @override
  String get excludedFromTotal => 'Telt niet mee in totaal';

  @override
  String get addAccount => 'Rekening';

  @override
  String get deleteAccountTitle => 'Rekening verwijderen?';

  @override
  String get deleteAccountBody =>
      'Alle transacties van deze rekening worden ook verwijderd.';

  @override
  String get accountTypeCard => 'Kaart';

  @override
  String get accountTypeCash => 'Contant';

  @override
  String get accountTypeInvestment => 'Beleggingen';

  @override
  String get accountTypeOther => 'Overig';

  @override
  String get settings => 'Instellingen';

  @override
  String get currency => 'Valuta';

  @override
  String get currencyNote =>
      'Het totale saldo en de maandtotalen worden in deze valuta getoond. Rekeningen in andere valuta worden omgerekend tegen de koers van de Nationale Bank van Oekraïne.';

  @override
  String get mainCurrency => 'Hoofdvaluta';

  @override
  String ratesUpdated(String date) {
    return 'Koersen van $date';
  }

  @override
  String get ratesNotLoaded =>
      'Wisselkoersen nog niet geladen – daarvoor is internet nodig.';

  @override
  String missingRate(String currencies) {
    return 'Niet meegeteld, nog geen wisselkoers: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wallet-betalingen om in te delen',
      one: '1 Wallet-betaling om in te delen',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Nieuw uit Wallet';

  @override
  String get unknownMerchant => 'Betaling';

  @override
  String importAmountUnreadable(String raw) {
    return 'Kon het bedrag \"$raw\" niet lezen – vul het in.';
  }

  @override
  String get rememberChoice => 'Volgende keer automatisch indelen';

  @override
  String get discard => 'Negeer';

  @override
  String get categories => 'Categorieën';

  @override
  String get newCategory => 'Nieuwe categorie';

  @override
  String get group => 'Groep';

  @override
  String get noGroup => 'Geen groep';

  @override
  String get newGroup => 'Nieuwe groep';

  @override
  String get color => 'Kleur';

  @override
  String colorFromGroup(String group) {
    return 'Kleur komt van de groep $group';
  }

  @override
  String get deleteCategoryTitle => 'Categorie verwijderen?';

  @override
  String get deleteCategoryBody =>
      'De transacties blijven, maar zonder categorie.';

  @override
  String get deleteGroupTitle => 'Groep verwijderen?';

  @override
  String get deleteGroupBody =>
      'De categorieën blijven en krijgen hun eigen kleuren terug.';

  @override
  String get emptyGroup => 'Nog geen categorieën';

  @override
  String get addCategory => 'Categorie';

  @override
  String get addGroup => 'Groep';

  @override
  String get groupLiving => 'Huishouden';

  @override
  String get groupLife => 'Vrije tijd';

  @override
  String get catFood => 'Boodschappen';

  @override
  String get catHome => 'Wonen';

  @override
  String get catTransport => 'Vervoer';

  @override
  String get catFun => 'Uitgaan';

  @override
  String get catHealth => 'Gezondheid';

  @override
  String get catOther => 'Overig';

  @override
  String get catSalary => 'Salaris';

  @override
  String get catOtherIncome => 'Overig';

  @override
  String get statistics => 'Statistieken';

  @override
  String get month => 'Maand';

  @override
  String get year => 'Jaar';

  @override
  String get net => 'Netto';

  @override
  String get expensesByCategory => 'Uitgaven per categorie';

  @override
  String get noTransactionsDay => 'Geen transacties op deze dag';

  @override
  String get noTransactionsPeriod => 'Geen transacties in deze periode';

  @override
  String get statsCountedNote =>
      'Alleen rekeningen die meetellen in het totale saldo worden meegerekend.';

  @override
  String get language => 'Taal';

  @override
  String get languageSystem => 'Zoals op de telefoon';

  @override
  String get theme => 'Thema';

  @override
  String get themeSystem => 'Zoals op de telefoon';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle => 'Kaartbetalingen automatisch toevoegen';

  @override
  String get walletIntro =>
      'Je iPhone kan elke Apple Pay-betaling naar de app sturen. Je stelt dit één keer in in de app Opdrachten – het duurt ongeveer een minuut.';

  @override
  String get walletAddShortcut => 'Voeg opdracht toe';

  @override
  String get walletOpenShortcuts => 'Open Opdrachten';

  @override
  String get walletStep1 =>
      'Open Opdrachten → tabblad \'Automatisering\' → tik op \'+\'.';

  @override
  String get walletStep2 => 'Kies \'Transactie\' (Wallet).';

  @override
  String get walletStep3 =>
      'Kies je kaarten, laat alle categorieën aan staan, kies \'Voer direct uit\' en tik op \'Volgende\'.';

  @override
  String get walletStep4Action =>
      'Tik op \'Nieuwe lege automatisering\' → \'Voeg taak toe\', zoek \'Azix\' en kies \'Wallet-betaling toevoegen\'.';

  @override
  String get walletStep5Action =>
      'Typ de velden niet zelf: tik op het veld → \'Kies variabele\' → bovenaan op \'Receive transaction as input\'. Tik daarna op de blauwe \'Opdrachtinvoer\' in het veld en kies: Bedrag → Bedrag, Winkel → Verkoper, Kaart → Kaart of pas.';

  @override
  String get walletStep4Shortcut =>
      'Kies \'Voer opdracht uit\' → \'Azix\' en geef de opdrachtinvoer door.';

  @override
  String get walletStep6 => 'Tik rechtsboven op het vinkje.';

  @override
  String get walletCheck =>
      'Controle: betaal één keer met Apple Pay – de betaling verschijnt op het hoofdscherm. Betalingen van onthouden kaarten en winkels worden automatisch ingedeeld.';

  @override
  String get walletNote => 'iOS 17 of nieuwer. De app hoeft niet open te zijn.';

  @override
  String get day => 'Dag';

  @override
  String get today => 'Vandaag';

  @override
  String get previous => 'Vorige';

  @override
  String get next => 'Volgende';

  @override
  String get importBackup => 'Gegevens importeren';

  @override
  String get importBackupSubtitle =>
      'Geschiedenis uit een andere geldapp of van je bank';

  @override
  String get importReading => 'Bestand lezen…';

  @override
  String get importFailed => 'Geen transacties gevonden in dit bestand.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return '$accounts rekeningen, $categories categorieën, $transactions transacties en $transfers overboekingen van $from tot $to.';
  }

  @override
  String get importReplace => 'Vervang mijn gegevens';

  @override
  String importReplaceNote(String currency) {
    return 'Verwijdert de huidige rekeningen, categorieën en geschiedenis in de app en maakt $currency de hoofdvaluta, zoals in de back-up.';
  }

  @override
  String get importAdd => 'Voeg toe aan mijn gegevens';

  @override
  String get importAddNote =>
      'Wat je hebt blijft. Importeer je hetzelfde bestand opnieuw, dan worden de items bijgewerkt in plaats van verdubbeld.';

  @override
  String importDone(int count) {
    return '$count items geïmporteerd';
  }

  @override
  String get transfer => 'Overboeking';

  @override
  String get fromAccount => 'Van rekening';

  @override
  String get toAccount => 'Naar rekening';

  @override
  String get received => 'Ontvangen';

  @override
  String get transferBetweenAccounts => 'Overboeking tussen rekeningen';

  @override
  String get transactionDate => 'Datum';

  @override
  String get merchant => 'Winkel';

  @override
  String get source => 'Toegevoegd';

  @override
  String get sourceManual => 'Handmatig';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Geïmporteerd';

  @override
  String get deleteTransactionTitle => 'Transactie verwijderen?';

  @override
  String get deleteTransferBody =>
      'Beide kanten van de overboeking worden verwijderd.';

  @override
  String get noRateToMove =>
      'Geen wisselkoers om naar de valuta van deze rekening om te rekenen.';

  @override
  String get merchants => 'Winkels';

  @override
  String get merchantsSubtitle =>
      'In welke categorie de betalingen van elke winkel komen';

  @override
  String get noMerchants =>
      'Nog geen winkels. Een winkel verschijnt hier als je een Apple Wallet-betaling indeelt met \'Volgende keer automatisch indelen\' aan.';

  @override
  String get forgetMerchant => 'Vergeet deze winkel';

  @override
  String get forgetMerchantNote =>
      'Bij de volgende betaling daar wordt het opnieuw gevraagd.';

  @override
  String get appearance => 'Weergave';

  @override
  String get importReplaceNoteKeep =>
      'Verwijdert de huidige rekeningen, categorieën en geschiedenis in de app.';

  @override
  String importNewAccount(String name) {
    return 'Nieuwe rekening \'$name\'';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Overboekingen tussen rekeningen zijn overgeslagen: $count.';
  }

  @override
  String get aboutDeveloper => 'Ontwikkelaar';

  @override
  String get aboutTagline => 'Wij maken apps die mensen verbinden';

  @override
  String get aboutText =>
      'Een kleine studio die sociale apps, games en privacyvriendelijke tools maakt voor iPhone, Android en Mac.';

  @override
  String get exportData => 'Gegevens exporteren';

  @override
  String get exportDataSubtitle =>
      'Alles in een bestand bewaren om later te herstellen';

  @override
  String get exportDone =>
      'Bewaard. Herstel via \'Gegevens importeren\' en kies dit bestand.';

  @override
  String get exportFailed => 'Kon het bestand niet bewaren.';

  @override
  String get sharedWallet => 'Gedeelde pot';

  @override
  String get newSharedWallet => 'Nieuwe gedeelde pot';

  @override
  String get sharedWalletIntro =>
      'Eén saldo met anderen: iedereen voegt zijn stortingen en uitgaven toe, en iedereen ziet ze. Bewaard in iCloud, uitnodigen met een link.';

  @override
  String get sharedWalletNameHint => 'Naam, bijv. Gezin';

  @override
  String get yourName => 'Je naam';

  @override
  String get yourNameNote => 'Onder deze naam zien de andere leden je.';

  @override
  String get create => 'Maken';

  @override
  String get invite => 'Uitnodigen';

  @override
  String inviteMessage(String name) {
    return 'Doe mee met de gedeelde pot ‘$name’ in Azix:';
  }

  @override
  String get members => 'Leden';

  @override
  String youSuffix(String name) {
    return '$name (jij)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Ingelegd $deposited · aandeel in uitgaven $share';
  }

  @override
  String get debts => 'Wie is wie wat schuldig';

  @override
  String get allSettled => 'Iedereen staat quitte';

  @override
  String get settleUp => 'Verrekend';

  @override
  String get settleUpTitle => 'Als verrekend markeren?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from geeft $to $amount rechtstreeks, buiten de pot.';
  }

  @override
  String get settlements => 'Rechtstreeks verrekend';

  @override
  String get topUp => 'Inleggen';

  @override
  String get addedBy => 'Toegevoegd door';

  @override
  String get leaveWallet => 'Pot verlaten';

  @override
  String get leaveWalletBody =>
      'De pot verdwijnt van deze telefoon. De andere leden houden hem.';

  @override
  String get deleteWalletForAll => 'Voor iedereen verwijderen';

  @override
  String get deleteSharedWalletBody =>
      'De pot en al zijn transacties worden bij alle leden verwijderd.';

  @override
  String get rename => 'Hernoemen';

  @override
  String get noICloud =>
      'Log in bij iCloud in de iPhone-instellingen om gedeelde potten te gebruiken.';

  @override
  String get cloudOffline =>
      'Geen verbinding met iCloud. Wijzigingen worden verstuurd zodra je online bent.';

  @override
  String get cloudFailed => 'Kan iCloud niet bereiken. Probeer het opnieuw.';

  @override
  String get joinFailed => 'Deelnemen aan de gedeelde portemonnee is mislukt.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Gestort $toppedUp · uitgegeven $spent';
  }

  @override
  String get sharedPotNote =>
      'Het geld in de portemonnee is gedeeld: je ziet hoeveel iedereen heeft gestort en uitgegeven.';

  @override
  String get sharedSplitNote =>
      'Uitgaven worden gelijk verdeeld over de leden. Stortingen tellen voor wie ze heeft gedaan.';

  @override
  String sharedMembersCount(int count) {
    return 'Leden: $count';
  }

  @override
  String get sharedBadge => 'Gedeeld';

  @override
  String get yesterday => 'Gisteren';

  @override
  String get safeToday => 'Vandaag te besteden';

  @override
  String get overToday => 'Vandaag boven budget';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay per dag · nog $left deze maand';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Maandbudget overschreden met $amount';
  }

  @override
  String get setBudget => 'Maandbudget instellen';

  @override
  String get monthlyBudget => 'Maandbudget';

  @override
  String get budgetNote =>
      'Hoeveel je per maand wilt uitgeven. Azix verdeelt de rest over de resterende dagen en toont hoeveel je vandaag kunt uitgeven, in de app en in de widget.';

  @override
  String budgetSuggestion(String amount) {
    return 'Je geeft meestal zo\'n $amount per maand uit';
  }

  @override
  String get removeBudget => 'Budget verwijderen';

  @override
  String get budgetOff => 'Niet ingesteld';
}
