// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class LUk extends L {
  LUk([String locale = 'uk']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'План';

  @override
  String get navMap => 'Мапа';

  @override
  String get navExpenses => 'Витрати';

  @override
  String get navProfile => 'Профіль';

  @override
  String get loginWithCode => 'Код на пошту';

  @override
  String get loginWithPassword => 'Пароль';

  @override
  String get loginIntroCode =>
      'Увійди за допомогою пошти. Ми надішлемо одноразовий код, пароль не потрібен.';

  @override
  String get loginIntroPassword =>
      'Увійди з поштою та паролем або створи новий акаунт.';

  @override
  String get emailLabel => 'Пошта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get newPasswordLabel => 'Новий пароль';

  @override
  String get codeLabel => 'Код із листа';

  @override
  String get sendCode => 'Надіслати код';

  @override
  String get signIn => 'Увійти';

  @override
  String get createAccount => 'Створити акаунт';

  @override
  String get forgotPassword => 'Забули пароль';

  @override
  String get changeEmail => 'Змінити пошту';

  @override
  String get back => 'Назад';

  @override
  String codeSentTo(String email) {
    return 'Ми надіслали код на $email. Введи його нижче. Перевір також папку «Спам».';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Майже готово. Введи код, який ми надіслали на $email, щоб підтвердити адресу.';
  }

  @override
  String resetSentTo(String email) {
    return 'Ми надіслали код на $email. Введи його та обери новий пароль.';
  }

  @override
  String get setNewPassword => 'Зберегти новий пароль';

  @override
  String get pleaseWait => 'Хвилинку…';

  @override
  String get errEmail => 'Введи правильну адресу пошти.';

  @override
  String get errCodeFormat => 'Введи код із листа (лише цифри).';

  @override
  String get errPasswordShort => 'Пароль має містити щонайменше 8 символів.';

  @override
  String get errSend =>
      'Не вдалося надіслати лист. Перевір з’єднання і спробуй ще раз. Новий код можна просити щохвилини.';

  @override
  String get errTooManyEmails =>
      'Ми надіслали забагато листів. Спробуй за годину.';

  @override
  String get errCode => 'Код неправильний або застарів. Попроси новий.';

  @override
  String get errWrongPassword => 'Неправильна пошта або пароль.';

  @override
  String get errEmailNotConfirmed =>
      'Ця адреса ще не підтверджена. Увійди за кодом із пошти.';

  @override
  String get errAccountExists =>
      'Акаунт із цією поштою вже існує. Увійди або скористайся «Забули пароль».';

  @override
  String get errWeakPassword =>
      'Цей пароль занадто слабкий. Обери довший, із цифрами або символами.';

  @override
  String get errGeneric => 'Щось пішло не так. Спробуй ще раз.';

  @override
  String get onbLanguageTitle => 'Обери мову';

  @override
  String get onbLanguageText => 'Її можна змінити пізніше в профілі.';

  @override
  String get onbProfileTitle => 'Як тебе бачитимуть друзі?';

  @override
  String get onbProfileText =>
      'Твій нікнейм і фото бачать люди, з якими ти ділиш подорожі та витрати.';

  @override
  String get nicknameLabel => 'Нікнейм';

  @override
  String get errNickname => 'Нікнейм має містити від 1 до 40 символів.';

  @override
  String get addPhoto => 'Додати фото';

  @override
  String get changePhoto => 'Змінити фото';

  @override
  String get errPhoto =>
      'Не вдалося завантажити фото. Обери JPG або PNG до 2 МБ.';

  @override
  String get next => 'Далі';

  @override
  String get start => 'Почнімо';

  @override
  String get save => 'Зберегти';

  @override
  String get saving => 'Збереження…';

  @override
  String get cancel => 'Скасувати';

  @override
  String get accountSection => 'Акаунт';

  @override
  String get languageLabel => 'Мова застосунку';

  @override
  String get setPassword => 'Встановити пароль';

  @override
  String get setPasswordText =>
      'З паролем можна входити з поштою та паролем, не чекаючи коду.';

  @override
  String get passwordSaved => 'Пароль збережено.';

  @override
  String get accountSaved => 'Збережено.';

  @override
  String get errSave => 'Не вдалося зберегти. Спробуй ще раз.';

  @override
  String get errLoad => 'Не вдалося завантажити твої дані.';

  @override
  String get retry => 'Спробувати ще';

  @override
  String get signOut => 'Вийти';

  @override
  String get plNewPlan => 'Новий план';

  @override
  String get plIntro =>
      'Планувальник враховує інтереси, темп і бюджет із твого профілю.';

  @override
  String get plDestination => 'Куди їдеш?';

  @override
  String get plDestinationHint => 'напр. Лісабон';

  @override
  String get plDays => 'Кількість днів';

  @override
  String get plFewerDays => 'Менше днів';

  @override
  String get plMoreDays => 'Більше днів';

  @override
  String get plNotes => 'Щось іще? (необов’язково)';

  @override
  String get plNotesHint => 'напр. їду з дитиною, без музеїв';

  @override
  String get plCreate => 'Створити план';

  @override
  String get plBackToPlan => 'Назад до плану';

  @override
  String plVersion(int version) {
    return 'План · версія $version';
  }

  @override
  String plTitle(String title, String days) {
    return '$title, $days';
  }

  @override
  String plCostPerPerson(String amount) {
    return 'бл. $amount / особа';
  }

  @override
  String plDay(int n) {
    return 'День $n';
  }

  @override
  String get plTips => 'Поради в дорогу';

  @override
  String get plCheckHours => 'Перевір години роботи та ціни перед поїздкою.';

  @override
  String get plFeedbackHint => 'Що змінити в плані?';

  @override
  String get plRefine => 'Оновити план';

  @override
  String plFunFact(String fact) {
    return 'Цікавий факт: $fact';
  }

  @override
  String get plWorking => 'Створюємо твій план…';

  @override
  String get plWorkingHint => 'Зазвичай це триває кілька секунд.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n дня',
      many: '$n днів',
      few: '$n дні',
      one: '$n день',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Відчинено $hours';
  }

  @override
  String get hiddenGem => 'прихована перлина';

  @override
  String get plErrDailyLimit =>
      'Ти вичерпав сьогоднішній ліміт планів. Спробуй завтра.';

  @override
  String get plErrNotConfigured =>
      'ШІ-планувальник ще не ввімкнено на сервері.';

  @override
  String get plErrBusy => 'Планувальник зараз зайнятий. Спробуй за мить.';

  @override
  String get plErrRefused =>
      'Не вдалося створити такий план. Спробуй змінити запит.';

  @override
  String get plErrUnauthorized => 'Увійди ще раз.';

  @override
  String get plErrBadRequest => 'Перевір напрямок і кількість днів (1–14).';

  @override
  String get plErrOffline => 'Немає з’єднання з інтернетом.';

  @override
  String get mapMyMap => 'Моя мапа';

  @override
  String get mapLoadError => 'Не вдалося завантажити мапу.';

  @override
  String get mapHint =>
      'Тягни, щоб обертати світ, зводь пальці для масштабу. Торкнися країни, щоб позначити її.';

  @override
  String mapWorldShare(int un, int total) {
    return 'світу · $un з $total країн';
  }

  @override
  String get mapVisited => 'Відвідано';

  @override
  String get mapPlanned => 'У планах';

  @override
  String get mapNotYet => 'Ще ні';

  @override
  String get mapFind => 'Знайти країну';

  @override
  String mapPlannedCount(int n) {
    return 'У планах ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Відвідано ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n країни відвідано',
      many: '$n країн відвідано',
      few: '$n країни відвідано',
      one: '$n країна відвідана',
      zero: 'Познач країни, де ти вже був',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'Я тут був';

  @override
  String get mapRemove => 'Прибрати з мапи';

  @override
  String get mapSearch => 'Шукати країни';

  @override
  String get mapVisitedShort => 'відвідано';

  @override
  String get mapPlannedShort => 'у планах';

  @override
  String get you => 'Ти';

  @override
  String get dialogCancel => 'Скасувати';

  @override
  String get exTitle => 'Витрати';

  @override
  String get exIntro => 'Спільні подорожі та хто кому скільки винен.';

  @override
  String get exNoTrips => 'У тебе ще немає подорожей для розрахунків.';

  @override
  String get exNewTrip => 'Нова подорож';

  @override
  String get exLoadTripsError => 'Не вдалося завантажити подорожі.';

  @override
  String get exSaveTripError => 'Не вдалося зберегти подорож.';

  @override
  String get exTripName => 'Назва';

  @override
  String get exTripNameHint => 'напр. Лісабон, травень';

  @override
  String get exWhoGoes => 'Хто їде з тобою?';

  @override
  String get exWhoGoesHint => 'Імена через кому, напр. Оля, Куба';

  @override
  String get exCreateTrip => 'Створити подорож';

  @override
  String get exNewExpense => 'Нова витрата';

  @override
  String get exSaveExpenseError => 'Не вдалося зберегти витрату.';

  @override
  String get exWhat => 'На що?';

  @override
  String get exWhatHint => 'напр. Вечеря';

  @override
  String get exAmount => 'Сума';

  @override
  String get exWhoPaid => 'Хто платив?';

  @override
  String get exEqual => 'Порівну';

  @override
  String get exParts => 'За сумами';

  @override
  String get exAllSplit => 'Усе розподілено';

  @override
  String exLeftToSplit(String amount) {
    return 'Залишилось розподілити: $amount';
  }

  @override
  String exTooMuch(String amount) {
    return 'Забагато на $amount';
  }

  @override
  String get exSaveExpense => 'Зберегти витрату';

  @override
  String get catFood => 'Їжа';

  @override
  String get catLodging => 'Житло';

  @override
  String get catTransport => 'Транспорт';

  @override
  String get catTickets => 'Квитки';

  @override
  String get catShopping => 'Покупки';

  @override
  String get catOther => 'Інше';

  @override
  String get trMarkPaid => 'Позначити як сплачене?';

  @override
  String get trPaid => 'Сплачено';

  @override
  String get trAddPerson => 'Додати людину';

  @override
  String get trName => 'Ім’я';

  @override
  String get trAdd => 'Додати';

  @override
  String get trAddPersonError => 'Не вдалося додати людину.';

  @override
  String get trDeleteError => 'Не вдалося видалити витрату.';

  @override
  String get trAddExpense => 'Додати витрату';

  @override
  String get trLoadError => 'Не вдалося завантажити. Спробувати ще';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n особи',
      many: '$n осіб',
      few: '$n особи',
      one: '$n особа',
    );
    return '$_temp0 · разом $total';
  }

  @override
  String get trToPay => 'До сплати';

  @override
  String get trExpenses => 'Витрати';

  @override
  String get trNoExpenses => 'Витрат ще немає. Додай першу кнопкою внизу.';

  @override
  String trDeleteQ(String title) {
    return 'Видалити «$title»?';
  }

  @override
  String get trDelete => 'Видалити';

  @override
  String trPaidBy(String name, String split) {
    return 'Платив(-ла): $name · $split';
  }

  @override
  String get trEqualShort => 'порівну';

  @override
  String get trPartsShort => 'за сумами';

  @override
  String get trYouGet => 'Тобі повернуть загалом';

  @override
  String get trYouOwe => 'Ти винен загалом';

  @override
  String get trBalance => 'Твій баланс';

  @override
  String get trSettled => 'Усе розраховано';

  @override
  String get prTitleSmall => 'Профіль мандрівника';

  @override
  String get prTitle => 'Як ти любиш подорожувати?';

  @override
  String get prInterests => 'Інтереси';

  @override
  String get prStyle => 'Стиль';

  @override
  String prTempo(String label) {
    return 'Темп: $label';
  }

  @override
  String prBudget(int amount) {
    return 'Денний бюджет: $amount zł';
  }

  @override
  String get prAgeUnknown => 'Вік: не вказано';

  @override
  String prAge(int age) {
    return 'Вік: $age';
  }

  @override
  String get prSave => 'Зберегти вподобання';

  @override
  String get prSaved => 'Вподобання збережено';

  @override
  String get prLoadError => 'Не вдалося завантажити профіль.';

  @override
  String get tempo1 => 'дуже спокійний';

  @override
  String get tempo2 => 'спокійний';

  @override
  String get tempo3 => 'збалансований';

  @override
  String get tempo4 => 'інтенсивний';

  @override
  String get tempo5 => 'марафон';

  @override
  String get intFood => 'Їжа';

  @override
  String get intViews => 'Краєвиди';

  @override
  String get intHistory => 'Історія';

  @override
  String get intMuseums => 'Музеї';

  @override
  String get intNature => 'Природа';

  @override
  String get intNightlife => 'Нічне життя';

  @override
  String get intBeaches => 'Пляжі';

  @override
  String get intStreetArt => 'Стрит-арт';

  @override
  String get styleBackpacker => 'Бекпекер';

  @override
  String get styleComfort => 'Комфорт';

  @override
  String get styleLuxury => 'Розкіш';

  @override
  String get invEmailOptional => 'Пошта (необов’язково)';

  @override
  String get invEmailHelp =>
      'Вкажи пошту, якщо ця людина має бачити подорож у застосунку.';

  @override
  String invSent(String email) {
    return 'Запрошення для $email чекає. Попроси цю людину увійти в Podróżniczy з цією поштою.';
  }

  @override
  String get invAlready => 'Цю пошту вже запрошено на цю подорож.';

  @override
  String get invPending => 'очікує приєднання';

  @override
  String invCardFrom(String who, String trip) {
    return '$who запрошує тебе в «$trip»';
  }

  @override
  String invCard(String trip) {
    return 'Запрошення в «$trip»';
  }

  @override
  String invCardNick(String nick) {
    return 'Твій нікнейм у цій подорожі: $nick';
  }

  @override
  String get invJoin => 'Приєднатися';

  @override
  String get invDecline => 'Відхилити';

  @override
  String get membersTitle => 'Учасники';

  @override
  String get exCurrency => 'Валюта';

  @override
  String get exTripCurrency => 'Валюта подорожі';

  @override
  String get exTripCurrencyHint => 'Баланси рахуються в цій валюті.';

  @override
  String get exRateLoading => 'Отримуємо курс…';

  @override
  String exRateSource(String date) {
    return 'Курс ЄЦБ від $date. Його можна змінити, напр. на курс твоєї картки.';
  }

  @override
  String get exRateError => 'Не вдалося отримати курс. Введи його сам.';

  @override
  String exConverted(String amount) {
    return 'У валюті подорожі: $amount';
  }

  @override
  String get exEditExpense => 'Редагувати витрату';

  @override
  String get exSaveChanges => 'Зберегти зміни';

  @override
  String get budTitle => 'Бюджет';

  @override
  String get budSet => 'Встановити бюджет подорожі';

  @override
  String budSpent(String spent, String budget) {
    return 'Витрачено $spent з $budget';
  }

  @override
  String budLeft(String amount) {
    return 'Залишилось $amount';
  }

  @override
  String budOver(String amount) {
    return 'Бюджет перевищено на $amount';
  }

  @override
  String get budHint => 'На всю подорож, у валюті подорожі.';

  @override
  String get budRemove => 'Прибрати бюджет';

  @override
  String get budSave => 'Зберегти';

  @override
  String get budError => 'Не вдалося зберегти бюджет.';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get exportData => 'Завантажити мої дані';

  @override
  String get exportCopied =>
      'Твої дані (файл JSON) у буфері обміну. Встав їх у нотатку або лист.';

  @override
  String get exportError => 'Не вдалося отримати твої дані.';

  @override
  String get deleteAccount => 'Видалити акаунт';

  @override
  String get deleteTitle => 'Видалити акаунт назавжди?';

  @override
  String get deleteBody =>
      'Ми видалимо твій профіль, фото, мапу відвіданих країн, плани подорожей і подорожі без інших власників акаунтів. Спільні подорожі залишаться в супутників, а твої витрати залишаться там під твоїм нікнеймом, щоб баланси сходилися. Це не можна скасувати.';

  @override
  String get deleteWord => 'ВИДАЛИТИ';

  @override
  String deleteTypeHint(String word) {
    return 'Введи $word, щоб підтвердити';
  }

  @override
  String get deleteConfirm => 'Видалити назавжди';

  @override
  String get deleteError => 'Не вдалося видалити акаунт. Спробуй ще раз.';

  @override
  String get deleteDone => 'Твій акаунт видалено.';

  @override
  String invMailed(String email) {
    return 'Ми надіслали запрошення на $email.';
  }

  @override
  String get invTooSoon =>
      'Ця людина щойно отримала запрошення. Спробуй за кілька хвилин.';

  @override
  String get invShareTitle => 'Надішли запрошення сам';

  @override
  String invShareBody(String email) {
    return 'Не вдалося надіслати лист автоматично. Скопіюй запрошення і надішли його $email, напр. повідомленням.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return 'Приєднуйся до моєї подорожі «$trip» у Podróżniczy! Твій нікнейм: $nick. Увійди з поштою $email тут: $url і приєднуйся одним дотиком.';
  }

  @override
  String get invCopy => 'Скопіювати запрошення';

  @override
  String get invCopied => 'Запрошення скопійовано.';

  @override
  String get invResend => 'Надіслати лист ще раз';

  @override
  String invOptionsTitle(String nick) {
    return 'Запрошення для $nick';
  }

  @override
  String get close => 'Закрити';

  @override
  String get exScanReceipt => 'Сканувати чек';

  @override
  String get exScanCamera => 'Зробити фото';

  @override
  String get exScanGallery => 'Вибрати з галереї';

  @override
  String get exScanning => 'Читаю чек…';

  @override
  String get exScanCheck => 'Перевір дані перед збереженням.';

  @override
  String get exScanNotReceipt => 'На фото не видно чека. Спробуй чіткіше фото.';

  @override
  String get exScanLimit =>
      'Сьогоднішній ліміт сканувань вичерпано. Введи витрату вручну.';

  @override
  String get exScanError => 'Не вдалося прочитати чек. Введи дані вручну.';

  @override
  String exScanCurrency(String currency) {
    return 'Валюта чека ($currency) не підтримується. Введи суму вручну.';
  }

  @override
  String get loginOr => 'або';

  @override
  String get continueApple => 'Продовжити з Apple';

  @override
  String get continueGoogle => 'Продовжити з Google';

  @override
  String get errSocial => 'Не вдалося відкрити вхід. Спробуй ще раз.';

  @override
  String get mapGlobe => 'Глобус';

  @override
  String get mapFlat => 'Мапа';

  @override
  String get mapScratch => 'Скретч-мапа';

  @override
  String get mapZoomIn => 'Наблизити';

  @override
  String get mapZoomOut => 'Віддалити';

  @override
  String get locTitle => 'Де ми';

  @override
  String get locOpen => 'Показати, де ми';

  @override
  String get locNobody => 'На цій поїздці ще ніхто не ділиться геолокацією.';

  @override
  String get locShareCta => 'Поділитися моєю геолокацією';

  @override
  String get locConsentTitle => 'Поділитися геолокацією?';

  @override
  String locConsentBody(String trip) {
    return 'Учасники поїздки «$trip» бачитимуть твою останню позицію, поки застосунок відкритий. Ми не зберігаємо історію маршрутів. Будь-коли можна поставити на паузу, сховатися або припинити ділитися.';
  }

  @override
  String get locWhoSees => 'Хто побачить';

  @override
  String get locWhoSeesMine => 'Хто бачить мою геолокацію';

  @override
  String get locNoOneElse =>
      'Поки ніхто: на цій поїздці немає інших людей з акаунтом.';

  @override
  String get locHowLong => 'На скільки';

  @override
  String get locFor1Day => '1 день';

  @override
  String get locFor3Days => '3 дні';

  @override
  String get locForWeek => 'Тиждень';

  @override
  String get locFor2Weeks => '2 тижні';

  @override
  String get locShareConfirm => 'Ділитися';

  @override
  String locSharingUntil(String date) {
    return 'Ділишся до $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'Пауза до $time';
  }

  @override
  String get locGhostOn => 'Режим привида: інші бачать лише «прихована».';

  @override
  String get locPause1h => 'Пауза 1 год';

  @override
  String get locPauseTomorrow => 'Пауза до завтра';

  @override
  String get locResume => 'Відновити';

  @override
  String get locGhost => 'Режим привида';

  @override
  String get locStop => 'Припинити ділитися';

  @override
  String get locStopped => 'Ти більше не ділишся. Твою позицію видалено.';

  @override
  String get locStatusHidden => 'прихована';

  @override
  String get locStatusPaused => 'пауза';

  @override
  String get locStatusWaiting => 'чекає на позицію';

  @override
  String get locStatusOff => 'не ділиться';

  @override
  String get locJustNow => 'щойно';

  @override
  String locMinAgo(int n) {
    return '$n хв тому';
  }

  @override
  String locHoursAgo(int n) {
    return '$n год тому';
  }

  @override
  String locAway(String distance) {
    return '$distance від тебе';
  }

  @override
  String get locPermDenied =>
      'Телефон не дозволяє застосунку користуватися геолокацією. Дозволь її в налаштуваннях і спробуй ще раз.';

  @override
  String get locServiceOff =>
      'Геолокацію в телефоні вимкнено. Увімкни її і спробуй ще раз.';

  @override
  String get locOpenSettings => 'Відкрити налаштування';

  @override
  String get locError => 'Не вдалося змінити налаштування. Спробуй ще раз.';

  @override
  String get locOnlyOpen =>
      'Позиція надсилається лише тоді, коли застосунок відкритий.';

  @override
  String get navFacts => 'Цікавинки';

  @override
  String get factsTitle => 'Чи знаєш ти…';

  @override
  String get factsSubtitle =>
      'Цікаві факти про країни, які ти відвідуєш і плануєш.';

  @override
  String get factsPickCountry => 'Обери країну';

  @override
  String get factsSearch => 'Шукати країну';

  @override
  String get factsShuffle => 'Випадкова країна';

  @override
  String get factsOfTheDay => 'Факт дня';

  @override
  String get factsMore => 'Більше цікавинок';

  @override
  String get factsLoadError =>
      'Не вдалося завантажити цікавинки. Спробуй ще раз.';

  @override
  String get factsDailyLimit =>
      'На сьогодні ліміт нових країн вичерпано. Повертайся завтра.';

  @override
  String get factsNotAvailable => 'Цікавинок про цю країну поки немає.';

  @override
  String get factsBusy => 'Зараз забагато запитів. Спробуй за хвилину.';

  @override
  String get factsAiNote =>
      'Цікавинки пише модель ШІ на основі відомих джерел, тож вони можуть містити помилки.';

  @override
  String get menuOpen => 'Відкрити меню';

  @override
  String get menuOnBar => 'На нижній панелі';

  @override
  String get menuMore => 'Більше';

  @override
  String get menuSettings => 'Налаштування';

  @override
  String get menuChangeBar => 'Змінити панель';

  @override
  String get barTitle => 'Нижня панель';

  @override
  String get barText =>
      'Обери від 2 до 5 вкладок, які завжди будуть під рукою. Порядок змінюй, перетягуючи за ручку. Решта буде в бічному меню.';

  @override
  String barCount(int n, int max) {
    return 'На панелі ($n з $max)';
  }

  @override
  String get barSettingsNote =>
      '«Налаштування» завжди в бічному меню, щоб їх не загубити.';

  @override
  String get barReset => 'Відновити типові';

  @override
  String get barMin => 'На панелі має бути щонайменше 2 вкладки.';

  @override
  String get barMax => 'На панель вміщається щонайбільше 5 вкладок.';

  @override
  String get barDrag => 'Перетягни, щоб змінити порядок';

  @override
  String get locPickTrip => 'Обери подорож, щоб побачити, де твої супутники.';

  @override
  String get locNoTrips =>
      'У тебе ще немає подорожей. Додай подорож у вкладці «Витрати».';

  @override
  String get navTravel => 'Перельоти й поїздки';

  @override
  String get trvFlights => 'Перельоти';

  @override
  String get trvGround => 'Потяги й автобуси';

  @override
  String get trvFrom => 'Звідки';

  @override
  String get trvTo => 'Куди';

  @override
  String get trvSwap => 'Поміняти напрямок';

  @override
  String get trvDepart => 'Виліт';

  @override
  String get trvReturn => 'Повернення';

  @override
  String get trvAddReturn => 'Додати повернення';

  @override
  String get trvNoReturn => 'Без повернення';

  @override
  String trvPeople(int n) {
    return 'Пасажири: $n';
  }

  @override
  String get trvLess => 'Менше пасажирів';

  @override
  String get trvMore => 'Більше пасажирів';

  @override
  String get trvDirect => 'Лише прямі';

  @override
  String get trvSearch => 'Шукати';

  @override
  String get trvPickFirst => 'Обери, звідки й куди летиш.';

  @override
  String get trvPlaceHint => 'Місто або аеропорт';

  @override
  String get trvTypeMore => 'Введи щонайменше 2 літери.';

  @override
  String get trvNoPlaces => 'Нічого не знайдено.';

  @override
  String get trvPricesNote =>
      'Це найдешевші квитки, які мандрівники знайшли за останні дні. Актуальну ціну й наявність місць побачиш на наступній сторінці.';

  @override
  String get trvCheck => 'Переглянути';

  @override
  String get trvNonStop => 'без пересадок';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n пересадки',
      many: '$n пересадок',
      few: '$n пересадки',
      one: '1 пересадка',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h год $m хв';
  }

  @override
  String get trvNoOffers =>
      'Для цього маршруту й дат цін ще немає. Переглянь їх на Aviasales.';

  @override
  String get trvNotConfigured =>
      'Ціни на перельоти скоро з’являться в застосунку. Поки що шукай на Aviasales.';

  @override
  String get trvError => 'Не вдалося завантажити ціни. Спробуй ще раз.';

  @override
  String get trvOpenAviasales => 'Усі рейси на Aviasales';

  @override
  String get trvPartnerNote =>
      'Квитки купуєш у продавця. Якщо купиш через наше посилання, застосунок може отримати комісію, а ціна не зміниться.';

  @override
  String get trvGroundText =>
      'Розклад потягів і автобусів переглянеш у Google Maps, а квитки в Європі купиш на Omio.';

  @override
  String get trvCity => 'Місто';

  @override
  String get trvMaps => 'Розклад у Google Maps';

  @override
  String get trvOmio => 'Квитки на Omio';

  @override
  String get trvPickCities => 'Введи, звідки й куди їдеш.';

  @override
  String get navWeather => 'Погода';

  @override
  String get wxIntro => 'Прогноз для місць, де ти будеш. Додай місто й дати.';

  @override
  String get wxAdd => 'Додати місце';

  @override
  String get wxDatesHelp => 'Коли ти там будеш?';

  @override
  String get wxNoDates => 'без дат';

  @override
  String wxForecastFrom(String date) {
    return 'Прогноз з’явиться приблизно $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month у середньому: $tmax° / $tmin°, опади $rain мм';
  }

  @override
  String get wxTripOver => 'Це перебування вже минуло.';

  @override
  String get wxRemove => 'Видалити';

  @override
  String get wxChangeDates => 'Змінити дати';

  @override
  String get wxOptions => 'Параметри';

  @override
  String get wxError => 'Не вдалося завантажити погоду. Спробуй ще раз.';

  @override
  String get wxEmpty => 'Місць ще немає. Додай місто, куди їдеш.';

  @override
  String get wxSources =>
      'Прогноз: MET Norway. Середні: NASA POWER. Ліцензія CC BY 4.0.';

  @override
  String get wxLimit => 'У тебе вже 30 місць. Видали одне, щоб додати нове.';

  @override
  String get wxNoCoords => 'Для цього місця немає координат. Обери інше.';

  @override
  String get wxToday => 'сьогодні';

  @override
  String get wxSkyClear => 'сонячно';

  @override
  String get wxSkyPartly => 'мінлива хмарність';

  @override
  String get wxSkyCloudy => 'хмарно';

  @override
  String get wxSkyRain => 'дощ';

  @override
  String get wxSkySleet => 'дощ зі снігом';

  @override
  String get wxSkySnow => 'сніг';

  @override
  String get wxSkyFog => 'туман';

  @override
  String get wxSkyStorm => 'гроза';

  @override
  String get bestTitle => 'Коли найкраще їхати?';

  @override
  String get navBestTime => 'Коли їхати';

  @override
  String get bestIntro =>
      'Обери місце, і ми підкажемо найкращі місяці: погода, натовпи, ціни й розваги.';

  @override
  String get bestPick => 'Обрати місце';

  @override
  String get bestChange => 'Змінити місце';

  @override
  String get bestPrefWarm => 'Люблю спеку';

  @override
  String get bestPrefCrowds => 'Без натовпів';

  @override
  String get bestPrefBudget => 'Дешевше';

  @override
  String bestTop(String months) {
    return 'Найкраще: $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, опади $rain мм';
  }

  @override
  String get bestCrowds1 => 'мало туристів';

  @override
  String get bestCrowds2 => 'середньо туристів';

  @override
  String get bestCrowds3 => 'натовпи';

  @override
  String get bestPrices1 => 'дешево';

  @override
  String get bestPrices2 => 'середні ціни';

  @override
  String get bestPrices3 => 'дорого';

  @override
  String get bestAttr1 => 'спокійно';

  @override
  String get bestAttr2 => 'дещо відбувається';

  @override
  String get bestAttr3 => 'багато подій';

  @override
  String get bestNoAi =>
      'Оцінки натовпів, цін і подій зараз недоступні, тож рахуємо лише погоду.';

  @override
  String get bestLimit =>
      'Сьогодні ти вже перевірив багато нових місць. Натовпи й ціни повернуться завтра, зараз рахуємо лише погоду.';

  @override
  String get bestSources =>
      'Погода: середні за багато років (NASA POWER, CC BY 4.0). Натовпи, ціни й події — оцінки ШІ: перевір перед бронюванням.';
}
