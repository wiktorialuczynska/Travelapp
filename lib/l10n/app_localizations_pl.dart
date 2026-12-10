// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class LPl extends L {
  LPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMap => 'Mapa';

  @override
  String get navExpenses => 'Wydatki';

  @override
  String get navProfile => 'Profil';

  @override
  String get loginWithCode => 'Kod z e-maila';

  @override
  String get loginWithPassword => 'Hasło';

  @override
  String get loginIntroCode =>
      'Zaloguj się e-mailem. Wyślemy Ci kod do logowania, bez hasła.';

  @override
  String get loginIntroPassword =>
      'Zaloguj się e-mailem i hasłem albo załóż nowe konto.';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Hasło';

  @override
  String get newPasswordLabel => 'Nowe hasło';

  @override
  String get codeLabel => 'Kod z e-maila';

  @override
  String get sendCode => 'Wyślij kod';

  @override
  String get signIn => 'Zaloguj';

  @override
  String get createAccount => 'Załóż konto';

  @override
  String get forgotPassword => 'Nie pamiętam hasła';

  @override
  String get changeEmail => 'Zmień e-mail';

  @override
  String get back => 'Wróć';

  @override
  String codeSentTo(String email) {
    return 'Wysłaliśmy kod na $email. Wpisz go poniżej. Wiadomość może trafić do spamu.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Konto prawie gotowe. Wpisz kod, który wysłaliśmy na $email, żeby potwierdzić adres.';
  }

  @override
  String resetSentTo(String email) {
    return 'Wysłaliśmy kod na $email. Wpisz go i ustaw nowe hasło.';
  }

  @override
  String get setNewPassword => 'Ustaw nowe hasło';

  @override
  String get pleaseWait => 'Chwileczkę…';

  @override
  String get errEmail => 'Wpisz poprawny adres e-mail.';

  @override
  String get errCodeFormat => 'Wpisz kod z wiadomości (same cyfry).';

  @override
  String get errPasswordShort => 'Hasło musi mieć co najmniej 8 znaków.';

  @override
  String get errSend =>
      'Nie udało się wysłać wiadomości. Sprawdź internet i spróbuj ponownie. Nową można wysłać co minutę.';

  @override
  String get errTooManyEmails =>
      'Wysłaliśmy już za dużo wiadomości. Spróbuj ponownie za godzinę.';

  @override
  String get errCode => 'Kod jest nieprawidłowy albo wygasł. Wyślij nowy.';

  @override
  String get errWrongPassword => 'Zły e-mail albo hasło.';

  @override
  String get errEmailNotConfirmed =>
      'Ten adres nie jest jeszcze potwierdzony. Zaloguj się kodem z e-maila.';

  @override
  String get errAccountExists =>
      'Konto z tym adresem już istnieje. Zaloguj się albo użyj „Nie pamiętam hasła”.';

  @override
  String get errWeakPassword =>
      'To hasło jest za słabe. Użyj dłuższego, z cyframi lub znakami.';

  @override
  String get errGeneric => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get onbLanguageTitle => 'Wybierz język';

  @override
  String get onbLanguageText => 'Możesz go później zmienić w profilu.';

  @override
  String get onbProfileTitle => 'Jak mają Cię widzieć znajomi?';

  @override
  String get onbProfileText =>
      'Nick i zdjęcie zobaczą osoby, z którymi dzielisz wyjazdy i wydatki.';

  @override
  String get nicknameLabel => 'Nick';

  @override
  String get errNickname => 'Nick musi mieć od 1 do 40 znaków.';

  @override
  String get addPhoto => 'Dodaj zdjęcie';

  @override
  String get changePhoto => 'Zmień zdjęcie';

  @override
  String get errPhoto =>
      'Nie udało się wgrać zdjęcia. Wybierz JPG lub PNG do 2 MB.';

  @override
  String get next => 'Dalej';

  @override
  String get start => 'Zaczynamy';

  @override
  String get save => 'Zapisz';

  @override
  String get saving => 'Zapisuję…';

  @override
  String get cancel => 'Anuluj';

  @override
  String get accountSection => 'Konto';

  @override
  String get languageLabel => 'Język aplikacji';

  @override
  String get setPassword => 'Ustaw hasło';

  @override
  String get setPasswordText =>
      'Po ustawieniu hasła możesz logować się e-mailem i hasłem, bez czekania na kod.';

  @override
  String get passwordSaved => 'Hasło zapisane.';

  @override
  String get accountSaved => 'Zapisano.';

  @override
  String get errSave => 'Nie udało się zapisać. Spróbuj ponownie.';

  @override
  String get errLoad => 'Nie udało się wczytać danych.';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get signOut => 'Wyloguj';

  @override
  String get plNewPlan => 'Nowy plan';

  @override
  String get plIntro =>
      'Planer weźmie pod uwagę Twoje zainteresowania, tempo i budżet z profilu.';

  @override
  String get plDestination => 'Dokąd jedziesz?';

  @override
  String get plDestinationHint => 'np. Lizbona';

  @override
  String get plDays => 'Liczba dni';

  @override
  String get plFewerDays => 'Mniej dni';

  @override
  String get plMoreDays => 'Więcej dni';

  @override
  String get plNotes => 'Coś jeszcze? (opcjonalnie)';

  @override
  String get plNotesHint => 'np. jedziemy z dzieckiem, bez muzeów';

  @override
  String get plCreate => 'Ułóż plan';

  @override
  String get plBackToPlan => 'Wróć do planu';

  @override
  String plVersion(int version) {
    return 'Plan · wersja $version';
  }

  @override
  String plTitle(String title, String days) {
    return '$title, $days';
  }

  @override
  String plCostPerPerson(String amount) {
    return 'szac. $amount / os.';
  }

  @override
  String plDay(int n) {
    return 'Dzień $n';
  }

  @override
  String get plTips => 'Rady na drogę';

  @override
  String get plCheckHours => 'Godziny otwarcia i ceny sprawdź przed wyjazdem.';

  @override
  String get plFeedbackHint => 'Co zmienić w planie?';

  @override
  String get plRefine => 'Popraw plan';

  @override
  String plFunFact(String fact) {
    return 'Ciekawostka: $fact';
  }

  @override
  String get plWorking => 'Układam plan…';

  @override
  String get plWorkingHint => 'To zwykle trwa kilkanaście sekund.';

  @override
  String plDaysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String plOpen(String hours) {
    return 'Otwarte $hours';
  }

  @override
  String get hiddenGem => 'hidden gem';

  @override
  String get plErrDailyLimit =>
      'Na dziś wykorzystano limit planów. Spróbuj jutro.';

  @override
  String get plErrNotConfigured =>
      'Planer AI nie jest jeszcze włączony na serwerze.';

  @override
  String get plErrBusy => 'Planer jest teraz zajęty. Spróbuj za chwilę.';

  @override
  String get plErrRefused =>
      'Nie udało się ułożyć takiego planu. Zmień prośbę.';

  @override
  String get plErrUnauthorized => 'Zaloguj się ponownie.';

  @override
  String get plErrBadRequest => 'Sprawdź cel podróży i liczbę dni (1–14).';

  @override
  String get plErrOffline => 'Brak połączenia z internetem.';

  @override
  String get mapMyMap => 'Moja mapa';

  @override
  String get mapLoadError => 'Nie udało się wczytać mapy.';

  @override
  String get mapHint =>
      'Przeciągnij, żeby obrócić świat, rozsuń palce, żeby przybliżyć. Stuknij kraj, żeby go zaznaczyć.';

  @override
  String mapWorldShare(int un, int total) {
    return 'świata · $un z $total państw';
  }

  @override
  String get mapVisited => 'Byłam';

  @override
  String get mapPlanned => 'Planuję';

  @override
  String get mapNotYet => 'Jeszcze nie';

  @override
  String get mapFind => 'Znajdź kraj';

  @override
  String mapPlannedCount(int n) {
    return 'Planuję ($n)';
  }

  @override
  String mapVisitedCount(int n) {
    return 'Byłam ($n)';
  }

  @override
  String mapVisitedTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Byłam w $n krajach',
      one: 'Byłam w 1 kraju',
      zero: 'Zaznacz, gdzie byłaś',
    );
    return '$_temp0';
  }

  @override
  String get mapBeenHere => 'Byłam tu';

  @override
  String get mapRemove => 'Usuń z mapy';

  @override
  String get mapSearch => 'Szukaj kraju';

  @override
  String get mapVisitedShort => 'byłam';

  @override
  String get mapPlannedShort => 'planuję';

  @override
  String get you => 'Ty';

  @override
  String get dialogCancel => 'Anuluj';

  @override
  String get exTitle => 'Wydatki';

  @override
  String get exIntro => 'Wspólne wyjazdy i kto komu ile oddaje.';

  @override
  String get exNoTrips => 'Nie masz jeszcze wyjazdów do rozliczenia.';

  @override
  String get exNewTrip => 'Nowy wyjazd';

  @override
  String get exLoadTripsError => 'Nie udało się wczytać wyjazdów.';

  @override
  String get exSaveTripError => 'Nie udało się zapisać wyjazdu.';

  @override
  String get exTripName => 'Nazwa';

  @override
  String get exTripNameHint => 'np. Lizbona, maj';

  @override
  String get exWhoGoes => 'Kto jedzie z Tobą?';

  @override
  String get exWhoGoesHint => 'Imiona po przecinku, np. Ola, Kuba';

  @override
  String get exCreateTrip => 'Utwórz wyjazd';

  @override
  String get exNewExpense => 'Nowy wydatek';

  @override
  String get exSaveExpenseError => 'Nie udało się zapisać wydatku.';

  @override
  String get exWhat => 'Na co?';

  @override
  String get exWhatHint => 'np. Kolacja';

  @override
  String get exAmount => 'Kwota';

  @override
  String get exWhoPaid => 'Kto płacił?';

  @override
  String get exEqual => 'Po równo';

  @override
  String get exParts => 'Na części';

  @override
  String get exAllSplit => 'Wszystko rozdzielone';

  @override
  String exLeftToSplit(String amount) {
    return 'Zostało do rozdzielenia: $amount';
  }

  @override
  String exTooMuch(String amount) {
    return 'Za dużo o $amount';
  }

  @override
  String get exSaveExpense => 'Zapisz wydatek';

  @override
  String get catFood => 'Jedzenie';

  @override
  String get catLodging => 'Nocleg';

  @override
  String get catTransport => 'Transport';

  @override
  String get catTickets => 'Bilety';

  @override
  String get catShopping => 'Zakupy';

  @override
  String get catOther => 'Inne';

  @override
  String get trMarkPaid => 'Oznaczyć jako spłacone?';

  @override
  String get trPaid => 'Spłacone';

  @override
  String get trAddPerson => 'Dodaj osobę';

  @override
  String get trName => 'Imię';

  @override
  String get trAdd => 'Dodaj';

  @override
  String get trAddPersonError => 'Nie udało się dodać osoby.';

  @override
  String get trDeleteError => 'Nie udało się usunąć wydatku.';

  @override
  String get trAddExpense => 'Dodaj wydatek';

  @override
  String get trLoadError => 'Nie udało się wczytać. Spróbuj ponownie';

  @override
  String trSummary(int n, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n osoby',
      many: '$n osób',
      few: '$n osoby',
      one: '1 osoba',
    );
    return '$_temp0 · razem $total';
  }

  @override
  String get trToPay => 'Do oddania';

  @override
  String get trExpenses => 'Wydatki';

  @override
  String get trNoExpenses =>
      'Brak wydatków. Dodaj pierwszy przyciskiem na dole.';

  @override
  String trDeleteQ(String title) {
    return 'Usunąć „$title”?';
  }

  @override
  String get trDelete => 'Usuń';

  @override
  String trPaidBy(String name, String split) {
    return 'Płaci: $name · $split';
  }

  @override
  String get trEqualShort => 'po równo';

  @override
  String get trPartsShort => 'na części';

  @override
  String get trYouGet => 'Dostaniesz łącznie';

  @override
  String get trYouOwe => 'Do oddania łącznie';

  @override
  String get trBalance => 'Twoje saldo';

  @override
  String get trSettled => 'Wszystko rozliczone';

  @override
  String get prTitleSmall => 'Profil podróżnika';

  @override
  String get prTitle => 'Jak lubisz podróżować?';

  @override
  String get prInterests => 'Zainteresowania';

  @override
  String get prStyle => 'Styl';

  @override
  String prTempo(String label) {
    return 'Tempo: $label';
  }

  @override
  String prBudget(int amount) {
    return 'Budżet na dzień: $amount zł';
  }

  @override
  String get prAgeUnknown => 'Wiek: nie podano';

  @override
  String prAge(int age) {
    return 'Wiek: $age';
  }

  @override
  String get prSave => 'Zapisz preferencje';

  @override
  String get prSaved => 'Zapisano preferencje';

  @override
  String get prLoadError => 'Nie udało się wczytać profilu.';

  @override
  String get tempo1 => 'bardzo spokojne';

  @override
  String get tempo2 => 'spokojne';

  @override
  String get tempo3 => 'zrównoważone';

  @override
  String get tempo4 => 'intensywne';

  @override
  String get tempo5 => 'maraton';

  @override
  String get intFood => 'Jedzenie';

  @override
  String get intViews => 'Widoki';

  @override
  String get intHistory => 'Historia';

  @override
  String get intMuseums => 'Muzea';

  @override
  String get intNature => 'Natura';

  @override
  String get intNightlife => 'Nocne życie';

  @override
  String get intBeaches => 'Plaże';

  @override
  String get intStreetArt => 'Sztuka uliczna';

  @override
  String get styleBackpacker => 'Backpacker';

  @override
  String get styleComfort => 'Komfort';

  @override
  String get styleLuxury => 'Luksus';

  @override
  String get invEmailOptional => 'E-mail (opcjonalnie)';

  @override
  String get invEmailHelp =>
      'Podaj adres, jeśli ta osoba ma mieć dostęp do wyjazdu w aplikacji.';

  @override
  String invSent(String email) {
    return 'Zaproszenie dla $email czeka. Niech ta osoba zaloguje się w Podróżniczym tym adresem.';
  }

  @override
  String get invAlready => 'Ten adres jest już zaproszony na ten wyjazd.';

  @override
  String get invPending => 'czeka na dołączenie';

  @override
  String invCardFrom(String who, String trip) {
    return '$who zaprasza Cię na „$trip”';
  }

  @override
  String invCard(String trip) {
    return 'Zaproszenie na „$trip”';
  }

  @override
  String invCardNick(String nick) {
    return 'Twój nick na tym wyjeździe: $nick';
  }

  @override
  String get invJoin => 'Dołącz';

  @override
  String get invDecline => 'Odrzuć';

  @override
  String get membersTitle => 'Uczestnicy';

  @override
  String get exCurrency => 'Waluta';

  @override
  String get exTripCurrency => 'Waluta wyjazdu';

  @override
  String get exTripCurrencyHint => 'W niej liczymy, kto komu ile oddaje.';

  @override
  String get exRateLoading => 'Pobieram kurs…';

  @override
  String exRateSource(String date) {
    return 'Kurs EBC z $date. Możesz go zmienić, np. na kurs z karty.';
  }

  @override
  String get exRateError => 'Nie udało się pobrać kursu. Wpisz go ręcznie.';

  @override
  String exConverted(String amount) {
    return 'Razem w walucie wyjazdu: $amount';
  }

  @override
  String get exEditExpense => 'Popraw wydatek';

  @override
  String get exSaveChanges => 'Zapisz zmiany';

  @override
  String get budTitle => 'Budżet';

  @override
  String get budSet => 'Ustaw budżet wyjazdu';

  @override
  String budSpent(String spent, String budget) {
    return 'Wydane $spent z $budget';
  }

  @override
  String budLeft(String amount) {
    return 'Zostało $amount';
  }

  @override
  String budOver(String amount) {
    return 'Ponad budżet o $amount';
  }

  @override
  String get budHint => 'Na cały wyjazd, w walucie wyjazdu.';

  @override
  String get budRemove => 'Usuń budżet';

  @override
  String get budSave => 'Zapisz';

  @override
  String get budError => 'Nie udało się zapisać budżetu.';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get exportData => 'Pobierz moje dane';

  @override
  String get exportCopied =>
      'Twoje dane (plik JSON) są w schowku. Wklej je np. do notatki albo maila.';

  @override
  String get exportError => 'Nie udało się pobrać danych.';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteTitle => 'Usunąć konto na zawsze?';

  @override
  String get deleteBody =>
      'Usuniemy Twój profil, zdjęcie, mapę odwiedzonych krajów, plany podróży i wyjazdy, w których nie ma innych osób z kontem. Wspólne wyjazdy zostaną u współtowarzyszy, a Twoje wydatki zostaną w nich pod Twoim nickiem, żeby rozliczenia się zgadzały. Tego nie da się cofnąć.';

  @override
  String get deleteWord => 'USUŃ';

  @override
  String deleteTypeHint(String word) {
    return 'Wpisz $word, żeby potwierdzić';
  }

  @override
  String get deleteConfirm => 'Usuń na zawsze';

  @override
  String get deleteError => 'Nie udało się usunąć konta. Spróbuj ponownie.';

  @override
  String get deleteDone => 'Konto zostało usunięte.';

  @override
  String invMailed(String email) {
    return 'Wysłaliśmy zaproszenie na $email.';
  }

  @override
  String get invTooSoon =>
      'Zaproszenie do tej osoby wyszło przed chwilą. Spróbuj za kilka minut.';

  @override
  String get invShareTitle => 'Wyślij zaproszenie sam';

  @override
  String invShareBody(String email) {
    return 'Nie udało się wysłać maila automatycznie. Skopiuj zaproszenie i wyślij je $email, np. SMS-em albo na Messengerze.';
  }

  @override
  String invShareText(String trip, String nick, String email, String url) {
    return 'Zapraszam Cię na wyjazd „$trip” w Podróżniczym! Twój nick: $nick. Zaloguj się adresem $email tutaj: $url i dołącz jednym kliknięciem.';
  }

  @override
  String get invCopy => 'Kopiuj zaproszenie';

  @override
  String get invCopied => 'Skopiowano zaproszenie.';

  @override
  String get invResend => 'Wyślij ponownie maila';

  @override
  String invOptionsTitle(String nick) {
    return 'Zaproszenie dla $nick';
  }

  @override
  String get close => 'Zamknij';

  @override
  String get exScanReceipt => 'Skanuj paragon';

  @override
  String get exScanCamera => 'Zrób zdjęcie';

  @override
  String get exScanGallery => 'Wybierz z galerii';

  @override
  String get exScanning => 'Czytam paragon…';

  @override
  String get exScanCheck => 'Sprawdź odczytane dane przed zapisem.';

  @override
  String get exScanNotReceipt =>
      'Na zdjęciu nie widać paragonu. Spróbuj wyraźniejszego zdjęcia.';

  @override
  String get exScanLimit =>
      'Dzisiejszy limit skanów się skończył. Wpisz wydatek ręcznie.';

  @override
  String get exScanError =>
      'Nie udało się odczytać paragonu. Wpisz dane ręcznie.';

  @override
  String exScanCurrency(String currency) {
    return 'Waluta z paragonu ($currency) nie jest obsługiwana. Wpisz kwotę ręcznie.';
  }

  @override
  String get loginOr => 'albo';

  @override
  String get continueApple => 'Kontynuuj z Apple';

  @override
  String get continueGoogle => 'Kontynuuj z Google';

  @override
  String get errSocial => 'Nie udało się otworzyć logowania. Spróbuj ponownie.';

  @override
  String get mapGlobe => 'Globus';

  @override
  String get mapFlat => 'Mapa';

  @override
  String get mapScratch => 'Zdrapka';

  @override
  String get mapZoomIn => 'Przybliż';

  @override
  String get mapZoomOut => 'Oddal';

  @override
  String get locTitle => 'Gdzie jesteśmy';

  @override
  String get locOpen => 'Pokaż, gdzie jesteśmy';

  @override
  String get locNobody =>
      'Nikt jeszcze nie udostępnia lokalizacji na tym wyjeździe.';

  @override
  String get locShareCta => 'Udostępnij moją lokalizację';

  @override
  String get locConsentTitle => 'Udostępnić lokalizację?';

  @override
  String locConsentBody(String trip) {
    return 'Uczestnicy wyjazdu „$trip” zobaczą Twoją ostatnią pozycję, gdy masz otwartą aplikację. Nie zapisujemy historii tras. W każdej chwili możesz zrobić pauzę, ukryć się albo wyłączyć udostępnianie.';
  }

  @override
  String get locWhoSees => 'Kto zobaczy';

  @override
  String get locWhoSeesMine => 'Kto widzi moją lokalizację';

  @override
  String get locNoOneElse =>
      'Na razie nikt: na tym wyjeździe nie ma innych osób z kontem.';

  @override
  String get locHowLong => 'Na jak długo';

  @override
  String get locFor1Day => '1 dzień';

  @override
  String get locFor3Days => '3 dni';

  @override
  String get locForWeek => 'Tydzień';

  @override
  String get locFor2Weeks => '2 tygodnie';

  @override
  String get locShareConfirm => 'Udostępniaj';

  @override
  String locSharingUntil(String date) {
    return 'Udostępniasz do $date';
  }

  @override
  String locPausedUntil(String time) {
    return 'Pauza do $time';
  }

  @override
  String get locGhostOn => 'Tryb ducha: inni widzą tylko „ukryta”.';

  @override
  String get locPause1h => 'Pauza 1 h';

  @override
  String get locPauseTomorrow => 'Pauza do jutra';

  @override
  String get locResume => 'Wznów';

  @override
  String get locGhost => 'Tryb ducha';

  @override
  String get locStop => 'Wyłącz udostępnianie';

  @override
  String get locStopped =>
      'Udostępnianie wyłączone. Twoja pozycja została usunięta.';

  @override
  String get locStatusHidden => 'ukryta';

  @override
  String get locStatusPaused => 'pauza';

  @override
  String get locStatusWaiting => 'czeka na pozycję';

  @override
  String get locStatusOff => 'nie udostępnia';

  @override
  String get locJustNow => 'przed chwilą';

  @override
  String locMinAgo(int n) {
    return '$n min temu';
  }

  @override
  String locHoursAgo(int n) {
    return '$n godz. temu';
  }

  @override
  String locAway(String distance) {
    return '$distance od Ciebie';
  }

  @override
  String get locPermDenied =>
      'Telefon nie pozwala aplikacji używać lokalizacji. Zezwól na nią w ustawieniach i spróbuj jeszcze raz.';

  @override
  String get locServiceOff =>
      'Lokalizacja w telefonie jest wyłączona. Włącz ją i spróbuj jeszcze raz.';

  @override
  String get locOpenSettings => 'Otwórz ustawienia';

  @override
  String get locError =>
      'Nie udało się zmienić udostępniania. Spróbuj jeszcze raz.';

  @override
  String get locOnlyOpen =>
      'Pozycja wysyła się tylko wtedy, gdy aplikacja jest otwarta.';

  @override
  String get navFacts => 'Ciekawostki';

  @override
  String get factsTitle => 'Czy wiesz, że…';

  @override
  String get factsSubtitle =>
      'Ciekawostki o krajach, które odwiedzasz i planujesz.';

  @override
  String get factsPickCountry => 'Wybierz kraj';

  @override
  String get factsSearch => 'Szukaj kraju';

  @override
  String get factsShuffle => 'Losuj kraj';

  @override
  String get factsOfTheDay => 'Ciekawostka dnia';

  @override
  String get factsMore => 'Więcej ciekawostek';

  @override
  String get factsLoadError =>
      'Nie udało się wczytać ciekawostek. Spróbuj jeszcze raz.';

  @override
  String get factsDailyLimit =>
      'Na dziś wyczerpał się limit nowych krajów. Wróć jutro.';

  @override
  String get factsNotAvailable =>
      'Ciekawostki o tym kraju są jeszcze niedostępne.';

  @override
  String get factsBusy => 'Teraz jest za dużo zapytań. Spróbuj za chwilę.';

  @override
  String get factsAiNote =>
      'Ciekawostki pisze model AI na podstawie znanych źródeł, więc mogą zawierać błędy.';

  @override
  String get menuOpen => 'Otwórz menu';

  @override
  String get menuOnBar => 'Na dolnym pasku';

  @override
  String get menuMore => 'Więcej';

  @override
  String get menuSettings => 'Ustawienia';

  @override
  String get menuChangeBar => 'Zmień pasek';

  @override
  String get barTitle => 'Dolny pasek';

  @override
  String get barText =>
      'Wybierz od 2 do 5 zakładek, które mają być zawsze pod ręką. Kolejność zmienisz, przeciągając za uchwyt. Reszta będzie w menu bocznym.';

  @override
  String barCount(int n, int max) {
    return 'Na dole ($n z $max)';
  }

  @override
  String get barSettingsNote =>
      '„Ustawienia” są zawsze w menu bocznym, żeby nie dało się ich zgubić.';

  @override
  String get barReset => 'Przywróć domyślne';

  @override
  String get barMin => 'Na dole muszą zostać co najmniej 2 zakładki.';

  @override
  String get barMax => 'Na dole zmieści się najwyżej 5 zakładek.';

  @override
  String get barDrag => 'Przeciągnij, żeby zmienić kolejność';

  @override
  String get locPickTrip =>
      'Wybierz wyjazd, żeby zobaczyć, gdzie są współtowarzysze.';

  @override
  String get locNoTrips =>
      'Nie masz jeszcze wyjazdów. Dodaj wyjazd w zakładce „Wydatki”.';

  @override
  String get navTravel => 'Loty i przejazdy';

  @override
  String get trvFlights => 'Loty';

  @override
  String get trvGround => 'Pociągi i busy';

  @override
  String get trvFrom => 'Skąd';

  @override
  String get trvTo => 'Dokąd';

  @override
  String get trvSwap => 'Zamień kierunek';

  @override
  String get trvDepart => 'Wylot';

  @override
  String get trvReturn => 'Powrót';

  @override
  String get trvAddReturn => 'Dodaj powrót';

  @override
  String get trvNoReturn => 'Bez powrotu';

  @override
  String trvPeople(int n) {
    return 'Osoby: $n';
  }

  @override
  String get trvLess => 'Mniej osób';

  @override
  String get trvMore => 'Więcej osób';

  @override
  String get trvDirect => 'Bez przesiadek';

  @override
  String get trvSearch => 'Szukaj';

  @override
  String get trvPickFirst => 'Wybierz, skąd i dokąd lecisz.';

  @override
  String get trvPlaceHint => 'Miasto albo lotnisko';

  @override
  String get trvTypeMore => 'Wpisz co najmniej 2 litery.';

  @override
  String get trvNoPlaces => 'Nic nie znaleziono.';

  @override
  String get trvPricesNote =>
      'To najtańsze bilety, które podróżni znaleźli w ostatnich dniach. Aktualną cenę i wolne miejsca zobaczysz po przejściu dalej.';

  @override
  String get trvCheck => 'Sprawdź';

  @override
  String get trvNonStop => 'bez przesiadek';

  @override
  String trvStops(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przesiadki',
      many: '$n przesiadek',
      few: '$n przesiadki',
      one: '1 przesiadka',
    );
    return '$_temp0';
  }

  @override
  String trvDuration(int h, int m) {
    return '$h godz. $m min';
  }

  @override
  String get trvNoOffers =>
      'Nie mamy jeszcze cen dla tej trasy i dat. Sprawdź je na Aviasales.';

  @override
  String get trvNotConfigured =>
      'Ceny lotów pojawią się w aplikacji wkrótce. Na razie wyszukasz loty na Aviasales.';

  @override
  String get trvError => 'Nie udało się pobrać cen. Spróbuj jeszcze raz.';

  @override
  String get trvOpenAviasales => 'Wszystkie loty na Aviasales';

  @override
  String get trvPartnerNote =>
      'Bilety kupujesz u sprzedawcy. Gdy kupisz przez nasz link, aplikacja może dostać prowizję, a cena się nie zmienia.';

  @override
  String get trvGroundText =>
      'Rozkład pociągów i autobusów sprawdzisz w Mapach Google, a bilety w Europie kupisz w Omio.';

  @override
  String get trvCity => 'Miasto';

  @override
  String get trvMaps => 'Rozkład w Mapach Google';

  @override
  String get trvOmio => 'Bilety w Omio';

  @override
  String get trvPickCities => 'Wpisz, skąd i dokąd jedziesz.';

  @override
  String get navWeather => 'Pogoda';

  @override
  String get wxIntro =>
      'Prognoza dla miejsc, w których będziesz. Dodaj miasto i daty pobytu.';

  @override
  String get wxAdd => 'Dodaj miejsce';

  @override
  String get wxDatesHelp => 'Kiedy tam będziesz?';

  @override
  String get wxNoDates => 'bez dat';

  @override
  String wxForecastFrom(String date) {
    return 'Prognoza pojawi się ok. $date.';
  }

  @override
  String wxClimate(String month, int tmax, int tmin, int rain) {
    return '$month średnio: $tmax° / $tmin°, opady $rain mm';
  }

  @override
  String get wxTripOver => 'Ten pobyt już minął.';

  @override
  String get wxRemove => 'Usuń';

  @override
  String get wxChangeDates => 'Zmień daty';

  @override
  String get wxOptions => 'Opcje miejsca';

  @override
  String get wxError => 'Nie udało się pobrać pogody. Spróbuj jeszcze raz.';

  @override
  String get wxEmpty =>
      'Nie masz jeszcze miejsc. Dodaj miasto, do którego jedziesz.';

  @override
  String get wxSources =>
      'Prognoza: MET Norway. Średnie: NASA POWER. Licencja CC BY 4.0.';

  @override
  String get wxLimit => 'Masz już 30 miejsc. Usuń któreś, żeby dodać nowe.';

  @override
  String get wxNoCoords =>
      'Dla tego miejsca nie mamy współrzędnych. Wybierz inne z listy.';

  @override
  String get wxToday => 'dziś';

  @override
  String get wxSkyClear => 'słonecznie';

  @override
  String get wxSkyPartly => 'częściowe zachmurzenie';

  @override
  String get wxSkyCloudy => 'pochmurno';

  @override
  String get wxSkyRain => 'deszcz';

  @override
  String get wxSkySleet => 'deszcz ze śniegiem';

  @override
  String get wxSkySnow => 'śnieg';

  @override
  String get wxSkyFog => 'mgła';

  @override
  String get wxSkyStorm => 'burza';

  @override
  String get bestTitle => 'Kiedy najlepiej jechać?';

  @override
  String get navBestTime => 'Kiedy jechać?';

  @override
  String get bestIntro =>
      'Wybierz miejsce, a podpowiemy, w których miesiącach jest tam najlepiej: pogoda, tłumy, ceny i atrakcje.';

  @override
  String get bestPick => 'Wybierz miejsce';

  @override
  String get bestChange => 'Zmień miejsce';

  @override
  String get bestPrefWarm => 'Lubię upał';

  @override
  String get bestPrefCrowds => 'Bez tłumów';

  @override
  String get bestPrefBudget => 'Taniej';

  @override
  String bestTop(String months) {
    return 'Najlepiej: $months';
  }

  @override
  String bestWeather(int tmax, int tmin, int rain) {
    return '$tmax° / $tmin°, opady $rain mm';
  }

  @override
  String get bestCrowds1 => 'mało turystów';

  @override
  String get bestCrowds2 => 'średnio turystów';

  @override
  String get bestCrowds3 => 'tłumy';

  @override
  String get bestPrices1 => 'tanio';

  @override
  String get bestPrices2 => 'średnie ceny';

  @override
  String get bestPrices3 => 'drogo';

  @override
  String get bestAttr1 => 'spokojnie';

  @override
  String get bestAttr2 => 'coś się dzieje';

  @override
  String get bestAttr3 => 'dużo się dzieje';

  @override
  String get bestNoAi =>
      'Oceny tłumów, cen i atrakcji są chwilowo niedostępne, więc liczymy tylko pogodę.';

  @override
  String get bestLimit =>
      'Dziś sprawdzono już dużo nowych miejsc. Oceny tłumów i cen wrócą jutro, teraz liczymy tylko pogodę.';

  @override
  String get bestSources =>
      'Pogoda: średnie z wielu lat (NASA POWER, CC BY 4.0). Tłumy, ceny i atrakcje to szacunki AI: sprawdź przed rezerwacją.';
}
