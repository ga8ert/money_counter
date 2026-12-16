// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Saldo totale';

  @override
  String monthSummary(String income, String expense) {
    return 'Questo mese: $income  ·  $expense';
  }

  @override
  String get income => 'Entrata';

  @override
  String get expense => 'Spesa';

  @override
  String get history => 'Cronologia';

  @override
  String get noTransactions => 'Ancora nessun movimento';

  @override
  String get noCategory => 'Senza categoria';

  @override
  String get category => 'Categoria';

  @override
  String get choose => 'Scegli';

  @override
  String get account => 'Conto';

  @override
  String get accounts => 'Conti';

  @override
  String get noteHint => 'Nota (facoltativa)';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get newAccount => 'Nuovo conto';

  @override
  String get accountNameHint => 'Nome';

  @override
  String get initialBalanceHint => 'Saldo iniziale (0)';

  @override
  String get includeInTotal => 'Includi nel saldo totale';

  @override
  String get excludedFromTotal => 'Escluso dal totale';

  @override
  String get addAccount => 'Conto';

  @override
  String get deleteAccountTitle => 'Eliminare il conto?';

  @override
  String get deleteAccountBody =>
      'Verranno eliminati anche tutti i movimenti di questo conto.';

  @override
  String get accountTypeCard => 'Carta';

  @override
  String get accountTypeCash => 'Contanti';

  @override
  String get accountTypeInvestment => 'Investimenti';

  @override
  String get accountTypeOther => 'Altro';

  @override
  String get settings => 'Impostazioni';

  @override
  String get currency => 'Valuta';

  @override
  String get currencyNote =>
      'Il saldo totale e i totali del mese sono mostrati in questa valuta. I conti in altre valute sono convertiti al cambio della Banca nazionale dell’Ucraina.';

  @override
  String get mainCurrency => 'Valuta principale';

  @override
  String ratesUpdated(String date) {
    return 'Cambi al $date';
  }

  @override
  String get ratesNotLoaded =>
      'Cambi non ancora caricati: serve una connessione a internet.';

  @override
  String missingRate(String currencies) {
    return 'Non conteggiati, manca ancora il cambio: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagamenti Wallet da smistare',
      one: '1 pagamento Wallet da smistare',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Nuovi da Wallet';

  @override
  String get unknownMerchant => 'Pagamento';

  @override
  String importAmountUnreadable(String raw) {
    return 'Impossibile leggere l’importo “$raw”: inseriscilo tu.';
  }

  @override
  String get rememberChoice => 'Smista in automatico la prossima volta';

  @override
  String get discard => 'Scarta';

  @override
  String get categories => 'Categorie';

  @override
  String get newCategory => 'Nuova categoria';

  @override
  String get group => 'Gruppo';

  @override
  String get noGroup => 'Senza gruppo';

  @override
  String get newGroup => 'Nuovo gruppo';

  @override
  String get color => 'Colore';

  @override
  String colorFromGroup(String group) {
    return 'Il colore viene dal gruppo $group';
  }

  @override
  String get deleteCategoryTitle => 'Eliminare la categoria?';

  @override
  String get deleteCategoryBody =>
      'I suoi movimenti restano, ma senza categoria.';

  @override
  String get deleteGroupTitle => 'Eliminare il gruppo?';

  @override
  String get deleteGroupBody =>
      'Le sue categorie restano e riprendono i propri colori.';

  @override
  String get emptyGroup => 'Ancora nessuna categoria';

  @override
  String get addCategory => 'Categoria';

  @override
  String get addGroup => 'Gruppo';

  @override
  String get groupLiving => 'Casa e spese fisse';

  @override
  String get groupLife => 'Tempo libero';

  @override
  String get catFood => 'Alimentari';

  @override
  String get catHome => 'Casa';

  @override
  String get catTransport => 'Trasporti';

  @override
  String get catFun => 'Svago';

  @override
  String get catHealth => 'Salute';

  @override
  String get catOther => 'Altro';

  @override
  String get catSalary => 'Stipendio';

  @override
  String get catOtherIncome => 'Altro';

  @override
  String get statistics => 'Statistiche';

  @override
  String get month => 'Mese';

  @override
  String get year => 'Anno';

  @override
  String get net => 'Netto';

  @override
  String get expensesByCategory => 'Spese per categoria';

  @override
  String get noTransactionsDay => 'Nessun movimento in questo giorno';

  @override
  String get noTransactionsPeriod => 'Nessun movimento in questo periodo';

  @override
  String get statsCountedNote =>
      'Contano solo i conti inclusi nel saldo totale.';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Come sul telefono';

  @override
  String get theme => 'Tema';

  @override
  String get themeSystem => 'Come sul telefono';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle =>
      'Aggiungi in automatico i pagamenti con carta';

  @override
  String get walletIntro =>
      'L’iPhone può inviare all’app ogni pagamento Apple Pay. Si configura una sola volta nell’app Comandi, in circa un minuto.';

  @override
  String get walletAddShortcut => 'Aggiungi il comando';

  @override
  String get walletOpenShortcuts => 'Apri Comandi';

  @override
  String get walletStep1 =>
      'Apri Comandi → pannello “Automazione” → tocca “+”.';

  @override
  String get walletStep2 => 'Scegli “Transazione” (Wallet).';

  @override
  String get walletStep3 =>
      'Seleziona le tue carte, lascia attive tutte le categorie, scegli “Esegui immediatamente” e poi “Avanti”.';

  @override
  String get walletStep4Action =>
      'Tocca “Nuova automazione vuota” → “Aggiungi azione”, cerca “Azix” e scegli “Aggiungi pagamento Wallet”.';

  @override
  String get walletStep5Action =>
      'Non scrivere nei campi: tocca il campo → “Seleziona variabile” → in alto “Receive transaction as input”. Poi tocca l’etichetta blu “Input comando” comparsa nel campo e scegli: Importo → Importo, Esercente → Esercente, Carta → Carta o pass.';

  @override
  String get walletStep4Shortcut =>
      'Scegli “Esegui comando” → “Azix” e passagli l’input del comando.';

  @override
  String get walletStep6 => 'Tocca la spunta in alto a destra.';

  @override
  String get walletCheck =>
      'Prova: paga una volta con Apple Pay, il pagamento compare nella schermata principale. I pagamenti da carte e negozi memorizzati vengono smistati in automatico.';

  @override
  String get walletNote =>
      'iOS 17 o successivo. Non serve che l’app sia aperta.';

  @override
  String get day => 'Giorno';

  @override
  String get today => 'Oggi';

  @override
  String get previous => 'Precedente';

  @override
  String get next => 'Successivo';

  @override
  String get importBackup => 'Importa dati';

  @override
  String get importBackupSubtitle =>
      'Cronologia da un’altra app di finanze o dalla tua banca';

  @override
  String get importReading => 'Lettura del file…';

  @override
  String get importFailed => 'Nessun movimento trovato in questo file.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return '$accounts conti, $categories categorie, $transactions movimenti e $transfers trasferimenti dal $from al $to.';
  }

  @override
  String get importReplace => 'Sostituisci i miei dati';

  @override
  String importReplaceNote(String currency) {
    return 'Elimina i conti, le categorie e la cronologia attuali dell’app e rende $currency la valuta principale, come nel backup.';
  }

  @override
  String get importAdd => 'Aggiungi ai miei dati';

  @override
  String get importAddNote =>
      'Quello che hai resta. Importando di nuovo lo stesso file, i movimenti vengono aggiornati, non duplicati.';

  @override
  String importDone(int count) {
    return 'Movimenti importati: $count';
  }

  @override
  String get transfer => 'Trasferimento';

  @override
  String get fromAccount => 'Dal conto';

  @override
  String get toAccount => 'Al conto';

  @override
  String get received => 'Accreditato';

  @override
  String get transferBetweenAccounts => 'Trasferimento tra conti';

  @override
  String get transactionDate => 'Data';

  @override
  String get merchant => 'Esercente';

  @override
  String get source => 'Aggiunto';

  @override
  String get sourceManual => 'A mano';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Importato';

  @override
  String get deleteTransactionTitle => 'Eliminare il movimento?';

  @override
  String get deleteTransferBody =>
      'Verranno eliminati entrambi i lati del trasferimento.';

  @override
  String get noRateToMove =>
      'Manca il cambio per convertire nella valuta di questo conto.';

  @override
  String get merchants => 'Negozi';

  @override
  String get merchantsSubtitle =>
      'In quale categoria vanno i pagamenti di ogni negozio';

  @override
  String get noMerchants =>
      'Ancora nessun negozio. Un negozio compare qui quando smisti un pagamento Apple Wallet con “Smista in automatico la prossima volta” attivo.';

  @override
  String get forgetMerchant => 'Dimentica questo negozio';

  @override
  String get forgetMerchantNote =>
      'Al prossimo pagamento da lì verrà chiesto di nuovo.';

  @override
  String get appearance => 'Aspetto';

  @override
  String get importReplaceNoteKeep =>
      'Elimina i conti, le categorie e la cronologia attuali dell’app.';

  @override
  String importNewAccount(String name) {
    return 'Nuovo conto “$name”';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Trasferimenti tra conti esclusi: $count.';
  }

  @override
  String get aboutDeveloper => 'Sviluppatore';

  @override
  String get aboutTagline => 'Creiamo app che uniscono le persone';

  @override
  String get aboutText =>
      'Un piccolo studio che crea app social, giochi e utility rispettose della privacy per iPhone, Android e Mac.';

  @override
  String get exportData => 'Esporta dati';

  @override
  String get exportDataSubtitle =>
      'Salva tutto in un file per ripristinarlo in seguito';

  @override
  String get exportDone =>
      'Salvato. Per ripristinare, apri “Importa dati” e scegli questo file.';

  @override
  String get exportFailed => 'Impossibile salvare il file.';

  @override
  String get sharedWallet => 'Cassa comune';

  @override
  String get newSharedWallet => 'Nuova cassa comune';

  @override
  String get sharedWalletIntro =>
      'Un saldo condiviso con altre persone: ognuno aggiunge i propri versamenti e le proprie spese, e tutti li vedono. Salvata in iCloud, si invita con un link.';

  @override
  String get sharedWalletNameHint => 'Nome, es. Famiglia';

  @override
  String get yourName => 'Il tuo nome';

  @override
  String get yourNameNote => 'Gli altri membri ti vedono con questo nome.';

  @override
  String get create => 'Crea';

  @override
  String get invite => 'Invita';

  @override
  String inviteMessage(String name) {
    return 'Unisciti alla cassa comune «$name» su Azix:';
  }

  @override
  String get members => 'Membri';

  @override
  String youSuffix(String name) {
    return '$name (tu)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Versato $deposited · quota spese $share';
  }

  @override
  String get debts => 'Chi deve a chi';

  @override
  String get allSettled => 'Tutti in pari';

  @override
  String get settleUp => 'Saldato';

  @override
  String get settleUpTitle => 'Segnare come saldato?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from dà $amount a $to direttamente, fuori dalla cassa.';
  }

  @override
  String get settlements => 'Saldato direttamente';

  @override
  String get topUp => 'Versa';

  @override
  String get addedBy => 'Aggiunto da';

  @override
  String get leaveWallet => 'Esci dalla cassa';

  @override
  String get leaveWalletBody =>
      'La cassa scompare da questo telefono. Gli altri membri la mantengono.';

  @override
  String get deleteWalletForAll => 'Elimina per tutti';

  @override
  String get deleteSharedWalletBody =>
      'La cassa e tutte le sue operazioni verranno eliminate per tutti i membri.';

  @override
  String get rename => 'Rinomina';

  @override
  String get noICloud =>
      'Accedi a iCloud nelle Impostazioni dell’iPhone per usare le casse comuni.';

  @override
  String get cloudOffline =>
      'Nessuna connessione a iCloud. Le modifiche saranno inviate appena sarai online.';

  @override
  String get cloudFailed => 'Impossibile raggiungere iCloud. Riprova.';

  @override
  String get joinFailed => 'Impossibile unirsi al portafoglio condiviso.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Versato $toppedUp · speso $spent';
  }

  @override
  String get sharedPotNote =>
      'I soldi nel portafoglio sono comuni: si vede quanto ognuno ha versato e speso.';

  @override
  String get sharedSplitNote =>
      'Le spese sono divise in parti uguali tra i membri. I versamenti contano per chi li ha fatti.';

  @override
  String sharedMembersCount(int count) {
    return 'Membri: $count';
  }

  @override
  String get sharedBadge => 'Comune';

  @override
  String get yesterday => 'Ieri';

  @override
  String get safeToday => 'Spendibile oggi';

  @override
  String get overToday => 'Oggi oltre il budget';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay al giorno · restano $left questo mese';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Budget del mese superato di $amount';
  }

  @override
  String get setBudget => 'Imposta un budget mensile';

  @override
  String get monthlyBudget => 'Budget mensile';

  @override
  String get budgetNote =>
      'Quanto prevedi di spendere in un mese. Azix divide il resto sui giorni rimasti e mostra quanto puoi spendere oggi, nell’app e nel widget.';

  @override
  String budgetSuggestion(String amount) {
    return 'Di solito spendi circa $amount al mese';
  }

  @override
  String get removeBudget => 'Rimuovi budget';

  @override
  String get budgetOff => 'Non impostato';
}
