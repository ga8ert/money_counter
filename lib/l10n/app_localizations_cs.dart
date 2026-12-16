// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Celkový zůstatek';

  @override
  String monthSummary(String income, String expense) {
    return 'Tento měsíc: $income  ·  $expense';
  }

  @override
  String get income => 'Příjem';

  @override
  String get expense => 'Výdaj';

  @override
  String get history => 'Historie';

  @override
  String get noTransactions => 'Zatím žádné transakce';

  @override
  String get noCategory => 'Bez kategorie';

  @override
  String get category => 'Kategorie';

  @override
  String get choose => 'Vybrat';

  @override
  String get account => 'Účet';

  @override
  String get accounts => 'Účty';

  @override
  String get noteHint => 'Poznámka (nepovinné)';

  @override
  String get save => 'Uložit';

  @override
  String get cancel => 'Zrušit';

  @override
  String get delete => 'Smazat';

  @override
  String get newAccount => 'Nový účet';

  @override
  String get accountNameHint => 'Název';

  @override
  String get initialBalanceHint => 'Počáteční zůstatek (0)';

  @override
  String get includeInTotal => 'Započítat do celkového zůstatku';

  @override
  String get excludedFromTotal => 'Nezapočítává se do celku';

  @override
  String get addAccount => 'Účet';

  @override
  String get deleteAccountTitle => 'Smazat účet?';

  @override
  String get deleteAccountBody => 'Smažou se i všechny transakce tohoto účtu.';

  @override
  String get accountTypeCard => 'Karta';

  @override
  String get accountTypeCash => 'Hotovost';

  @override
  String get accountTypeInvestment => 'Investice';

  @override
  String get accountTypeOther => 'Jiné';

  @override
  String get settings => 'Nastavení';

  @override
  String get currency => 'Měna';

  @override
  String get currencyNote =>
      'Celkový zůstatek a měsíční součty se zobrazují v této měně. Účty v jiných měnách se přepočítávají kurzem Národní banky Ukrajiny.';

  @override
  String get mainCurrency => 'Hlavní měna';

  @override
  String ratesUpdated(String date) {
    return 'Kurzy k $date';
  }

  @override
  String get ratesNotLoaded =>
      'Kurzy zatím nejsou načtené – je potřeba připojení k internetu.';

  @override
  String missingRate(String currencies) {
    return 'Nezapočítáno, zatím chybí kurz: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count plateb z Wallet k roztřídění',
      many: '$count platby z Wallet k roztřídění',
      few: '$count platby z Wallet k roztřídění',
      one: '1 platba z Wallet k roztřídění',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Nové z Wallet';

  @override
  String get unknownMerchant => 'Platba';

  @override
  String importAmountUnreadable(String raw) {
    return 'Částku „$raw“ se nepodařilo přečíst – zadejte ji.';
  }

  @override
  String get rememberChoice => 'Příště roztřídit automaticky';

  @override
  String get discard => 'Zahodit';

  @override
  String get categories => 'Kategorie';

  @override
  String get newCategory => 'Nová kategorie';

  @override
  String get group => 'Skupina';

  @override
  String get noGroup => 'Bez skupiny';

  @override
  String get newGroup => 'Nová skupina';

  @override
  String get color => 'Barva';

  @override
  String colorFromGroup(String group) {
    return 'Barva je podle skupiny $group';
  }

  @override
  String get deleteCategoryTitle => 'Smazat kategorii?';

  @override
  String get deleteCategoryBody =>
      'Její transakce zůstanou, ale bez kategorie.';

  @override
  String get deleteGroupTitle => 'Smazat skupinu?';

  @override
  String get deleteGroupBody =>
      'Její kategorie zůstanou a dostanou zpět vlastní barvy.';

  @override
  String get emptyGroup => 'Zatím žádné kategorie';

  @override
  String get addCategory => 'Kategorie';

  @override
  String get addGroup => 'Skupina';

  @override
  String get groupLiving => 'Domácnost';

  @override
  String get groupLife => 'Volný čas';

  @override
  String get catFood => 'Jídlo';

  @override
  String get catHome => 'Bydlení';

  @override
  String get catTransport => 'Doprava';

  @override
  String get catFun => 'Zábava';

  @override
  String get catHealth => 'Zdraví';

  @override
  String get catOther => 'Ostatní';

  @override
  String get catSalary => 'Mzda';

  @override
  String get catOtherIncome => 'Ostatní';

  @override
  String get statistics => 'Statistiky';

  @override
  String get month => 'Měsíc';

  @override
  String get year => 'Rok';

  @override
  String get net => 'Bilance';

  @override
  String get expensesByCategory => 'Výdaje podle kategorií';

  @override
  String get noTransactionsDay => 'Tento den žádné transakce';

  @override
  String get noTransactionsPeriod => 'V tomto období žádné transakce';

  @override
  String get statsCountedNote =>
      'Počítají se jen účty zahrnuté do celkového zůstatku.';

  @override
  String get language => 'Jazyk';

  @override
  String get languageSystem => 'Jako v telefonu';

  @override
  String get theme => 'Motiv';

  @override
  String get themeSystem => 'Jako v telefonu';

  @override
  String get themeLight => 'Světlý';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle => 'Automaticky přidávat platby kartou';

  @override
  String get walletIntro =>
      'iPhone může do aplikace posílat každou platbu Apple Pay. Nastavuje se to jednou v aplikaci Zkratky – zabere to asi minutu.';

  @override
  String get walletAddShortcut => 'Přidat zkratku';

  @override
  String get walletOpenShortcuts => 'Otevřít Zkratky';

  @override
  String get walletStep1 =>
      'Otevřete Zkratky → panel „Automatizace“ → klepněte na „+“.';

  @override
  String get walletStep2 => 'Vyberte „Transakce“ (Wallet).';

  @override
  String get walletStep3 =>
      'Vyberte své karty, nechte zapnuté všechny kategorie, zvolte „Spustit okamžitě“ a pak „Další“.';

  @override
  String get walletStep4Action =>
      'Klepněte na „Nová prázdná automatizace“ → „Přidat akci“, vyhledejte „Azix“ a vyberte „Přidat platbu z Wallet“.';

  @override
  String get walletStep5Action =>
      'Pole nevypisujte: klepněte na pole → „Vybrat proměnnou“ → nahoře „Receive transaction as input“. Pak klepněte na modrý štítek „Vstup zkratky“ v poli a vyberte: Částka → Částka, Obchodník → Obchodník, Karta → Karta nebo pas.';

  @override
  String get walletStep4Shortcut =>
      'Vyberte „Spustit zkratku“ → „Azix“ a předejte jí vstup zkratky.';

  @override
  String get walletStep6 => 'Klepněte na zaškrtnutí vpravo nahoře.';

  @override
  String get walletCheck =>
      'Kontrola: zaplaťte jednou přes Apple Pay – platba se objeví na hlavní obrazovce. Platby ze zapamatovaných karet a obchodů se třídí automaticky.';

  @override
  String get walletNote => 'iOS 17 nebo novější. Aplikace nemusí být otevřená.';

  @override
  String get day => 'Den';

  @override
  String get today => 'Dnes';

  @override
  String get previous => 'Předchozí';

  @override
  String get next => 'Další';

  @override
  String get importBackup => 'Import dat';

  @override
  String get importBackupSubtitle =>
      'Historie z jiné finanční aplikace nebo z banky';

  @override
  String get importReading => 'Čtu soubor…';

  @override
  String get importFailed => 'V tomto souboru se nenašly žádné transakce.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return 'Účty: $accounts, kategorie: $categories, transakce: $transactions, převody: $transfers. Období: $from – $to.';
  }

  @override
  String get importReplace => 'Nahradit moje data';

  @override
  String importReplaceNote(String currency) {
    return 'Smaže současné účty, kategorie a historii v aplikaci a hlavní měnou se stane $currency, jako v záloze.';
  }

  @override
  String get importAdd => 'Přidat k mým datům';

  @override
  String get importAddNote =>
      'Stávající data zůstanou. Opakovaný import téhož souboru záznamy aktualizuje, nezdvojí je.';

  @override
  String importDone(int count) {
    return 'Importováno záznamů: $count';
  }

  @override
  String get transfer => 'Převod';

  @override
  String get fromAccount => 'Z účtu';

  @override
  String get toAccount => 'Na účet';

  @override
  String get received => 'Připsáno';

  @override
  String get transferBetweenAccounts => 'Převod mezi účty';

  @override
  String get transactionDate => 'Datum';

  @override
  String get merchant => 'Obchod';

  @override
  String get source => 'Přidáno';

  @override
  String get sourceManual => 'Ručně';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Importováno';

  @override
  String get deleteTransactionTitle => 'Smazat transakci?';

  @override
  String get deleteTransferBody => 'Smažou se obě strany převodu.';

  @override
  String get noRateToMove => 'Chybí kurz pro přepočet do měny tohoto účtu.';

  @override
  String get merchants => 'Obchody';

  @override
  String get merchantsSubtitle =>
      'Do které kategorie jdou platby z jednotlivých obchodů';

  @override
  String get noMerchants =>
      'Zatím žádné obchody. Obchod se tu objeví, když roztřídíte platbu z Apple Wallet se zapnutým „Příště roztřídit automaticky“.';

  @override
  String get forgetMerchant => 'Zapomenout obchod';

  @override
  String get forgetMerchantNote =>
      'U další platby odtud se aplikace znovu zeptá.';

  @override
  String get appearance => 'Vzhled';

  @override
  String get importReplaceNoteKeep =>
      'Smaže současné účty, kategorie a historii v aplikaci.';

  @override
  String importNewAccount(String name) {
    return 'Nový účet „$name“';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Převody mezi účty vynechány: $count.';
  }

  @override
  String get aboutDeveloper => 'Vývojář';

  @override
  String get aboutTagline => 'Tvoříme aplikace, které spojují lidi';

  @override
  String get aboutText =>
      'Malé studio, které vytváří sociální aplikace, hry a nástroje šetrné k soukromí pro iPhone, Android a Mac.';

  @override
  String get exportData => 'Export dat';

  @override
  String get exportDataSubtitle =>
      'Uložit vše do souboru pro pozdější obnovení';

  @override
  String get exportDone =>
      'Uloženo. Pro obnovení otevřete „Import dat“ a vyberte tento soubor.';

  @override
  String get exportFailed => 'Soubor se nepodařilo uložit.';

  @override
  String get sharedWallet => 'Společná peněženka';

  @override
  String get newSharedWallet => 'Nová společná peněženka';

  @override
  String get sharedWalletIntro =>
      'Jeden zůstatek s dalšími lidmi: každý přidává své vklady a výdaje a všichni je vidí. Uloženo v iCloudu, pozvánka odkazem.';

  @override
  String get sharedWalletNameHint => 'Název, např. Rodina';

  @override
  String get yourName => 'Vaše jméno';

  @override
  String get yourNameNote => 'Ostatní členové vás vidí pod tímto jménem.';

  @override
  String get create => 'Vytvořit';

  @override
  String get invite => 'Pozvat';

  @override
  String inviteMessage(String name) {
    return 'Připojte se ke společné peněžence „$name“ v Azix:';
  }

  @override
  String get members => 'Členové';

  @override
  String youSuffix(String name) {
    return '$name (vy)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Vloženo $deposited · podíl na výdajích $share';
  }

  @override
  String get debts => 'Kdo komu dluží';

  @override
  String get allSettled => 'Všichni jsou vyrovnaní';

  @override
  String get settleUp => 'Vyrovnáno';

  @override
  String get settleUpTitle => 'Označit jako vyrovnané?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from předává $to $amount přímo, mimo peněženku.';
  }

  @override
  String get settlements => 'Vyrovnáno přímo';

  @override
  String get topUp => 'Vložit';

  @override
  String get addedBy => 'Přidal(a)';

  @override
  String get leaveWallet => 'Opustit peněženku';

  @override
  String get leaveWalletBody =>
      'Peněženka z tohoto telefonu zmizí. Ostatní členové ji zachovají.';

  @override
  String get deleteWalletForAll => 'Smazat pro všechny';

  @override
  String get deleteSharedWalletBody =>
      'Peněženka a všechny její operace budou smazány u všech členů.';

  @override
  String get rename => 'Přejmenovat';

  @override
  String get noICloud =>
      'Přihlaste se k iCloudu v Nastavení iPhonu, abyste mohli používat společné peněženky.';

  @override
  String get cloudOffline =>
      'Žádné připojení k iCloudu. Změny se odešlou, jakmile budete online.';

  @override
  String get cloudFailed => 'Nepodařilo se spojit s iCloudem. Zkuste to znovu.';

  @override
  String get joinFailed => 'Ke sdílené peněžence se nepodařilo připojit.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Vloženo $toppedUp · utraceno $spent';
  }

  @override
  String get sharedPotNote =>
      'Peníze v peněžence jsou společné: je vidět, kolik kdo vložil a utratil.';

  @override
  String get sharedSplitNote =>
      'Výdaje se dělí rovným dílem mezi členy. Vklady se počítají tomu, kdo je provedl.';

  @override
  String sharedMembersCount(int count) {
    return 'Členů: $count';
  }

  @override
  String get sharedBadge => 'Společná';

  @override
  String get yesterday => 'Včera';

  @override
  String get safeToday => 'Dnes můžete utratit';

  @override
  String get overToday => 'Dnes nad rozpočet';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay denně · zbývá $left tento měsíc';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Měsíční rozpočet překročen o $amount';
  }

  @override
  String get setBudget => 'Nastavit měsíční rozpočet';

  @override
  String get monthlyBudget => 'Měsíční rozpočet';

  @override
  String get budgetNote =>
      'Kolik plánujete za měsíc utratit. Azix rozdělí zbytek na zbývající dny a ukáže, kolik můžete utratit dnes, v aplikaci i ve widgetu.';

  @override
  String budgetSuggestion(String amount) {
    return 'Obvykle utratíte asi $amount měsíčně';
  }

  @override
  String get removeBudget => 'Odebrat rozpočet';

  @override
  String get budgetOff => 'Nenastaveno';
}
