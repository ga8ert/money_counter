// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Solde total';

  @override
  String monthSummary(String income, String expense) {
    return 'Ce mois-ci : $income  ·  $expense';
  }

  @override
  String get income => 'Revenu';

  @override
  String get expense => 'Dépense';

  @override
  String get history => 'Historique';

  @override
  String get noTransactions => 'Aucune opération pour l’instant';

  @override
  String get noCategory => 'Sans catégorie';

  @override
  String get category => 'Catégorie';

  @override
  String get choose => 'Choisir';

  @override
  String get account => 'Compte';

  @override
  String get accounts => 'Comptes';

  @override
  String get noteHint => 'Note (facultatif)';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get newAccount => 'Nouveau compte';

  @override
  String get accountNameHint => 'Nom';

  @override
  String get initialBalanceHint => 'Solde initial (0)';

  @override
  String get includeInTotal => 'Inclure dans le solde total';

  @override
  String get excludedFromTotal => 'Non inclus dans le total';

  @override
  String get addAccount => 'Compte';

  @override
  String get deleteAccountTitle => 'Supprimer le compte ?';

  @override
  String get deleteAccountBody =>
      'Toutes les opérations de ce compte seront aussi supprimées.';

  @override
  String get accountTypeCard => 'Carte';

  @override
  String get accountTypeCash => 'Espèces';

  @override
  String get accountTypeInvestment => 'Placements';

  @override
  String get accountTypeOther => 'Autre';

  @override
  String get settings => 'Réglages';

  @override
  String get currency => 'Devise';

  @override
  String get currencyNote =>
      'Le solde total et les totaux du mois sont affichés dans cette devise. Les comptes dans d’autres devises sont convertis au taux de la Banque nationale d’Ukraine.';

  @override
  String get mainCurrency => 'Devise principale';

  @override
  String ratesUpdated(String date) {
    return 'Taux du $date';
  }

  @override
  String get ratesNotLoaded =>
      'Taux de change pas encore chargés : une connexion internet est nécessaire.';

  @override
  String missingRate(String currencies) {
    return 'Non comptés, pas encore de taux : $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paiements Wallet à classer',
      one: '1 paiement Wallet à classer',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Nouveau depuis Wallet';

  @override
  String get unknownMerchant => 'Paiement';

  @override
  String importAmountUnreadable(String raw) {
    return 'Impossible de lire le montant « $raw » : saisissez-le.';
  }

  @override
  String get rememberChoice => 'Classer automatiquement la prochaine fois';

  @override
  String get discard => 'Ignorer';

  @override
  String get categories => 'Catégories';

  @override
  String get newCategory => 'Nouvelle catégorie';

  @override
  String get group => 'Groupe';

  @override
  String get noGroup => 'Sans groupe';

  @override
  String get newGroup => 'Nouveau groupe';

  @override
  String get color => 'Couleur';

  @override
  String colorFromGroup(String group) {
    return 'La couleur vient du groupe $group';
  }

  @override
  String get deleteCategoryTitle => 'Supprimer la catégorie ?';

  @override
  String get deleteCategoryBody =>
      'Ses opérations restent, mais sans catégorie.';

  @override
  String get deleteGroupTitle => 'Supprimer le groupe ?';

  @override
  String get deleteGroupBody =>
      'Ses catégories restent et retrouvent leurs propres couleurs.';

  @override
  String get emptyGroup => 'Aucune catégorie pour l’instant';

  @override
  String get addCategory => 'Catégorie';

  @override
  String get addGroup => 'Groupe';

  @override
  String get groupLiving => 'Maison';

  @override
  String get groupLife => 'Loisirs';

  @override
  String get catFood => 'Alimentation';

  @override
  String get catHome => 'Logement';

  @override
  String get catTransport => 'Transport';

  @override
  String get catFun => 'Sorties';

  @override
  String get catHealth => 'Santé';

  @override
  String get catOther => 'Autre';

  @override
  String get catSalary => 'Salaire';

  @override
  String get catOtherIncome => 'Autre';

  @override
  String get statistics => 'Statistiques';

  @override
  String get month => 'Mois';

  @override
  String get year => 'Année';

  @override
  String get net => 'Net';

  @override
  String get expensesByCategory => 'Dépenses par catégorie';

  @override
  String get noTransactionsDay => 'Aucune opération ce jour-là';

  @override
  String get noTransactionsPeriod => 'Aucune opération sur cette période';

  @override
  String get statsCountedNote =>
      'Seuls les comptes inclus dans le solde total sont pris en compte.';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Comme sur le téléphone';

  @override
  String get theme => 'Thème';

  @override
  String get themeSystem => 'Comme sur le téléphone';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle =>
      'Ajouter automatiquement les paiements par carte';

  @override
  String get walletIntro =>
      'Votre iPhone peut envoyer chaque paiement Apple Pay à l’app. Cela se configure une fois dans l’app Raccourcis, en une minute environ.';

  @override
  String get walletAddShortcut => 'Ajouter le raccourci';

  @override
  String get walletOpenShortcuts => 'Ouvrir Raccourcis';

  @override
  String get walletStep1 =>
      'Ouvrez Raccourcis → onglet « Automatisation » → touchez « + ».';

  @override
  String get walletStep2 => 'Choisissez « Transaction » (Wallet).';

  @override
  String get walletStep3 =>
      'Sélectionnez vos cartes, laissez toutes les catégories, choisissez « Exécuter immédiatement », puis « Suivant ».';

  @override
  String get walletStep4Action =>
      'Touchez « Nouvelle automatisation vierge » → « Ajouter une action », cherchez « Azix » et choisissez « Ajouter un paiement Wallet ».';

  @override
  String get walletStep5Action =>
      'Ne tapez pas les champs : touchez le champ → « Sélectionner une variable » → en haut, « Receive transaction as input ». Touchez ensuite l’étiquette bleue « Entrée du raccourci » apparue dans le champ et choisissez : Montant → Montant, Commerçant → Commerçant, Carte → Carte ou cartes.';

  @override
  String get walletStep4Shortcut =>
      'Choisissez « Exécuter le raccourci » → « Azix » et transmettez-lui l’entrée du raccourci.';

  @override
  String get walletStep6 => 'Touchez la coche en haut à droite.';

  @override
  String get walletCheck =>
      'Vérification : payez une fois avec Apple Pay, le paiement apparaît sur l’écran d’accueil. Les paiements des cartes et commerces mémorisés sont classés automatiquement.';

  @override
  String get walletNote =>
      'iOS 17 ou plus récent. L’app n’a pas besoin d’être ouverte.';

  @override
  String get day => 'Jour';

  @override
  String get today => 'Aujourd’hui';

  @override
  String get previous => 'Précédent';

  @override
  String get next => 'Suivant';

  @override
  String get importBackup => 'Importer des données';

  @override
  String get importBackupSubtitle =>
      'Historique d’une autre app de budget ou de votre banque';

  @override
  String get importReading => 'Lecture du fichier…';

  @override
  String get importFailed => 'Aucune opération trouvée dans ce fichier.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return '$accounts comptes, $categories catégories, $transactions opérations et $transfers virements du $from au $to.';
  }

  @override
  String get importReplace => 'Remplacer mes données';

  @override
  String importReplaceNote(String currency) {
    return 'Supprime les comptes, catégories et l’historique actuels de l’app, et fait de $currency la devise principale, comme dans la sauvegarde.';
  }

  @override
  String get importAdd => 'Ajouter à mes données';

  @override
  String get importAddNote =>
      'Vos données restent. Importer à nouveau le même fichier met à jour ses opérations au lieu de les dupliquer.';

  @override
  String importDone(int count) {
    return '$count opérations importées';
  }

  @override
  String get transfer => 'Virement';

  @override
  String get fromAccount => 'Du compte';

  @override
  String get toAccount => 'Vers le compte';

  @override
  String get received => 'Reçu';

  @override
  String get transferBetweenAccounts => 'Virement entre comptes';

  @override
  String get transactionDate => 'Date';

  @override
  String get merchant => 'Commerçant';

  @override
  String get source => 'Ajouté';

  @override
  String get sourceManual => 'À la main';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Importé';

  @override
  String get deleteTransactionTitle => 'Supprimer l’opération ?';

  @override
  String get deleteTransferBody =>
      'Les deux côtés du virement seront supprimés.';

  @override
  String get noRateToMove =>
      'Pas de taux de change pour convertir dans la devise de ce compte.';

  @override
  String get merchants => 'Commerces';

  @override
  String get merchantsSubtitle =>
      'Dans quelle catégorie vont les paiements de chaque commerce';

  @override
  String get noMerchants =>
      'Aucun commerce pour l’instant. Un commerce apparaît ici quand vous classez un paiement Apple Wallet avec « Classer automatiquement la prochaine fois » activé.';

  @override
  String get forgetMerchant => 'Oublier ce commerce';

  @override
  String get forgetMerchantNote =>
      'Pour son prochain paiement, la question sera posée à nouveau.';

  @override
  String get appearance => 'Apparence';

  @override
  String get importReplaceNoteKeep =>
      'Supprime les comptes, catégories et l’historique actuels de l’app.';

  @override
  String importNewAccount(String name) {
    return 'Nouveau compte « $name »';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Virements entre comptes ignorés : $count.';
  }

  @override
  String get aboutDeveloper => 'Développeur';

  @override
  String get aboutTagline => 'Nous créons des apps qui rapprochent les gens';

  @override
  String get aboutText =>
      'Un petit studio qui crée des apps sociales, des jeux et des utilitaires respectueux de la vie privée pour iPhone, Android et Mac.';

  @override
  String get exportData => 'Exporter les données';

  @override
  String get exportDataSubtitle =>
      'Tout enregistrer dans un fichier pour le restaurer plus tard';

  @override
  String get exportDone =>
      'Enregistré. Pour restaurer, ouvrez « Importer des données » et choisissez ce fichier.';

  @override
  String get exportFailed => 'Impossible d’enregistrer le fichier.';

  @override
  String get sharedWallet => 'Cagnotte commune';

  @override
  String get newSharedWallet => 'Nouvelle cagnotte commune';

  @override
  String get sharedWalletIntro =>
      'Un solde partagé avec d’autres : chacun ajoute ses versements et ses dépenses, et tout le monde les voit. Stockée dans iCloud, invitation par lien.';

  @override
  String get sharedWalletNameHint => 'Nom, p. ex. Famille';

  @override
  String get yourName => 'Votre nom';

  @override
  String get yourNameNote => 'Les autres membres vous voient sous ce nom.';

  @override
  String get create => 'Créer';

  @override
  String get invite => 'Inviter';

  @override
  String inviteMessage(String name) {
    return 'Rejoignez la cagnotte commune « $name » dans Azix :';
  }

  @override
  String get members => 'Membres';

  @override
  String youSuffix(String name) {
    return '$name (vous)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Versé $deposited · part des dépenses $share';
  }

  @override
  String get debts => 'Qui doit à qui';

  @override
  String get allSettled => 'Tout le monde est quitte';

  @override
  String get settleUp => 'Réglé';

  @override
  String get settleUpTitle => 'Marquer comme réglé ?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from donne $amount à $to directement, hors cagnotte.';
  }

  @override
  String get settlements => 'Réglé directement';

  @override
  String get topUp => 'Verser';

  @override
  String get addedBy => 'Ajouté par';

  @override
  String get leaveWallet => 'Quitter la cagnotte';

  @override
  String get leaveWalletBody =>
      'La cagnotte disparaît de ce téléphone. Les autres membres la gardent.';

  @override
  String get deleteWalletForAll => 'Supprimer pour tous';

  @override
  String get deleteSharedWalletBody =>
      'La cagnotte et toutes ses opérations seront supprimées pour tous les membres.';

  @override
  String get rename => 'Renommer';

  @override
  String get noICloud =>
      'Connectez-vous à iCloud dans les Réglages de l’iPhone pour utiliser les cagnottes communes.';

  @override
  String get cloudOffline =>
      'Pas de connexion à iCloud. Les modifications seront envoyées dès que vous serez en ligne.';

  @override
  String get cloudFailed => 'Impossible de joindre iCloud. Réessayez.';

  @override
  String get joinFailed => 'Impossible de rejoindre le portefeuille partagé.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Versé $toppedUp · dépensé $spent';
  }

  @override
  String get sharedPotNote =>
      'L\'argent du portefeuille est commun : chacun voit combien chaque personne a versé et dépensé.';

  @override
  String get sharedSplitNote =>
      'Les dépenses sont partagées à parts égales entre les membres. Les versements comptent pour la personne qui les a faits.';

  @override
  String sharedMembersCount(int count) {
    return 'Membres : $count';
  }

  @override
  String get sharedBadge => 'Commune';

  @override
  String get yesterday => 'Hier';

  @override
  String get safeToday => 'Disponible aujourd’hui';

  @override
  String get overToday => 'Budget du jour dépassé';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay par jour · reste $left ce mois-ci';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Budget du mois dépassé de $amount';
  }

  @override
  String get setBudget => 'Définir un budget mensuel';

  @override
  String get monthlyBudget => 'Budget mensuel';

  @override
  String get budgetNote =>
      'Ce que vous prévoyez de dépenser par mois. Azix répartit le reste sur les jours restants et indique combien vous pouvez dépenser aujourd’hui, dans l’app et dans le widget.';

  @override
  String budgetSuggestion(String amount) {
    return 'Vous dépensez d’habitude environ $amount par mois';
  }

  @override
  String get removeBudget => 'Supprimer le budget';

  @override
  String get budgetOff => 'Non défini';
}
