// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Saldo łączne';

  @override
  String monthSummary(String income, String expense) {
    return 'W tym miesiącu: $income  ·  $expense';
  }

  @override
  String get income => 'Przychód';

  @override
  String get expense => 'Wydatek';

  @override
  String get history => 'Historia';

  @override
  String get noTransactions => 'Brak transakcji';

  @override
  String get noCategory => 'Bez kategorii';

  @override
  String get category => 'Kategoria';

  @override
  String get choose => 'Wybierz';

  @override
  String get account => 'Konto';

  @override
  String get accounts => 'Konta';

  @override
  String get noteHint => 'Notatka (opcjonalnie)';

  @override
  String get save => 'Zapisz';

  @override
  String get cancel => 'Anuluj';

  @override
  String get delete => 'Usuń';

  @override
  String get newAccount => 'Nowe konto';

  @override
  String get accountNameHint => 'Nazwa';

  @override
  String get initialBalanceHint => 'Saldo początkowe (0)';

  @override
  String get includeInTotal => 'Wliczaj do salda łącznego';

  @override
  String get excludedFromTotal => 'Niewliczane do salda';

  @override
  String get addAccount => 'Konto';

  @override
  String get deleteAccountTitle => 'Usunąć konto?';

  @override
  String get deleteAccountBody =>
      'Wszystkie transakcje tego konta również zostaną usunięte.';

  @override
  String get accountTypeCard => 'Karta';

  @override
  String get accountTypeCash => 'Gotówka';

  @override
  String get accountTypeInvestment => 'Inwestycje';

  @override
  String get accountTypeOther => 'Inne';

  @override
  String get settings => 'Ustawienia';

  @override
  String get currency => 'Waluta';

  @override
  String get currencyNote =>
      'Saldo łączne i sumy miesięczne są pokazywane w tej walucie. Konta w innych walutach są przeliczane po kursie Narodowego Banku Ukrainy.';

  @override
  String get mainCurrency => 'Waluta główna';

  @override
  String ratesUpdated(String date) {
    return 'Kursy z $date';
  }

  @override
  String get ratesNotLoaded =>
      'Kursy walut nie zostały jeszcze pobrane – potrzebny jest internet.';

  @override
  String missingRate(String currencies) {
    return 'Niewliczone, brak jeszcze kursu: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count płatności z Wallet do przypisania',
      many: '$count płatności z Wallet do przypisania',
      few: '$count płatności z Wallet do przypisania',
      one: '1 płatność z Wallet do przypisania',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Nowe z Wallet';

  @override
  String get unknownMerchant => 'Płatność';

  @override
  String importAmountUnreadable(String raw) {
    return 'Nie udało się odczytać kwoty „$raw” – wpisz ją.';
  }

  @override
  String get rememberChoice => 'Następnym razem przypisz automatycznie';

  @override
  String get discard => 'Odrzuć';

  @override
  String get categories => 'Kategorie';

  @override
  String get newCategory => 'Nowa kategoria';

  @override
  String get group => 'Grupa';

  @override
  String get noGroup => 'Bez grupy';

  @override
  String get newGroup => 'Nowa grupa';

  @override
  String get color => 'Kolor';

  @override
  String colorFromGroup(String group) {
    return 'Kolor pochodzi z grupy $group';
  }

  @override
  String get deleteCategoryTitle => 'Usunąć kategorię?';

  @override
  String get deleteCategoryBody => 'Jej transakcje zostaną, ale bez kategorii.';

  @override
  String get deleteGroupTitle => 'Usunąć grupę?';

  @override
  String get deleteGroupBody =>
      'Jej kategorie zostaną i odzyskają własne kolory.';

  @override
  String get emptyGroup => 'Brak kategorii';

  @override
  String get addCategory => 'Kategoria';

  @override
  String get addGroup => 'Grupa';

  @override
  String get groupLiving => 'Dom i opłaty';

  @override
  String get groupLife => 'Styl życia';

  @override
  String get catFood => 'Jedzenie';

  @override
  String get catHome => 'Dom';

  @override
  String get catTransport => 'Transport';

  @override
  String get catFun => 'Rozrywka';

  @override
  String get catHealth => 'Zdrowie';

  @override
  String get catOther => 'Inne';

  @override
  String get catSalary => 'Wynagrodzenie';

  @override
  String get catOtherIncome => 'Inne';

  @override
  String get statistics => 'Statystyki';

  @override
  String get month => 'Miesiąc';

  @override
  String get year => 'Rok';

  @override
  String get net => 'Bilans';

  @override
  String get expensesByCategory => 'Wydatki według kategorii';

  @override
  String get noTransactionsDay => 'Brak transakcji tego dnia';

  @override
  String get noTransactionsPeriod => 'Brak transakcji w tym okresie';

  @override
  String get statsCountedNote =>
      'Liczą się tylko konta wliczane do salda łącznego.';

  @override
  String get language => 'Język';

  @override
  String get languageSystem => 'Jak w telefonie';

  @override
  String get theme => 'Motyw';

  @override
  String get themeSystem => 'Jak w telefonie';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle => 'Automatycznie dodawaj płatności kartą';

  @override
  String get walletIntro =>
      'iPhone może przesyłać do aplikacji każdą płatność Apple Pay. Ustawia się to raz w aplikacji Skróty – zajmuje około minuty.';

  @override
  String get walletAddShortcut => 'Dodaj skrót';

  @override
  String get walletOpenShortcuts => 'Otwórz Skróty';

  @override
  String get walletStep1 =>
      'Otwórz Skróty → karta „Automatyzacja” → stuknij „+”.';

  @override
  String get walletStep2 => 'Wybierz „Transakcja” (Wallet).';

  @override
  String get walletStep3 =>
      'Zaznacz swoje karty, zostaw wszystkie kategorie, wybierz „Uruchom natychmiast”, a potem „Dalej”.';

  @override
  String get walletStep4Action =>
      'Stuknij „Nowa pusta automatyzacja” → „Dodaj czynność”, wyszukaj „Azix” i wybierz „Dodaj płatność z Wallet”.';

  @override
  String get walletStep5Action =>
      'Nie wpisuj pól ręcznie: stuknij pole → „Wybierz zmienną” → u góry „Receive transaction as input”. Następnie stuknij niebieską etykietę „Dane wejściowe skrótu” w polu i wybierz: Kwota → Kwota, Sprzedawca → Sprzedawca, Karta → Karta lub bilet.';

  @override
  String get walletStep4Shortcut =>
      'Wybierz „Uruchom skrót” → „Azix” i przekaż mu dane wejściowe skrótu.';

  @override
  String get walletStep6 => 'Stuknij znacznik w prawym górnym rogu.';

  @override
  String get walletCheck =>
      'Sprawdzenie: zapłać raz przez Apple Pay – płatność pojawi się na ekranie głównym. Płatności z zapamiętanych kart i sklepów są przypisywane automatycznie.';

  @override
  String get walletNote => 'iOS 17 lub nowszy. Aplikacja nie musi być otwarta.';

  @override
  String get day => 'Dzień';

  @override
  String get today => 'Dziś';

  @override
  String get previous => 'Poprzedni';

  @override
  String get next => 'Następny';

  @override
  String get importBackup => 'Import danych';

  @override
  String get importBackupSubtitle =>
      'Historia z innej aplikacji finansowej lub z banku';

  @override
  String get importReading => 'Czytam plik…';

  @override
  String get importFailed => 'Nie znaleziono transakcji w tym pliku.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return 'Konta: $accounts, kategorie: $categories, transakcje: $transactions, przelewy: $transfers. Okres: $from – $to.';
  }

  @override
  String get importReplace => 'Zastąp moje dane';

  @override
  String importReplaceNote(String currency) {
    return 'Usuwa obecne konta, kategorie i historię w aplikacji, a walutą główną staje się $currency, jak w kopii zapasowej.';
  }

  @override
  String get importAdd => 'Dodaj do moich danych';

  @override
  String get importAddNote =>
      'To, co masz, zostaje. Ponowny import tego samego pliku zaktualizuje wpisy zamiast je dublować.';

  @override
  String importDone(int count) {
    return 'Zaimportowano wpisów: $count';
  }

  @override
  String get transfer => 'Przelew';

  @override
  String get fromAccount => 'Z konta';

  @override
  String get toAccount => 'Na konto';

  @override
  String get received => 'Wpłynęło';

  @override
  String get transferBetweenAccounts => 'Przelew między kontami';

  @override
  String get transactionDate => 'Data';

  @override
  String get merchant => 'Sklep';

  @override
  String get source => 'Dodano';

  @override
  String get sourceManual => 'Ręcznie';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Zaimportowano';

  @override
  String get deleteTransactionTitle => 'Usunąć transakcję?';

  @override
  String get deleteTransferBody => 'Obie strony przelewu zostaną usunięte.';

  @override
  String get noRateToMove => 'Brak kursu, by przeliczyć na walutę tego konta.';

  @override
  String get merchants => 'Sklepy';

  @override
  String get merchantsSubtitle =>
      'Do jakiej kategorii trafiają płatności z każdego sklepu';

  @override
  String get noMerchants =>
      'Brak sklepów. Sklep pojawi się tutaj, gdy przypiszesz płatność z Apple Wallet z włączoną opcją „Następnym razem przypisz automatycznie”.';

  @override
  String get forgetMerchant => 'Zapomnij ten sklep';

  @override
  String get forgetMerchantNote =>
      'Przy następnej płatności z niego aplikacja zapyta ponownie.';

  @override
  String get appearance => 'Wygląd';

  @override
  String get importReplaceNoteKeep =>
      'Usuwa obecne konta, kategorie i historię w aplikacji.';

  @override
  String importNewAccount(String name) {
    return 'Nowe konto „$name”';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Pominięto przelewy między kontami: $count.';
  }

  @override
  String get aboutDeveloper => 'Twórca';

  @override
  String get aboutTagline => 'Tworzymy aplikacje, które łączą ludzi';

  @override
  String get aboutText =>
      'Małe studio tworzące aplikacje społecznościowe, gry i narzędzia dbające o prywatność na iPhone’a, Androida i Maca.';

  @override
  String get exportData => 'Eksport danych';

  @override
  String get exportDataSubtitle =>
      'Zapisz wszystko w pliku, aby później przywrócić';

  @override
  String get exportDone =>
      'Zapisano. Aby przywrócić, otwórz „Import danych” i wybierz ten plik.';

  @override
  String get exportFailed => 'Nie udało się zapisać pliku.';

  @override
  String get sharedWallet => 'Wspólny portfel';

  @override
  String get newSharedWallet => 'Nowy wspólny portfel';

  @override
  String get sharedWalletIntro =>
      'Jedno saldo z innymi osobami: każdy dodaje swoje wpłaty i wydatki, a wszyscy je widzą. Przechowywany w iCloud, zaproszenie przez link.';

  @override
  String get sharedWalletNameHint => 'Nazwa, np. Rodzina';

  @override
  String get yourName => 'Twoje imię';

  @override
  String get yourNameNote => 'Pod tym imieniem widzą cię inni członkowie.';

  @override
  String get create => 'Utwórz';

  @override
  String get invite => 'Zaproś';

  @override
  String inviteMessage(String name) {
    return 'Dołącz do wspólnego portfela „$name” w Azix:';
  }

  @override
  String get members => 'Członkowie';

  @override
  String youSuffix(String name) {
    return '$name (ty)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Wpłacono $deposited · udział w wydatkach $share';
  }

  @override
  String get debts => 'Kto komu jest winien';

  @override
  String get allSettled => 'Wszyscy są rozliczeni';

  @override
  String get settleUp => 'Rozliczone';

  @override
  String get settleUpTitle => 'Oznaczyć jako rozliczone?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from przekazuje $to $amount bezpośrednio, poza portfelem.';
  }

  @override
  String get settlements => 'Rozliczone bezpośrednio';

  @override
  String get topUp => 'Wpłać';

  @override
  String get addedBy => 'Dodał(a)';

  @override
  String get leaveWallet => 'Opuść portfel';

  @override
  String get leaveWalletBody =>
      'Portfel zniknie z tego telefonu. Pozostali członkowie go zachowają.';

  @override
  String get deleteWalletForAll => 'Usuń dla wszystkich';

  @override
  String get deleteSharedWalletBody =>
      'Portfel i wszystkie jego operacje zostaną usunięte u wszystkich członków.';

  @override
  String get rename => 'Zmień nazwę';

  @override
  String get noICloud =>
      'Zaloguj się do iCloud w Ustawieniach iPhone’a, aby korzystać ze wspólnych portfeli.';

  @override
  String get cloudOffline =>
      'Brak połączenia z iCloud. Zmiany zostaną wysłane, gdy będziesz online.';

  @override
  String get cloudFailed =>
      'Nie udało się połączyć z iCloud. Spróbuj ponownie.';

  @override
  String get joinFailed => 'Nie udało się dołączyć do wspólnego portfela.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Wpłacono $toppedUp · wydano $spent';
  }

  @override
  String get sharedPotNote =>
      'Pieniądze w portfelu są wspólne: widać, ile każdy wpłacił i wydał.';

  @override
  String get sharedSplitNote =>
      'Wydatki są dzielone po równo między członków. Wpłaty liczą się dla osoby, która je zrobiła.';

  @override
  String sharedMembersCount(int count) {
    return 'Członkowie: $count';
  }

  @override
  String get sharedBadge => 'Wspólny';

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get safeToday => 'Możesz dziś wydać';

  @override
  String get overToday => 'Dziś ponad budżet';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay dziennie · zostało $left w tym miesiącu';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Budżet miesiąca przekroczony o $amount';
  }

  @override
  String get setBudget => 'Ustaw budżet miesięczny';

  @override
  String get monthlyBudget => 'Budżet miesięczny';

  @override
  String get budgetNote =>
      'Ile planujesz wydać w miesiącu. Azix dzieli resztę na pozostałe dni i pokazuje, ile możesz wydać dziś, w aplikacji i w widżecie.';

  @override
  String budgetSuggestion(String amount) {
    return 'Zwykle wydajesz około $amount miesięcznie';
  }

  @override
  String get removeBudget => 'Usuń budżet';

  @override
  String get budgetOff => 'Nie ustawiono';
}
