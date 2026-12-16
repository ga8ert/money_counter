// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Gesamtsaldo';

  @override
  String monthSummary(String income, String expense) {
    return 'Dieser Monat: $income  ·  $expense';
  }

  @override
  String get income => 'Einnahme';

  @override
  String get expense => 'Ausgabe';

  @override
  String get history => 'Verlauf';

  @override
  String get noTransactions => 'Noch keine Buchungen';

  @override
  String get noCategory => 'Ohne Kategorie';

  @override
  String get category => 'Kategorie';

  @override
  String get choose => 'Auswählen';

  @override
  String get account => 'Konto';

  @override
  String get accounts => 'Konten';

  @override
  String get noteHint => 'Notiz (optional)';

  @override
  String get save => 'Speichern';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get delete => 'Löschen';

  @override
  String get newAccount => 'Neues Konto';

  @override
  String get accountNameHint => 'Name';

  @override
  String get initialBalanceHint => 'Anfangssaldo (0)';

  @override
  String get includeInTotal => 'Im Gesamtsaldo berücksichtigen';

  @override
  String get excludedFromTotal => 'Nicht im Gesamtsaldo';

  @override
  String get addAccount => 'Konto';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Alle Buchungen dieses Kontos werden ebenfalls gelöscht.';

  @override
  String get accountTypeCard => 'Karte';

  @override
  String get accountTypeCash => 'Bargeld';

  @override
  String get accountTypeInvestment => 'Anlagen';

  @override
  String get accountTypeOther => 'Sonstiges';

  @override
  String get settings => 'Einstellungen';

  @override
  String get currency => 'Währung';

  @override
  String get currencyNote =>
      'Gesamtsaldo und Monatssummen werden in dieser Währung angezeigt. Konten in anderen Währungen werden zum Kurs der Nationalbank der Ukraine umgerechnet.';

  @override
  String get mainCurrency => 'Hauptwährung';

  @override
  String ratesUpdated(String date) {
    return 'Kurse vom $date';
  }

  @override
  String get ratesNotLoaded =>
      'Wechselkurse noch nicht geladen – dafür ist eine Internetverbindung nötig.';

  @override
  String missingRate(String currencies) {
    return 'Nicht berücksichtigt, noch kein Wechselkurs: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wallet-Zahlungen zum Zuordnen',
      one: '1 Wallet-Zahlung zum Zuordnen',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Neu aus Wallet';

  @override
  String get unknownMerchant => 'Zahlung';

  @override
  String importAmountUnreadable(String raw) {
    return 'Betrag „$raw“ konnte nicht gelesen werden – bitte eingeben.';
  }

  @override
  String get rememberChoice => 'Nächstes Mal automatisch zuordnen';

  @override
  String get discard => 'Verwerfen';

  @override
  String get categories => 'Kategorien';

  @override
  String get newCategory => 'Neue Kategorie';

  @override
  String get group => 'Gruppe';

  @override
  String get noGroup => 'Ohne Gruppe';

  @override
  String get newGroup => 'Neue Gruppe';

  @override
  String get color => 'Farbe';

  @override
  String colorFromGroup(String group) {
    return 'Farbe kommt von der Gruppe $group';
  }

  @override
  String get deleteCategoryTitle => 'Kategorie löschen?';

  @override
  String get deleteCategoryBody =>
      'Ihre Buchungen bleiben, aber ohne Kategorie.';

  @override
  String get deleteGroupTitle => 'Gruppe löschen?';

  @override
  String get deleteGroupBody =>
      'Ihre Kategorien bleiben und erhalten wieder eigene Farben.';

  @override
  String get emptyGroup => 'Noch keine Kategorien';

  @override
  String get addCategory => 'Kategorie';

  @override
  String get addGroup => 'Gruppe';

  @override
  String get groupLiving => 'Haushalt';

  @override
  String get groupLife => 'Freizeit';

  @override
  String get catFood => 'Lebensmittel';

  @override
  String get catHome => 'Wohnen';

  @override
  String get catTransport => 'Verkehr';

  @override
  String get catFun => 'Unterhaltung';

  @override
  String get catHealth => 'Gesundheit';

  @override
  String get catOther => 'Sonstiges';

  @override
  String get catSalary => 'Gehalt';

  @override
  String get catOtherIncome => 'Sonstiges';

  @override
  String get statistics => 'Statistik';

  @override
  String get month => 'Monat';

  @override
  String get year => 'Jahr';

  @override
  String get net => 'Saldo';

  @override
  String get expensesByCategory => 'Ausgaben nach Kategorie';

  @override
  String get noTransactionsDay => 'Keine Buchungen an diesem Tag';

  @override
  String get noTransactionsPeriod => 'Keine Buchungen in diesem Zeitraum';

  @override
  String get statsCountedNote =>
      'Es zählen nur Konten, die im Gesamtsaldo berücksichtigt werden.';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Wie auf dem Telefon';

  @override
  String get theme => 'Design';

  @override
  String get themeSystem => 'Wie auf dem Telefon';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle => 'Kartenzahlungen automatisch hinzufügen';

  @override
  String get walletIntro =>
      'Dein iPhone kann jede Apple-Pay-Zahlung an die App senden. Das richtest du einmal in der App „Kurzbefehle“ ein – dauert etwa eine Minute.';

  @override
  String get walletAddShortcut => 'Kurzbefehl hinzufügen';

  @override
  String get walletOpenShortcuts => 'Kurzbefehle öffnen';

  @override
  String get walletStep1 =>
      'Öffne „Kurzbefehle“ → Tab „Automation“ → tippe auf „+“.';

  @override
  String get walletStep2 => 'Wähle „Transaktion“ (Wallet).';

  @override
  String get walletStep3 =>
      'Wähle deine Karten, lass alle Kategorien aktiviert, wähle „Sofort ausführen“ und dann „Weiter“.';

  @override
  String get walletStep4Action =>
      'Tippe auf „Neue leere Automation“ → „Aktion hinzufügen“, suche nach „Azix“ und wähle „Wallet-Zahlung hinzufügen“.';

  @override
  String get walletStep5Action =>
      'Felder nicht abtippen: Tippe auf das Feld → „Variable auswählen“ → oben auf „Receive transaction as input“. Tippe dann auf die blaue „Kurzbefehleingabe“ im Feld und wähle: Betrag → Betrag, Händler → Händler, Karte → Karte oder Pass.';

  @override
  String get walletStep4Shortcut =>
      'Wähle „Kurzbefehl ausführen“ → „Azix“ und übergib die Kurzbefehleingabe.';

  @override
  String get walletStep6 => 'Tippe oben rechts auf das Häkchen.';

  @override
  String get walletCheck =>
      'Test: Bezahle einmal mit Apple Pay – die Zahlung erscheint auf dem Startbildschirm. Zahlungen von gemerkten Karten und Geschäften werden automatisch zugeordnet.';

  @override
  String get walletNote =>
      'iOS 17 oder neuer. Die App muss nicht geöffnet sein.';

  @override
  String get day => 'Tag';

  @override
  String get today => 'Heute';

  @override
  String get previous => 'Zurück';

  @override
  String get next => 'Weiter';

  @override
  String get importBackup => 'Daten importieren';

  @override
  String get importBackupSubtitle =>
      'Verlauf aus einer anderen Finanz-App oder von deiner Bank';

  @override
  String get importReading => 'Datei wird gelesen…';

  @override
  String get importFailed => 'In dieser Datei wurden keine Buchungen gefunden.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return '$accounts Konten, $categories Kategorien, $transactions Buchungen und $transfers Umbuchungen vom $from bis $to.';
  }

  @override
  String get importReplace => 'Meine Daten ersetzen';

  @override
  String importReplaceNote(String currency) {
    return 'Löscht die Konten, Kategorien und den Verlauf in der App und macht $currency zur Hauptwährung, wie in der Sicherung.';
  }

  @override
  String get importAdd => 'Zu meinen Daten hinzufügen';

  @override
  String get importAddNote =>
      'Vorhandenes bleibt. Wird dieselbe Datei erneut importiert, werden ihre Einträge aktualisiert statt verdoppelt.';

  @override
  String importDone(int count) {
    return '$count Einträge importiert';
  }

  @override
  String get transfer => 'Umbuchung';

  @override
  String get fromAccount => 'Von Konto';

  @override
  String get toAccount => 'Auf Konto';

  @override
  String get received => 'Gutgeschrieben';

  @override
  String get transferBetweenAccounts => 'Umbuchung zwischen Konten';

  @override
  String get transactionDate => 'Datum';

  @override
  String get merchant => 'Händler';

  @override
  String get source => 'Hinzugefügt';

  @override
  String get sourceManual => 'Von Hand';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Importiert';

  @override
  String get deleteTransactionTitle => 'Buchung löschen?';

  @override
  String get deleteTransferBody =>
      'Beide Seiten der Umbuchung werden gelöscht.';

  @override
  String get noRateToMove =>
      'Kein Wechselkurs, um in die Währung dieses Kontos umzurechnen.';

  @override
  String get merchants => 'Geschäfte';

  @override
  String get merchantsSubtitle =>
      'In welche Kategorie die Zahlungen jedes Geschäfts gehen';

  @override
  String get noMerchants =>
      'Noch keine Geschäfte. Ein Geschäft erscheint hier, wenn du eine Apple-Wallet-Zahlung mit aktiviertem „Nächstes Mal automatisch zuordnen“ zuordnest.';

  @override
  String get forgetMerchant => 'Geschäft vergessen';

  @override
  String get forgetMerchantNote =>
      'Bei der nächsten Zahlung von dort wird wieder nachgefragt.';

  @override
  String get appearance => 'Darstellung';

  @override
  String get importReplaceNoteKeep =>
      'Löscht die Konten, Kategorien und den Verlauf in der App.';

  @override
  String importNewAccount(String name) {
    return 'Neues Konto „$name“';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Umbuchungen zwischen Konten werden ausgelassen: $count.';
  }

  @override
  String get aboutDeveloper => 'Entwickler';

  @override
  String get aboutTagline => 'Wir entwickeln Apps, die Menschen verbinden';

  @override
  String get aboutText =>
      'Ein kleines Studio für Social Apps, Spiele und datenschutzfreundliche Tools für iPhone, Android und Mac.';

  @override
  String get exportData => 'Daten exportieren';

  @override
  String get exportDataSubtitle =>
      'Alles in einer Datei sichern, um es später wiederherzustellen';

  @override
  String get exportDone =>
      'Gespeichert. Zum Wiederherstellen „Daten importieren“ öffnen und diese Datei wählen.';

  @override
  String get exportFailed => 'Die Datei konnte nicht gespeichert werden.';

  @override
  String get sharedWallet => 'Gemeinsame Kasse';

  @override
  String get newSharedWallet => 'Neue gemeinsame Kasse';

  @override
  String get sharedWalletIntro =>
      'Ein Kontostand mit anderen: Jeder trägt seine Einzahlungen und Ausgaben ein, und alle sehen sie. Gespeichert in iCloud, Einladung per Link.';

  @override
  String get sharedWalletNameHint => 'Name, z. B. Familie';

  @override
  String get yourName => 'Ihr Name';

  @override
  String get yourNameNote =>
      'Die anderen Mitglieder sehen Sie unter diesem Namen.';

  @override
  String get create => 'Erstellen';

  @override
  String get invite => 'Einladen';

  @override
  String inviteMessage(String name) {
    return 'Treten Sie der gemeinsamen Kasse „$name“ in Azix bei:';
  }

  @override
  String get members => 'Mitglieder';

  @override
  String youSuffix(String name) {
    return '$name (Sie)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Eingezahlt $deposited · Anteil an Ausgaben $share';
  }

  @override
  String get debts => 'Wer schuldet wem';

  @override
  String get allSettled => 'Alle sind quitt';

  @override
  String get settleUp => 'Ausgeglichen';

  @override
  String get settleUpTitle => 'Als ausgeglichen markieren?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from gibt $to $amount direkt, außerhalb der Kasse.';
  }

  @override
  String get settlements => 'Direkt ausgeglichen';

  @override
  String get topUp => 'Einzahlen';

  @override
  String get addedBy => 'Hinzugefügt von';

  @override
  String get leaveWallet => 'Kasse verlassen';

  @override
  String get leaveWalletBody =>
      'Die Kasse verschwindet von diesem Telefon. Die anderen Mitglieder behalten sie.';

  @override
  String get deleteWalletForAll => 'Für alle löschen';

  @override
  String get deleteSharedWalletBody =>
      'Die Kasse und alle ihre Buchungen werden bei allen Mitgliedern gelöscht.';

  @override
  String get rename => 'Umbenennen';

  @override
  String get noICloud =>
      'Melden Sie sich in den iPhone-Einstellungen bei iCloud an, um gemeinsame Kassen zu nutzen.';

  @override
  String get cloudOffline =>
      'Keine Verbindung zu iCloud. Änderungen werden gesendet, sobald eine Verbindung besteht.';

  @override
  String get cloudFailed => 'iCloud nicht erreichbar. Bitte erneut versuchen.';

  @override
  String get joinFailed => 'Beitritt zum gemeinsamen Wallet fehlgeschlagen.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Eingezahlt $toppedUp · ausgegeben $spent';
  }

  @override
  String get sharedPotNote =>
      'Das Geld im Wallet gehört allen: Man sieht, wie viel jeder eingezahlt und ausgegeben hat.';

  @override
  String get sharedSplitNote =>
      'Ausgaben werden gleichmäßig auf die Mitglieder aufgeteilt. Einzahlungen zählen für die Person, die sie gemacht hat.';

  @override
  String sharedMembersCount(int count) {
    return 'Mitglieder: $count';
  }

  @override
  String get sharedBadge => 'Gemeinsam';

  @override
  String get yesterday => 'Gestern';

  @override
  String get safeToday => 'Heute verfügbar';

  @override
  String get overToday => 'Heute über dem Budget';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay pro Tag · noch $left diesen Monat';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Monatsbudget um $amount überschritten';
  }

  @override
  String get setBudget => 'Monatsbudget festlegen';

  @override
  String get monthlyBudget => 'Monatsbudget';

  @override
  String get budgetNote =>
      'Wie viel Sie im Monat ausgeben möchten. Azix verteilt den Rest auf die verbleibenden Tage und zeigt, wie viel Sie heute ausgeben können, in der App und im Widget.';

  @override
  String budgetSuggestion(String amount) {
    return 'Sie geben meist etwa $amount im Monat aus';
  }

  @override
  String get removeBudget => 'Budget entfernen';

  @override
  String get budgetOff => 'Nicht festgelegt';
}
