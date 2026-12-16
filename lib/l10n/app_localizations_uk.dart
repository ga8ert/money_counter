// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'Azix';

  @override
  String get totalBalance => 'Загальний баланс';

  @override
  String monthSummary(String income, String expense) {
    return 'За місяць: $income  ·  $expense';
  }

  @override
  String get income => 'Надходження';

  @override
  String get expense => 'Витрата';

  @override
  String get history => 'Історія';

  @override
  String get noTransactions => 'Поки що немає транзакцій';

  @override
  String get noCategory => 'Без категорії';

  @override
  String get category => 'Категорія';

  @override
  String get choose => 'Вибрати';

  @override
  String get account => 'Рахунок';

  @override
  String get accounts => 'Рахунки';

  @override
  String get noteHint => 'Нотатка (необов\'язково)';

  @override
  String get save => 'Зберегти';

  @override
  String get cancel => 'Скасувати';

  @override
  String get delete => 'Видалити';

  @override
  String get newAccount => 'Новий рахунок';

  @override
  String get accountNameHint => 'Назва';

  @override
  String get initialBalanceHint => 'Початковий залишок (0)';

  @override
  String get includeInTotal => 'Враховувати в загальному балансі';

  @override
  String get excludedFromTotal => 'Не входить у загальну суму';

  @override
  String get addAccount => 'Рахунок';

  @override
  String get deleteAccountTitle => 'Видалити рахунок?';

  @override
  String get deleteAccountBody =>
      'Усі транзакції цього рахунку теж буде видалено.';

  @override
  String get accountTypeCard => 'Картка';

  @override
  String get accountTypeCash => 'Готівка';

  @override
  String get accountTypeInvestment => 'Інвестиції';

  @override
  String get accountTypeOther => 'Інше';

  @override
  String get settings => 'Налаштування';

  @override
  String get currency => 'Валюта';

  @override
  String get currencyNote =>
      'У цій валюті показуються загальний баланс і підсумки за місяць. Рахунки в інших валютах перераховуються за курсом НБУ.';

  @override
  String get mainCurrency => 'Головна валюта';

  @override
  String ratesUpdated(String date) {
    return 'Курси станом на $date';
  }

  @override
  String get ratesNotLoaded => 'Курси ще не завантажено – потрібен інтернет.';

  @override
  String missingRate(String currencies) {
    return 'Не враховано, ще немає курсу: $currencies';
  }

  @override
  String walletPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count оплат з Wallet чекають розбору',
      few: '$count оплати з Wallet чекають розбору',
      one: '$count оплата з Wallet чекає розбору',
    );
    return '$_temp0';
  }

  @override
  String get walletInboxTitle => 'Нові з Wallet';

  @override
  String get unknownMerchant => 'Оплата';

  @override
  String importAmountUnreadable(String raw) {
    return 'Не вдалося прочитати суму «$raw» – введіть її вручну.';
  }

  @override
  String get rememberChoice => 'Наступного разу розносити автоматично';

  @override
  String get discard => 'Відкинути';

  @override
  String get categories => 'Категорії';

  @override
  String get newCategory => 'Нова категорія';

  @override
  String get group => 'Група';

  @override
  String get noGroup => 'Без групи';

  @override
  String get newGroup => 'Нова група';

  @override
  String get color => 'Колір';

  @override
  String colorFromGroup(String group) {
    return 'Колір береться з групи «$group»';
  }

  @override
  String get deleteCategoryTitle => 'Видалити категорію?';

  @override
  String get deleteCategoryBody => 'Транзакції залишаться, але без категорії.';

  @override
  String get deleteGroupTitle => 'Видалити групу?';

  @override
  String get deleteGroupBody =>
      'Категорії залишаться і повернуть собі власні кольори.';

  @override
  String get emptyGroup => 'Поки без категорій';

  @override
  String get addCategory => 'Категорія';

  @override
  String get addGroup => 'Група';

  @override
  String get groupLiving => 'Побут';

  @override
  String get groupLife => 'Життя';

  @override
  String get catFood => 'Їжа';

  @override
  String get catHome => 'Дім';

  @override
  String get catTransport => 'Транспорт';

  @override
  String get catFun => 'Розваги';

  @override
  String get catHealth => 'Здоров\'я';

  @override
  String get catOther => 'Інше';

  @override
  String get catSalary => 'Зарплата';

  @override
  String get catOtherIncome => 'Інше';

  @override
  String get statistics => 'Статистика';

  @override
  String get month => 'Місяць';

  @override
  String get year => 'Рік';

  @override
  String get net => 'Різниця';

  @override
  String get expensesByCategory => 'Витрати за категоріями';

  @override
  String get noTransactionsDay => 'Цього дня транзакцій немає';

  @override
  String get noTransactionsPeriod => 'За цей період транзакцій немає';

  @override
  String get statsCountedNote =>
      'Враховуються лише рахунки, що входять у загальний баланс.';

  @override
  String get language => 'Мова';

  @override
  String get languageSystem => 'Як у телефоні';

  @override
  String get theme => 'Тема';

  @override
  String get themeSystem => 'Як у телефоні';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get walletConnect => 'Apple Wallet';

  @override
  String get walletConnectSubtitle => 'Автоматично додавати оплати карткою';

  @override
  String get walletIntro =>
      'iPhone може передавати в застосунок кожну оплату Apple Pay. Це налаштовується один раз у застосунку «Команди» – приблизно хвилина.';

  @override
  String get walletAddShortcut => 'Додати команду';

  @override
  String get walletOpenShortcuts => 'Відкрити «Команди»';

  @override
  String get walletStep1 =>
      'Відкрийте «Команди» → вкладка «Автоматизація» → «+».';

  @override
  String get walletStep2 => 'Виберіть «Транзакція» (Wallet).';

  @override
  String get walletStep3 =>
      'Позначте свої картки, категорії залиште всі, виберіть «Запускати одразу» (без підтвердження) → «Далі».';

  @override
  String get walletStep4Action =>
      'Натисніть «Нова порожня автоматизація» → «Додати дію», знайдіть «Azix» і виберіть «Додати оплату з Wallet».';

  @override
  String get walletStep5Action =>
      'Поля не друкуйте, а заповніть так: натисніть на поле → «Select Variable» (Вибрати змінну) → вгорі натисніть «Receive transaction as input». Потім натисніть на синю плашку «Shortcut Input», що з’явилася в полі, і виберіть: Сума → Amount, Магазин → Merchant, Картка → Card or Pass.';

  @override
  String get walletStep4Shortcut =>
      'Виберіть дію «Запустити команду» → «Azix» і передайте їй «Вхідні дані команди».';

  @override
  String get walletStep6 => 'Натисніть галочку вгорі праворуч.';

  @override
  String get walletCheck =>
      'Перевірка: заплатіть раз через Apple Pay – оплата з’явиться на головному екрані. Оплати із запам’ятаних карток і магазинів розносяться автоматично.';

  @override
  String get walletNote =>
      'Потрібна iOS 17 або новіша. Застосунок не мусить бути відкритим.';

  @override
  String get day => 'День';

  @override
  String get today => 'Сьогодні';

  @override
  String get previous => 'Назад';

  @override
  String get next => 'Вперед';

  @override
  String get importBackup => 'Імпорт даних';

  @override
  String get importBackupSubtitle => 'Історія з іншого застосунку чи банку';

  @override
  String get importReading => 'Читаю файл…';

  @override
  String get importFailed => 'Не вдалось знайти транзакції в цьому файлі.';

  @override
  String importSummary(
    int accounts,
    int categories,
    int transactions,
    int transfers,
    String from,
    String to,
  ) {
    return 'Рахунків: $accounts, категорій: $categories, транзакцій: $transactions, переказів: $transfers. Період: $from – $to.';
  }

  @override
  String get importReplace => 'Замінити мої дані';

  @override
  String importReplaceNote(String currency) {
    return 'Видалить рахунки, категорії й історію, які зараз є в застосунку, а головною валютою стане $currency, як у бекапі.';
  }

  @override
  String get importAdd => 'Додати до моїх даних';

  @override
  String get importAddNote =>
      'Наявне залишиться. Повторний імпорт того самого файлу оновить записи, а не продублює їх.';

  @override
  String importDone(int count) {
    return 'Імпортовано записів: $count';
  }

  @override
  String get transfer => 'Переказ';

  @override
  String get fromAccount => 'З рахунку';

  @override
  String get toAccount => 'На рахунок';

  @override
  String get received => 'Зараховано';

  @override
  String get transferBetweenAccounts => 'Переказ між рахунками';

  @override
  String get transactionDate => 'Дата';

  @override
  String get merchant => 'Магазин';

  @override
  String get source => 'Додано';

  @override
  String get sourceManual => 'Вручну';

  @override
  String get sourceShortcut => 'Apple Wallet';

  @override
  String get sourceImported => 'Імпортовано';

  @override
  String get deleteTransactionTitle => 'Видалити транзакцію?';

  @override
  String get deleteTransferBody => 'Буде видалено обидві частини переказу.';

  @override
  String get noRateToMove =>
      'Немає курсу, щоб перерахувати суму у валюту цього рахунку.';

  @override
  String get merchants => 'Магазини';

  @override
  String get merchantsSubtitle =>
      'У яку категорію йдуть оплати з кожного магазину';

  @override
  String get noMerchants =>
      'Магазинів ще немає. Магазин з\'являється тут, коли ви розносите оплату з Apple Wallet з увімкненим «Наступного разу розносити автоматично».';

  @override
  String get forgetMerchant => 'Забути магазин';

  @override
  String get forgetMerchantNote =>
      'Про наступну оплату з нього застосунок запитає знову.';

  @override
  String get appearance => 'Вигляд';

  @override
  String get importReplaceNoteKeep =>
      'Видалить рахунки, категорії й історію, які зараз є в застосунку.';

  @override
  String importNewAccount(String name) {
    return 'Новий рахунок «$name»';
  }

  @override
  String importSkippedTransfers(int count) {
    return 'Перекази між рахунками пропущено: $count.';
  }

  @override
  String get aboutDeveloper => 'Розробник';

  @override
  String get aboutTagline => 'Ми створюємо застосунки, що об\'єднують людей';

  @override
  String get aboutText =>
      'Невелика студія, що робить соціальні застосунки, ігри та утиліти з повагою до приватності для iPhone, Android і Mac.';

  @override
  String get exportData => 'Експорт даних';

  @override
  String get exportDataSubtitle => 'Зберегти все у файл, щоб потім відновити';

  @override
  String get exportDone =>
      'Збережено. Щоб відновити, відкрийте «Імпорт даних» і виберіть цей файл.';

  @override
  String get exportFailed => 'Не вдалось зберегти файл.';

  @override
  String get sharedWallet => 'Спільний гаманець';

  @override
  String get newSharedWallet => 'Новий спільний гаманець';

  @override
  String get sharedWalletIntro =>
      'Один баланс з іншими людьми: кожен додає свої поповнення й витрати, і всі їх бачать. Зберігається в iCloud, запросити можна посиланням.';

  @override
  String get sharedWalletNameHint => 'Назва, напр. Сім\'я';

  @override
  String get yourName => 'Ваше ім\'я';

  @override
  String get yourNameNote => 'Під цим іменем вас бачать інші учасники.';

  @override
  String get create => 'Створити';

  @override
  String get invite => 'Запросити';

  @override
  String inviteMessage(String name) {
    return 'Приєднуйтесь до спільного гаманця «$name» в Azix:';
  }

  @override
  String get members => 'Учасники';

  @override
  String youSuffix(String name) {
    return '$name (ви)';
  }

  @override
  String memberSummary(String deposited, String share) {
    return 'Внесено $deposited · частка витрат $share';
  }

  @override
  String get debts => 'Хто кому винен';

  @override
  String get allSettled => 'Всі в розрахунку';

  @override
  String get settleUp => 'Розрахувалися';

  @override
  String get settleUpTitle => 'Позначити як розраховано?';

  @override
  String settleUpBody(String from, String to, String amount) {
    return '$from передає $to $amount напряму, поза гаманцем.';
  }

  @override
  String get settlements => 'Розрахунки напряму';

  @override
  String get topUp => 'Поповнити';

  @override
  String get addedBy => 'Хто додав';

  @override
  String get leaveWallet => 'Вийти з гаманця';

  @override
  String get leaveWalletBody =>
      'Гаманець зникне з цього телефона. В інших учасників він залишиться.';

  @override
  String get deleteWalletForAll => 'Видалити для всіх';

  @override
  String get deleteSharedWalletBody =>
      'Гаманець і всі його операції буде видалено в усіх учасників.';

  @override
  String get rename => 'Перейменувати';

  @override
  String get noICloud =>
      'Увійдіть в iCloud у Параметрах iPhone, щоб користуватися спільними гаманцями.';

  @override
  String get cloudOffline =>
      'Немає з\'єднання з iCloud. Зміни буде надіслано, щойно з\'явиться інтернет.';

  @override
  String get cloudFailed =>
      'Не вдалося зв\'язатися з iCloud. Спробуйте ще раз.';

  @override
  String get joinFailed => 'Не вдалося приєднатися до спільного гаманця.';

  @override
  String memberPot(String toppedUp, String spent) {
    return 'Поповнено $toppedUp · витрачено $spent';
  }

  @override
  String get sharedPotNote =>
      'Гроші в гаманці спільні: видно, скільки кожен поповнив і скільки витратив.';

  @override
  String get sharedSplitNote =>
      'Витрати діляться між учасниками порівну. Поповнення зараховуються тому, хто їх зробив.';

  @override
  String sharedMembersCount(int count) {
    return 'Учасників: $count';
  }

  @override
  String get sharedBadge => 'Спільний';

  @override
  String get yesterday => 'Вчора';

  @override
  String get safeToday => 'Можна витратити сьогодні';

  @override
  String get overToday => 'Сьогодні понад бюджет';

  @override
  String budgetPerDay(String perDay, String left) {
    return '$perDay на день · до кінця місяця $left';
  }

  @override
  String budgetMonthOver(String amount) {
    return 'Бюджет місяця перевищено на $amount';
  }

  @override
  String get setBudget => 'Задати бюджет на місяць';

  @override
  String get monthlyBudget => 'Бюджет на місяць';

  @override
  String get budgetNote =>
      'Скільки ви плануєте витратити за місяць. Azix ділить залишок на дні, що лишилися, і показує, скільки можна витратити сьогодні, у застосунку та у віджеті.';

  @override
  String budgetSuggestion(String amount) {
    return 'Зазвичай ви витрачаєте ≈ $amount на місяць';
  }

  @override
  String get removeBudget => 'Прибрати бюджет';

  @override
  String get budgetOff => 'Не задано';
}
