import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_uk.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of L
/// returned by `L.of(context)`.
///
/// Applications need to include `L.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: L.localizationsDelegates,
///   supportedLocales: L.supportedLocales,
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
/// be consistent with the languages listed in the L.supportedLocales
/// property.
abstract class L {
  L(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static L of(BuildContext context) {
    return Localizations.of<L>(context, L)!;
  }

  static const LocalizationsDelegate<L> delegate = _LDelegate();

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pl'),
    Locale('uk'),
  ];

  /// No description provided for @appName.
  ///
  /// In pl, this message translates to:
  /// **'Podróżniczy'**
  String get appName;

  /// No description provided for @navPlan.
  ///
  /// In pl, this message translates to:
  /// **'Plan'**
  String get navPlan;

  /// No description provided for @navMap.
  ///
  /// In pl, this message translates to:
  /// **'Mapa'**
  String get navMap;

  /// No description provided for @navExpenses.
  ///
  /// In pl, this message translates to:
  /// **'Wydatki'**
  String get navExpenses;

  /// No description provided for @navProfile.
  ///
  /// In pl, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @loginWithCode.
  ///
  /// In pl, this message translates to:
  /// **'Kod z e-maila'**
  String get loginWithCode;

  /// No description provided for @loginWithPassword.
  ///
  /// In pl, this message translates to:
  /// **'Hasło'**
  String get loginWithPassword;

  /// No description provided for @loginIntroCode.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się e-mailem. Wyślemy Ci kod do logowania, bez hasła.'**
  String get loginIntroCode;

  /// No description provided for @loginIntroPassword.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się e-mailem i hasłem albo załóż nowe konto.'**
  String get loginIntroPassword;

  /// No description provided for @emailLabel.
  ///
  /// In pl, this message translates to:
  /// **'E-mail'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In pl, this message translates to:
  /// **'Hasło'**
  String get passwordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nowe hasło'**
  String get newPasswordLabel;

  /// No description provided for @codeLabel.
  ///
  /// In pl, this message translates to:
  /// **'Kod z e-maila'**
  String get codeLabel;

  /// No description provided for @sendCode.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij kod'**
  String get sendCode;

  /// No description provided for @signIn.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In pl, this message translates to:
  /// **'Załóż konto'**
  String get createAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In pl, this message translates to:
  /// **'Nie pamiętam hasła'**
  String get forgotPassword;

  /// No description provided for @changeEmail.
  ///
  /// In pl, this message translates to:
  /// **'Zmień e-mail'**
  String get changeEmail;

  /// No description provided for @back.
  ///
  /// In pl, this message translates to:
  /// **'Wróć'**
  String get back;

  /// No description provided for @codeSentTo.
  ///
  /// In pl, this message translates to:
  /// **'Wysłaliśmy kod na {email}. Wpisz go poniżej. Wiadomość może trafić do spamu.'**
  String codeSentTo(String email);

  /// No description provided for @confirmSignupTo.
  ///
  /// In pl, this message translates to:
  /// **'Konto prawie gotowe. Wpisz kod, który wysłaliśmy na {email}, żeby potwierdzić adres.'**
  String confirmSignupTo(String email);

  /// No description provided for @resetSentTo.
  ///
  /// In pl, this message translates to:
  /// **'Wysłaliśmy kod na {email}. Wpisz go i ustaw nowe hasło.'**
  String resetSentTo(String email);

  /// No description provided for @setNewPassword.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw nowe hasło'**
  String get setNewPassword;

  /// No description provided for @pleaseWait.
  ///
  /// In pl, this message translates to:
  /// **'Chwileczkę…'**
  String get pleaseWait;

  /// No description provided for @errEmail.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz poprawny adres e-mail.'**
  String get errEmail;

  /// No description provided for @errCodeFormat.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz kod z wiadomości (same cyfry).'**
  String get errCodeFormat;

  /// No description provided for @errPasswordShort.
  ///
  /// In pl, this message translates to:
  /// **'Hasło musi mieć co najmniej 8 znaków.'**
  String get errPasswordShort;

  /// No description provided for @errSend.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wysłać wiadomości. Sprawdź internet i spróbuj ponownie. Nową można wysłać co minutę.'**
  String get errSend;

  /// No description provided for @errTooManyEmails.
  ///
  /// In pl, this message translates to:
  /// **'Wysłaliśmy już za dużo wiadomości. Spróbuj ponownie za godzinę.'**
  String get errTooManyEmails;

  /// No description provided for @errCode.
  ///
  /// In pl, this message translates to:
  /// **'Kod jest nieprawidłowy albo wygasł. Wyślij nowy.'**
  String get errCode;

  /// No description provided for @errWrongPassword.
  ///
  /// In pl, this message translates to:
  /// **'Zły e-mail albo hasło.'**
  String get errWrongPassword;

  /// No description provided for @errEmailNotConfirmed.
  ///
  /// In pl, this message translates to:
  /// **'Ten adres nie jest jeszcze potwierdzony. Zaloguj się kodem z e-maila.'**
  String get errEmailNotConfirmed;

  /// No description provided for @errAccountExists.
  ///
  /// In pl, this message translates to:
  /// **'Konto z tym adresem już istnieje. Zaloguj się albo użyj „Nie pamiętam hasła”.'**
  String get errAccountExists;

  /// No description provided for @errWeakPassword.
  ///
  /// In pl, this message translates to:
  /// **'To hasło jest za słabe. Użyj dłuższego, z cyframi lub znakami.'**
  String get errWeakPassword;

  /// No description provided for @errGeneric.
  ///
  /// In pl, this message translates to:
  /// **'Coś poszło nie tak. Spróbuj ponownie.'**
  String get errGeneric;

  /// No description provided for @onbLanguageTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz język'**
  String get onbLanguageTitle;

  /// No description provided for @onbLanguageText.
  ///
  /// In pl, this message translates to:
  /// **'Możesz go później zmienić w profilu.'**
  String get onbLanguageText;

  /// No description provided for @onbProfileTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak mają Cię widzieć znajomi?'**
  String get onbProfileTitle;

  /// No description provided for @onbProfileText.
  ///
  /// In pl, this message translates to:
  /// **'Nick i zdjęcie zobaczą osoby, z którymi dzielisz wyjazdy i wydatki.'**
  String get onbProfileText;

  /// No description provided for @nicknameLabel.
  ///
  /// In pl, this message translates to:
  /// **'Nick'**
  String get nicknameLabel;

  /// No description provided for @errNickname.
  ///
  /// In pl, this message translates to:
  /// **'Nick musi mieć od 1 do 40 znaków.'**
  String get errNickname;

  /// No description provided for @addPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj zdjęcie'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In pl, this message translates to:
  /// **'Zmień zdjęcie'**
  String get changePhoto;

  /// No description provided for @errPhoto.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wgrać zdjęcia. Wybierz JPG lub PNG do 2 MB.'**
  String get errPhoto;

  /// No description provided for @next.
  ///
  /// In pl, this message translates to:
  /// **'Dalej'**
  String get next;

  /// No description provided for @start.
  ///
  /// In pl, this message translates to:
  /// **'Zaczynamy'**
  String get start;

  /// No description provided for @save.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In pl, this message translates to:
  /// **'Zapisuję…'**
  String get saving;

  /// No description provided for @cancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get cancel;

  /// No description provided for @accountSection.
  ///
  /// In pl, this message translates to:
  /// **'Konto'**
  String get accountSection;

  /// No description provided for @languageLabel.
  ///
  /// In pl, this message translates to:
  /// **'Język aplikacji'**
  String get languageLabel;

  /// No description provided for @setPassword.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw hasło'**
  String get setPassword;

  /// No description provided for @setPasswordText.
  ///
  /// In pl, this message translates to:
  /// **'Po ustawieniu hasła możesz logować się e-mailem i hasłem, bez czekania na kod.'**
  String get setPasswordText;

  /// No description provided for @passwordSaved.
  ///
  /// In pl, this message translates to:
  /// **'Hasło zapisane.'**
  String get passwordSaved;

  /// No description provided for @accountSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano.'**
  String get accountSaved;

  /// No description provided for @errSave.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać. Spróbuj ponownie.'**
  String get errSave;

  /// No description provided for @errLoad.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać danych.'**
  String get errLoad;

  /// No description provided for @retry.
  ///
  /// In pl, this message translates to:
  /// **'Spróbuj ponownie'**
  String get retry;

  /// No description provided for @signOut.
  ///
  /// In pl, this message translates to:
  /// **'Wyloguj'**
  String get signOut;

  /// No description provided for @plNewPlan.
  ///
  /// In pl, this message translates to:
  /// **'Nowy plan'**
  String get plNewPlan;

  /// No description provided for @plIntro.
  ///
  /// In pl, this message translates to:
  /// **'Planer weźmie pod uwagę Twoje zainteresowania, tempo i budżet z profilu.'**
  String get plIntro;

  /// No description provided for @plDestination.
  ///
  /// In pl, this message translates to:
  /// **'Dokąd jedziesz?'**
  String get plDestination;

  /// No description provided for @plDestinationHint.
  ///
  /// In pl, this message translates to:
  /// **'np. Lizbona'**
  String get plDestinationHint;

  /// No description provided for @plDays.
  ///
  /// In pl, this message translates to:
  /// **'Liczba dni'**
  String get plDays;

  /// No description provided for @plFewerDays.
  ///
  /// In pl, this message translates to:
  /// **'Mniej dni'**
  String get plFewerDays;

  /// No description provided for @plMoreDays.
  ///
  /// In pl, this message translates to:
  /// **'Więcej dni'**
  String get plMoreDays;

  /// No description provided for @plNotes.
  ///
  /// In pl, this message translates to:
  /// **'Coś jeszcze? (opcjonalnie)'**
  String get plNotes;

  /// No description provided for @plNotesHint.
  ///
  /// In pl, this message translates to:
  /// **'np. jedziemy z dzieckiem, bez muzeów'**
  String get plNotesHint;

  /// No description provided for @plCreate.
  ///
  /// In pl, this message translates to:
  /// **'Ułóż plan'**
  String get plCreate;

  /// No description provided for @plBackToPlan.
  ///
  /// In pl, this message translates to:
  /// **'Wróć do planu'**
  String get plBackToPlan;

  /// No description provided for @plVersion.
  ///
  /// In pl, this message translates to:
  /// **'Plan · wersja {version}'**
  String plVersion(int version);

  /// No description provided for @plTitle.
  ///
  /// In pl, this message translates to:
  /// **'{title}, {days}'**
  String plTitle(String title, String days);

  /// No description provided for @plCostPerPerson.
  ///
  /// In pl, this message translates to:
  /// **'szac. {amount} / os.'**
  String plCostPerPerson(String amount);

  /// No description provided for @plDay.
  ///
  /// In pl, this message translates to:
  /// **'Dzień {n}'**
  String plDay(int n);

  /// No description provided for @plTips.
  ///
  /// In pl, this message translates to:
  /// **'Rady na drogę'**
  String get plTips;

  /// No description provided for @plCheckHours.
  ///
  /// In pl, this message translates to:
  /// **'Godziny otwarcia i ceny sprawdź przed wyjazdem.'**
  String get plCheckHours;

  /// No description provided for @plFeedbackHint.
  ///
  /// In pl, this message translates to:
  /// **'Co zmienić w planie?'**
  String get plFeedbackHint;

  /// No description provided for @plRefine.
  ///
  /// In pl, this message translates to:
  /// **'Popraw plan'**
  String get plRefine;

  /// No description provided for @plFunFact.
  ///
  /// In pl, this message translates to:
  /// **'Ciekawostka: {fact}'**
  String plFunFact(String fact);

  /// No description provided for @plWorking.
  ///
  /// In pl, this message translates to:
  /// **'Układam plan…'**
  String get plWorking;

  /// No description provided for @plWorkingHint.
  ///
  /// In pl, this message translates to:
  /// **'To zwykle trwa kilkanaście sekund.'**
  String get plWorkingHint;

  /// No description provided for @plDaysCount.
  ///
  /// In pl, this message translates to:
  /// **'{n, plural, =1{1 dzień} other{{n} dni}}'**
  String plDaysCount(int n);

  /// No description provided for @plOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwarte {hours}'**
  String plOpen(String hours);

  /// No description provided for @hiddenGem.
  ///
  /// In pl, this message translates to:
  /// **'hidden gem'**
  String get hiddenGem;

  /// No description provided for @plErrDailyLimit.
  ///
  /// In pl, this message translates to:
  /// **'Na dziś wykorzystano limit planów. Spróbuj jutro.'**
  String get plErrDailyLimit;

  /// No description provided for @plErrNotConfigured.
  ///
  /// In pl, this message translates to:
  /// **'Planer AI nie jest jeszcze włączony na serwerze.'**
  String get plErrNotConfigured;

  /// No description provided for @plErrBusy.
  ///
  /// In pl, this message translates to:
  /// **'Planer jest teraz zajęty. Spróbuj za chwilę.'**
  String get plErrBusy;

  /// No description provided for @plErrRefused.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się ułożyć takiego planu. Zmień prośbę.'**
  String get plErrRefused;

  /// No description provided for @plErrUnauthorized.
  ///
  /// In pl, this message translates to:
  /// **'Zaloguj się ponownie.'**
  String get plErrUnauthorized;

  /// No description provided for @plErrBadRequest.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź cel podróży i liczbę dni (1–14).'**
  String get plErrBadRequest;

  /// No description provided for @plErrOffline.
  ///
  /// In pl, this message translates to:
  /// **'Brak połączenia z internetem.'**
  String get plErrOffline;

  /// No description provided for @mapMyMap.
  ///
  /// In pl, this message translates to:
  /// **'Moja mapa'**
  String get mapMyMap;

  /// No description provided for @mapLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać mapy.'**
  String get mapLoadError;

  /// No description provided for @mapHint.
  ///
  /// In pl, this message translates to:
  /// **'Przeciągnij, żeby obrócić świat, rozsuń palce, żeby przybliżyć. Stuknij kraj, żeby go zaznaczyć.'**
  String get mapHint;

  /// No description provided for @mapWorldShare.
  ///
  /// In pl, this message translates to:
  /// **'świata · {un} z {total} państw'**
  String mapWorldShare(int un, int total);

  /// No description provided for @mapVisited.
  ///
  /// In pl, this message translates to:
  /// **'Byłam'**
  String get mapVisited;

  /// No description provided for @mapPlanned.
  ///
  /// In pl, this message translates to:
  /// **'Planuję'**
  String get mapPlanned;

  /// No description provided for @mapNotYet.
  ///
  /// In pl, this message translates to:
  /// **'Jeszcze nie'**
  String get mapNotYet;

  /// No description provided for @mapFind.
  ///
  /// In pl, this message translates to:
  /// **'Znajdź kraj'**
  String get mapFind;

  /// No description provided for @mapPlannedCount.
  ///
  /// In pl, this message translates to:
  /// **'Planuję ({n})'**
  String mapPlannedCount(int n);

  /// No description provided for @mapVisitedCount.
  ///
  /// In pl, this message translates to:
  /// **'Byłam ({n})'**
  String mapVisitedCount(int n);

  /// No description provided for @mapVisitedTitle.
  ///
  /// In pl, this message translates to:
  /// **'{n, plural, =0{Zaznacz, gdzie byłaś} =1{Byłam w 1 kraju} other{Byłam w {n} krajach}}'**
  String mapVisitedTitle(int n);

  /// No description provided for @mapBeenHere.
  ///
  /// In pl, this message translates to:
  /// **'Byłam tu'**
  String get mapBeenHere;

  /// No description provided for @mapRemove.
  ///
  /// In pl, this message translates to:
  /// **'Usuń z mapy'**
  String get mapRemove;

  /// No description provided for @mapSearch.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj kraju'**
  String get mapSearch;

  /// No description provided for @mapVisitedShort.
  ///
  /// In pl, this message translates to:
  /// **'byłam'**
  String get mapVisitedShort;

  /// No description provided for @mapPlannedShort.
  ///
  /// In pl, this message translates to:
  /// **'planuję'**
  String get mapPlannedShort;

  /// No description provided for @you.
  ///
  /// In pl, this message translates to:
  /// **'Ty'**
  String get you;

  /// No description provided for @dialogCancel.
  ///
  /// In pl, this message translates to:
  /// **'Anuluj'**
  String get dialogCancel;

  /// No description provided for @exTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wydatki'**
  String get exTitle;

  /// No description provided for @exIntro.
  ///
  /// In pl, this message translates to:
  /// **'Wspólne wyjazdy i kto komu ile oddaje.'**
  String get exIntro;

  /// No description provided for @exNoTrips.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze wyjazdów do rozliczenia.'**
  String get exNoTrips;

  /// No description provided for @exNewTrip.
  ///
  /// In pl, this message translates to:
  /// **'Nowy wyjazd'**
  String get exNewTrip;

  /// No description provided for @exLoadTripsError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać wyjazdów.'**
  String get exLoadTripsError;

  /// No description provided for @exSaveTripError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać wyjazdu.'**
  String get exSaveTripError;

  /// No description provided for @exTripName.
  ///
  /// In pl, this message translates to:
  /// **'Nazwa'**
  String get exTripName;

  /// No description provided for @exTripNameHint.
  ///
  /// In pl, this message translates to:
  /// **'np. Lizbona, maj'**
  String get exTripNameHint;

  /// No description provided for @exWhoGoes.
  ///
  /// In pl, this message translates to:
  /// **'Kto jedzie z Tobą?'**
  String get exWhoGoes;

  /// No description provided for @exWhoGoesHint.
  ///
  /// In pl, this message translates to:
  /// **'Imiona po przecinku, np. Ola, Kuba'**
  String get exWhoGoesHint;

  /// No description provided for @exCreateTrip.
  ///
  /// In pl, this message translates to:
  /// **'Utwórz wyjazd'**
  String get exCreateTrip;

  /// No description provided for @exNewExpense.
  ///
  /// In pl, this message translates to:
  /// **'Nowy wydatek'**
  String get exNewExpense;

  /// No description provided for @exSaveExpenseError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać wydatku.'**
  String get exSaveExpenseError;

  /// No description provided for @exWhat.
  ///
  /// In pl, this message translates to:
  /// **'Na co?'**
  String get exWhat;

  /// No description provided for @exWhatHint.
  ///
  /// In pl, this message translates to:
  /// **'np. Kolacja'**
  String get exWhatHint;

  /// No description provided for @exAmount.
  ///
  /// In pl, this message translates to:
  /// **'Kwota'**
  String get exAmount;

  /// No description provided for @exWhoPaid.
  ///
  /// In pl, this message translates to:
  /// **'Kto płacił?'**
  String get exWhoPaid;

  /// No description provided for @exEqual.
  ///
  /// In pl, this message translates to:
  /// **'Po równo'**
  String get exEqual;

  /// No description provided for @exParts.
  ///
  /// In pl, this message translates to:
  /// **'Na części'**
  String get exParts;

  /// No description provided for @exAllSplit.
  ///
  /// In pl, this message translates to:
  /// **'Wszystko rozdzielone'**
  String get exAllSplit;

  /// No description provided for @exLeftToSplit.
  ///
  /// In pl, this message translates to:
  /// **'Zostało do rozdzielenia: {amount}'**
  String exLeftToSplit(String amount);

  /// No description provided for @exTooMuch.
  ///
  /// In pl, this message translates to:
  /// **'Za dużo o {amount}'**
  String exTooMuch(String amount);

  /// No description provided for @exSaveExpense.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz wydatek'**
  String get exSaveExpense;

  /// No description provided for @catFood.
  ///
  /// In pl, this message translates to:
  /// **'Jedzenie'**
  String get catFood;

  /// No description provided for @catLodging.
  ///
  /// In pl, this message translates to:
  /// **'Nocleg'**
  String get catLodging;

  /// No description provided for @catTransport.
  ///
  /// In pl, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catTickets.
  ///
  /// In pl, this message translates to:
  /// **'Bilety'**
  String get catTickets;

  /// No description provided for @catShopping.
  ///
  /// In pl, this message translates to:
  /// **'Zakupy'**
  String get catShopping;

  /// No description provided for @catOther.
  ///
  /// In pl, this message translates to:
  /// **'Inne'**
  String get catOther;

  /// No description provided for @trMarkPaid.
  ///
  /// In pl, this message translates to:
  /// **'Oznaczyć jako spłacone?'**
  String get trMarkPaid;

  /// No description provided for @trPaid.
  ///
  /// In pl, this message translates to:
  /// **'Spłacone'**
  String get trPaid;

  /// No description provided for @trAddPerson.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj osobę'**
  String get trAddPerson;

  /// No description provided for @trName.
  ///
  /// In pl, this message translates to:
  /// **'Imię'**
  String get trName;

  /// No description provided for @trAdd.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj'**
  String get trAdd;

  /// No description provided for @trAddPersonError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się dodać osoby.'**
  String get trAddPersonError;

  /// No description provided for @trDeleteError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć wydatku.'**
  String get trDeleteError;

  /// No description provided for @trAddExpense.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj wydatek'**
  String get trAddExpense;

  /// No description provided for @trLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać. Spróbuj ponownie'**
  String get trLoadError;

  /// No description provided for @trSummary.
  ///
  /// In pl, this message translates to:
  /// **'{n, plural, =1{1 osoba} few{{n} osoby} many{{n} osób} other{{n} osoby}} · razem {total}'**
  String trSummary(int n, String total);

  /// No description provided for @trToPay.
  ///
  /// In pl, this message translates to:
  /// **'Do oddania'**
  String get trToPay;

  /// No description provided for @trExpenses.
  ///
  /// In pl, this message translates to:
  /// **'Wydatki'**
  String get trExpenses;

  /// No description provided for @trNoExpenses.
  ///
  /// In pl, this message translates to:
  /// **'Brak wydatków. Dodaj pierwszy przyciskiem na dole.'**
  String get trNoExpenses;

  /// No description provided for @trDeleteQ.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć „{title}”?'**
  String trDeleteQ(String title);

  /// No description provided for @trDelete.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get trDelete;

  /// No description provided for @trPaidBy.
  ///
  /// In pl, this message translates to:
  /// **'Płaci: {name} · {split}'**
  String trPaidBy(String name, String split);

  /// No description provided for @trEqualShort.
  ///
  /// In pl, this message translates to:
  /// **'po równo'**
  String get trEqualShort;

  /// No description provided for @trPartsShort.
  ///
  /// In pl, this message translates to:
  /// **'na części'**
  String get trPartsShort;

  /// No description provided for @trYouGet.
  ///
  /// In pl, this message translates to:
  /// **'Dostaniesz łącznie'**
  String get trYouGet;

  /// No description provided for @trYouOwe.
  ///
  /// In pl, this message translates to:
  /// **'Do oddania łącznie'**
  String get trYouOwe;

  /// No description provided for @trBalance.
  ///
  /// In pl, this message translates to:
  /// **'Twoje saldo'**
  String get trBalance;

  /// No description provided for @trSettled.
  ///
  /// In pl, this message translates to:
  /// **'Wszystko rozliczone'**
  String get trSettled;

  /// No description provided for @prTitleSmall.
  ///
  /// In pl, this message translates to:
  /// **'Profil podróżnika'**
  String get prTitleSmall;

  /// No description provided for @prTitle.
  ///
  /// In pl, this message translates to:
  /// **'Jak lubisz podróżować?'**
  String get prTitle;

  /// No description provided for @prInterests.
  ///
  /// In pl, this message translates to:
  /// **'Zainteresowania'**
  String get prInterests;

  /// No description provided for @prStyle.
  ///
  /// In pl, this message translates to:
  /// **'Styl'**
  String get prStyle;

  /// No description provided for @prTempo.
  ///
  /// In pl, this message translates to:
  /// **'Tempo: {label}'**
  String prTempo(String label);

  /// No description provided for @prBudget.
  ///
  /// In pl, this message translates to:
  /// **'Budżet na dzień: {amount} zł'**
  String prBudget(int amount);

  /// No description provided for @prAgeUnknown.
  ///
  /// In pl, this message translates to:
  /// **'Wiek: nie podano'**
  String get prAgeUnknown;

  /// No description provided for @prAge.
  ///
  /// In pl, this message translates to:
  /// **'Wiek: {age}'**
  String prAge(int age);

  /// No description provided for @prSave.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz preferencje'**
  String get prSave;

  /// No description provided for @prSaved.
  ///
  /// In pl, this message translates to:
  /// **'Zapisano preferencje'**
  String get prSaved;

  /// No description provided for @prLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać profilu.'**
  String get prLoadError;

  /// No description provided for @tempo1.
  ///
  /// In pl, this message translates to:
  /// **'bardzo spokojne'**
  String get tempo1;

  /// No description provided for @tempo2.
  ///
  /// In pl, this message translates to:
  /// **'spokojne'**
  String get tempo2;

  /// No description provided for @tempo3.
  ///
  /// In pl, this message translates to:
  /// **'zrównoważone'**
  String get tempo3;

  /// No description provided for @tempo4.
  ///
  /// In pl, this message translates to:
  /// **'intensywne'**
  String get tempo4;

  /// No description provided for @tempo5.
  ///
  /// In pl, this message translates to:
  /// **'maraton'**
  String get tempo5;

  /// No description provided for @intFood.
  ///
  /// In pl, this message translates to:
  /// **'Jedzenie'**
  String get intFood;

  /// No description provided for @intViews.
  ///
  /// In pl, this message translates to:
  /// **'Widoki'**
  String get intViews;

  /// No description provided for @intHistory.
  ///
  /// In pl, this message translates to:
  /// **'Historia'**
  String get intHistory;

  /// No description provided for @intMuseums.
  ///
  /// In pl, this message translates to:
  /// **'Muzea'**
  String get intMuseums;

  /// No description provided for @intNature.
  ///
  /// In pl, this message translates to:
  /// **'Natura'**
  String get intNature;

  /// No description provided for @intNightlife.
  ///
  /// In pl, this message translates to:
  /// **'Nocne życie'**
  String get intNightlife;

  /// No description provided for @intBeaches.
  ///
  /// In pl, this message translates to:
  /// **'Plaże'**
  String get intBeaches;

  /// No description provided for @intStreetArt.
  ///
  /// In pl, this message translates to:
  /// **'Sztuka uliczna'**
  String get intStreetArt;

  /// No description provided for @styleBackpacker.
  ///
  /// In pl, this message translates to:
  /// **'Backpacker'**
  String get styleBackpacker;

  /// No description provided for @styleComfort.
  ///
  /// In pl, this message translates to:
  /// **'Komfort'**
  String get styleComfort;

  /// No description provided for @styleLuxury.
  ///
  /// In pl, this message translates to:
  /// **'Luksus'**
  String get styleLuxury;

  /// No description provided for @invEmailOptional.
  ///
  /// In pl, this message translates to:
  /// **'E-mail (opcjonalnie)'**
  String get invEmailOptional;

  /// No description provided for @invEmailHelp.
  ///
  /// In pl, this message translates to:
  /// **'Podaj adres, jeśli ta osoba ma mieć dostęp do wyjazdu w aplikacji.'**
  String get invEmailHelp;

  /// No description provided for @invSent.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenie dla {email} czeka. Niech ta osoba zaloguje się w Podróżniczym tym adresem.'**
  String invSent(String email);

  /// No description provided for @invAlready.
  ///
  /// In pl, this message translates to:
  /// **'Ten adres jest już zaproszony na ten wyjazd.'**
  String get invAlready;

  /// No description provided for @invPending.
  ///
  /// In pl, this message translates to:
  /// **'czeka na dołączenie'**
  String get invPending;

  /// No description provided for @invCardFrom.
  ///
  /// In pl, this message translates to:
  /// **'{who} zaprasza Cię na „{trip}”'**
  String invCardFrom(String who, String trip);

  /// No description provided for @invCard.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenie na „{trip}”'**
  String invCard(String trip);

  /// No description provided for @invCardNick.
  ///
  /// In pl, this message translates to:
  /// **'Twój nick na tym wyjeździe: {nick}'**
  String invCardNick(String nick);

  /// No description provided for @invJoin.
  ///
  /// In pl, this message translates to:
  /// **'Dołącz'**
  String get invJoin;

  /// No description provided for @invDecline.
  ///
  /// In pl, this message translates to:
  /// **'Odrzuć'**
  String get invDecline;

  /// No description provided for @membersTitle.
  ///
  /// In pl, this message translates to:
  /// **'Uczestnicy'**
  String get membersTitle;

  /// No description provided for @exCurrency.
  ///
  /// In pl, this message translates to:
  /// **'Waluta'**
  String get exCurrency;

  /// No description provided for @exTripCurrency.
  ///
  /// In pl, this message translates to:
  /// **'Waluta wyjazdu'**
  String get exTripCurrency;

  /// No description provided for @exTripCurrencyHint.
  ///
  /// In pl, this message translates to:
  /// **'W niej liczymy, kto komu ile oddaje.'**
  String get exTripCurrencyHint;

  /// No description provided for @exRateLoading.
  ///
  /// In pl, this message translates to:
  /// **'Pobieram kurs…'**
  String get exRateLoading;

  /// No description provided for @exRateSource.
  ///
  /// In pl, this message translates to:
  /// **'Kurs EBC z {date}. Możesz go zmienić, np. na kurs z karty.'**
  String exRateSource(String date);

  /// No description provided for @exRateError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać kursu. Wpisz go ręcznie.'**
  String get exRateError;

  /// No description provided for @exConverted.
  ///
  /// In pl, this message translates to:
  /// **'Razem w walucie wyjazdu: {amount}'**
  String exConverted(String amount);

  /// No description provided for @exEditExpense.
  ///
  /// In pl, this message translates to:
  /// **'Popraw wydatek'**
  String get exEditExpense;

  /// No description provided for @exSaveChanges.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz zmiany'**
  String get exSaveChanges;

  /// No description provided for @budTitle.
  ///
  /// In pl, this message translates to:
  /// **'Budżet'**
  String get budTitle;

  /// No description provided for @budSet.
  ///
  /// In pl, this message translates to:
  /// **'Ustaw budżet wyjazdu'**
  String get budSet;

  /// No description provided for @budSpent.
  ///
  /// In pl, this message translates to:
  /// **'Wydane {spent} z {budget}'**
  String budSpent(String spent, String budget);

  /// No description provided for @budLeft.
  ///
  /// In pl, this message translates to:
  /// **'Zostało {amount}'**
  String budLeft(String amount);

  /// No description provided for @budOver.
  ///
  /// In pl, this message translates to:
  /// **'Ponad budżet o {amount}'**
  String budOver(String amount);

  /// No description provided for @budHint.
  ///
  /// In pl, this message translates to:
  /// **'Na cały wyjazd, w walucie wyjazdu.'**
  String get budHint;

  /// No description provided for @budRemove.
  ///
  /// In pl, this message translates to:
  /// **'Usuń budżet'**
  String get budRemove;

  /// No description provided for @budSave.
  ///
  /// In pl, this message translates to:
  /// **'Zapisz'**
  String get budSave;

  /// No description provided for @budError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zapisać budżetu.'**
  String get budError;

  /// No description provided for @privacyPolicy.
  ///
  /// In pl, this message translates to:
  /// **'Polityka prywatności'**
  String get privacyPolicy;

  /// No description provided for @exportData.
  ///
  /// In pl, this message translates to:
  /// **'Pobierz moje dane'**
  String get exportData;

  /// No description provided for @exportCopied.
  ///
  /// In pl, this message translates to:
  /// **'Twoje dane (plik JSON) są w schowku. Wklej je np. do notatki albo maila.'**
  String get exportCopied;

  /// No description provided for @exportError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać danych.'**
  String get exportError;

  /// No description provided for @deleteAccount.
  ///
  /// In pl, this message translates to:
  /// **'Usuń konto'**
  String get deleteAccount;

  /// No description provided for @deleteTitle.
  ///
  /// In pl, this message translates to:
  /// **'Usunąć konto na zawsze?'**
  String get deleteTitle;

  /// No description provided for @deleteBody.
  ///
  /// In pl, this message translates to:
  /// **'Usuniemy Twój profil, zdjęcie, mapę odwiedzonych krajów, plany podróży i wyjazdy, w których nie ma innych osób z kontem. Wspólne wyjazdy zostaną u współtowarzyszy, a Twoje wydatki zostaną w nich pod Twoim nickiem, żeby rozliczenia się zgadzały. Tego nie da się cofnąć.'**
  String get deleteBody;

  /// No description provided for @deleteWord.
  ///
  /// In pl, this message translates to:
  /// **'USUŃ'**
  String get deleteWord;

  /// No description provided for @deleteTypeHint.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz {word}, żeby potwierdzić'**
  String deleteTypeHint(String word);

  /// No description provided for @deleteConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Usuń na zawsze'**
  String get deleteConfirm;

  /// No description provided for @deleteError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się usunąć konta. Spróbuj ponownie.'**
  String get deleteError;

  /// No description provided for @deleteDone.
  ///
  /// In pl, this message translates to:
  /// **'Konto zostało usunięte.'**
  String get deleteDone;

  /// No description provided for @invMailed.
  ///
  /// In pl, this message translates to:
  /// **'Wysłaliśmy zaproszenie na {email}.'**
  String invMailed(String email);

  /// No description provided for @invTooSoon.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenie do tej osoby wyszło przed chwilą. Spróbuj za kilka minut.'**
  String get invTooSoon;

  /// No description provided for @invShareTitle.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij zaproszenie sam'**
  String get invShareTitle;

  /// No description provided for @invShareBody.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wysłać maila automatycznie. Skopiuj zaproszenie i wyślij je {email}, np. SMS-em albo na Messengerze.'**
  String invShareBody(String email);

  /// No description provided for @invShareText.
  ///
  /// In pl, this message translates to:
  /// **'Zapraszam Cię na wyjazd „{trip}” w Podróżniczym! Twój nick: {nick}. Zaloguj się adresem {email} tutaj: {url} i dołącz jednym kliknięciem.'**
  String invShareText(String trip, String nick, String email, String url);

  /// No description provided for @invCopy.
  ///
  /// In pl, this message translates to:
  /// **'Kopiuj zaproszenie'**
  String get invCopy;

  /// No description provided for @invCopied.
  ///
  /// In pl, this message translates to:
  /// **'Skopiowano zaproszenie.'**
  String get invCopied;

  /// No description provided for @invResend.
  ///
  /// In pl, this message translates to:
  /// **'Wyślij ponownie maila'**
  String get invResend;

  /// No description provided for @invOptionsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Zaproszenie dla {nick}'**
  String invOptionsTitle(String nick);

  /// No description provided for @close.
  ///
  /// In pl, this message translates to:
  /// **'Zamknij'**
  String get close;

  /// No description provided for @exScanReceipt.
  ///
  /// In pl, this message translates to:
  /// **'Skanuj paragon'**
  String get exScanReceipt;

  /// No description provided for @exScanCamera.
  ///
  /// In pl, this message translates to:
  /// **'Zrób zdjęcie'**
  String get exScanCamera;

  /// No description provided for @exScanGallery.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz z galerii'**
  String get exScanGallery;

  /// No description provided for @exScanning.
  ///
  /// In pl, this message translates to:
  /// **'Czytam paragon…'**
  String get exScanning;

  /// No description provided for @exScanCheck.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź odczytane dane przed zapisem.'**
  String get exScanCheck;

  /// No description provided for @exScanNotReceipt.
  ///
  /// In pl, this message translates to:
  /// **'Na zdjęciu nie widać paragonu. Spróbuj wyraźniejszego zdjęcia.'**
  String get exScanNotReceipt;

  /// No description provided for @exScanLimit.
  ///
  /// In pl, this message translates to:
  /// **'Dzisiejszy limit skanów się skończył. Wpisz wydatek ręcznie.'**
  String get exScanLimit;

  /// No description provided for @exScanError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się odczytać paragonu. Wpisz dane ręcznie.'**
  String get exScanError;

  /// No description provided for @exScanCurrency.
  ///
  /// In pl, this message translates to:
  /// **'Waluta z paragonu ({currency}) nie jest obsługiwana. Wpisz kwotę ręcznie.'**
  String exScanCurrency(String currency);

  /// No description provided for @loginOr.
  ///
  /// In pl, this message translates to:
  /// **'albo'**
  String get loginOr;

  /// No description provided for @continueApple.
  ///
  /// In pl, this message translates to:
  /// **'Kontynuuj z Apple'**
  String get continueApple;

  /// No description provided for @continueGoogle.
  ///
  /// In pl, this message translates to:
  /// **'Kontynuuj z Google'**
  String get continueGoogle;

  /// No description provided for @errSocial.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się otworzyć logowania. Spróbuj ponownie.'**
  String get errSocial;

  /// No description provided for @mapGlobe.
  ///
  /// In pl, this message translates to:
  /// **'Globus'**
  String get mapGlobe;

  /// No description provided for @mapFlat.
  ///
  /// In pl, this message translates to:
  /// **'Mapa'**
  String get mapFlat;

  /// No description provided for @mapScratch.
  ///
  /// In pl, this message translates to:
  /// **'Zdrapka'**
  String get mapScratch;

  /// No description provided for @mapZoomIn.
  ///
  /// In pl, this message translates to:
  /// **'Przybliż'**
  String get mapZoomIn;

  /// No description provided for @mapZoomOut.
  ///
  /// In pl, this message translates to:
  /// **'Oddal'**
  String get mapZoomOut;

  /// No description provided for @locTitle.
  ///
  /// In pl, this message translates to:
  /// **'Gdzie jesteśmy'**
  String get locTitle;

  /// No description provided for @locOpen.
  ///
  /// In pl, this message translates to:
  /// **'Pokaż, gdzie jesteśmy'**
  String get locOpen;

  /// No description provided for @locNobody.
  ///
  /// In pl, this message translates to:
  /// **'Nikt jeszcze nie udostępnia lokalizacji na tym wyjeździe.'**
  String get locNobody;

  /// No description provided for @locShareCta.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnij moją lokalizację'**
  String get locShareCta;

  /// No description provided for @locConsentTitle.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnić lokalizację?'**
  String get locConsentTitle;

  /// No description provided for @locConsentBody.
  ///
  /// In pl, this message translates to:
  /// **'Uczestnicy wyjazdu „{trip}” zobaczą Twoją ostatnią pozycję, gdy masz otwartą aplikację. Nie zapisujemy historii tras. W każdej chwili możesz zrobić pauzę, ukryć się albo wyłączyć udostępnianie.'**
  String locConsentBody(String trip);

  /// No description provided for @locWhoSees.
  ///
  /// In pl, this message translates to:
  /// **'Kto zobaczy'**
  String get locWhoSees;

  /// No description provided for @locWhoSeesMine.
  ///
  /// In pl, this message translates to:
  /// **'Kto widzi moją lokalizację'**
  String get locWhoSeesMine;

  /// No description provided for @locNoOneElse.
  ///
  /// In pl, this message translates to:
  /// **'Na razie nikt: na tym wyjeździe nie ma innych osób z kontem.'**
  String get locNoOneElse;

  /// No description provided for @locHowLong.
  ///
  /// In pl, this message translates to:
  /// **'Na jak długo'**
  String get locHowLong;

  /// No description provided for @locFor1Day.
  ///
  /// In pl, this message translates to:
  /// **'1 dzień'**
  String get locFor1Day;

  /// No description provided for @locFor3Days.
  ///
  /// In pl, this message translates to:
  /// **'3 dni'**
  String get locFor3Days;

  /// No description provided for @locForWeek.
  ///
  /// In pl, this message translates to:
  /// **'Tydzień'**
  String get locForWeek;

  /// No description provided for @locFor2Weeks.
  ///
  /// In pl, this message translates to:
  /// **'2 tygodnie'**
  String get locFor2Weeks;

  /// No description provided for @locShareConfirm.
  ///
  /// In pl, this message translates to:
  /// **'Udostępniaj'**
  String get locShareConfirm;

  /// No description provided for @locSharingUntil.
  ///
  /// In pl, this message translates to:
  /// **'Udostępniasz do {date}'**
  String locSharingUntil(String date);

  /// No description provided for @locPausedUntil.
  ///
  /// In pl, this message translates to:
  /// **'Pauza do {time}'**
  String locPausedUntil(String time);

  /// No description provided for @locGhostOn.
  ///
  /// In pl, this message translates to:
  /// **'Tryb ducha: inni widzą tylko „ukryta”.'**
  String get locGhostOn;

  /// No description provided for @locPause1h.
  ///
  /// In pl, this message translates to:
  /// **'Pauza 1 h'**
  String get locPause1h;

  /// No description provided for @locPauseTomorrow.
  ///
  /// In pl, this message translates to:
  /// **'Pauza do jutra'**
  String get locPauseTomorrow;

  /// No description provided for @locResume.
  ///
  /// In pl, this message translates to:
  /// **'Wznów'**
  String get locResume;

  /// No description provided for @locGhost.
  ///
  /// In pl, this message translates to:
  /// **'Tryb ducha'**
  String get locGhost;

  /// No description provided for @locStop.
  ///
  /// In pl, this message translates to:
  /// **'Wyłącz udostępnianie'**
  String get locStop;

  /// No description provided for @locStopped.
  ///
  /// In pl, this message translates to:
  /// **'Udostępnianie wyłączone. Twoja pozycja została usunięta.'**
  String get locStopped;

  /// No description provided for @locStatusHidden.
  ///
  /// In pl, this message translates to:
  /// **'ukryta'**
  String get locStatusHidden;

  /// No description provided for @locStatusPaused.
  ///
  /// In pl, this message translates to:
  /// **'pauza'**
  String get locStatusPaused;

  /// No description provided for @locStatusWaiting.
  ///
  /// In pl, this message translates to:
  /// **'czeka na pozycję'**
  String get locStatusWaiting;

  /// No description provided for @locStatusOff.
  ///
  /// In pl, this message translates to:
  /// **'nie udostępnia'**
  String get locStatusOff;

  /// No description provided for @locJustNow.
  ///
  /// In pl, this message translates to:
  /// **'przed chwilą'**
  String get locJustNow;

  /// No description provided for @locMinAgo.
  ///
  /// In pl, this message translates to:
  /// **'{n} min temu'**
  String locMinAgo(int n);

  /// No description provided for @locHoursAgo.
  ///
  /// In pl, this message translates to:
  /// **'{n} godz. temu'**
  String locHoursAgo(int n);

  /// No description provided for @locAway.
  ///
  /// In pl, this message translates to:
  /// **'{distance} od Ciebie'**
  String locAway(String distance);

  /// No description provided for @locPermDenied.
  ///
  /// In pl, this message translates to:
  /// **'Telefon nie pozwala aplikacji używać lokalizacji. Zezwól na nią w ustawieniach i spróbuj jeszcze raz.'**
  String get locPermDenied;

  /// No description provided for @locServiceOff.
  ///
  /// In pl, this message translates to:
  /// **'Lokalizacja w telefonie jest wyłączona. Włącz ją i spróbuj jeszcze raz.'**
  String get locServiceOff;

  /// No description provided for @locOpenSettings.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz ustawienia'**
  String get locOpenSettings;

  /// No description provided for @locError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się zmienić udostępniania. Spróbuj jeszcze raz.'**
  String get locError;

  /// No description provided for @locOnlyOpen.
  ///
  /// In pl, this message translates to:
  /// **'Pozycja wysyła się tylko wtedy, gdy aplikacja jest otwarta.'**
  String get locOnlyOpen;

  /// No description provided for @navFacts.
  ///
  /// In pl, this message translates to:
  /// **'Ciekawostki'**
  String get navFacts;

  /// No description provided for @factsTitle.
  ///
  /// In pl, this message translates to:
  /// **'Czy wiesz, że…'**
  String get factsTitle;

  /// No description provided for @factsSubtitle.
  ///
  /// In pl, this message translates to:
  /// **'Ciekawostki o krajach, które odwiedzasz i planujesz.'**
  String get factsSubtitle;

  /// No description provided for @factsPickCountry.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz kraj'**
  String get factsPickCountry;

  /// No description provided for @factsSearch.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj kraju'**
  String get factsSearch;

  /// No description provided for @factsShuffle.
  ///
  /// In pl, this message translates to:
  /// **'Losuj kraj'**
  String get factsShuffle;

  /// No description provided for @factsOfTheDay.
  ///
  /// In pl, this message translates to:
  /// **'Ciekawostka dnia'**
  String get factsOfTheDay;

  /// No description provided for @factsMore.
  ///
  /// In pl, this message translates to:
  /// **'Więcej ciekawostek'**
  String get factsMore;

  /// No description provided for @factsLoadError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się wczytać ciekawostek. Spróbuj jeszcze raz.'**
  String get factsLoadError;

  /// No description provided for @factsDailyLimit.
  ///
  /// In pl, this message translates to:
  /// **'Na dziś wyczerpał się limit nowych krajów. Wróć jutro.'**
  String get factsDailyLimit;

  /// No description provided for @factsNotAvailable.
  ///
  /// In pl, this message translates to:
  /// **'Ciekawostki o tym kraju są jeszcze niedostępne.'**
  String get factsNotAvailable;

  /// No description provided for @factsBusy.
  ///
  /// In pl, this message translates to:
  /// **'Teraz jest za dużo zapytań. Spróbuj za chwilę.'**
  String get factsBusy;

  /// No description provided for @factsAiNote.
  ///
  /// In pl, this message translates to:
  /// **'Ciekawostki pisze model AI na podstawie znanych źródeł, więc mogą zawierać błędy.'**
  String get factsAiNote;

  /// No description provided for @menuOpen.
  ///
  /// In pl, this message translates to:
  /// **'Otwórz menu'**
  String get menuOpen;

  /// No description provided for @menuOnBar.
  ///
  /// In pl, this message translates to:
  /// **'Na dolnym pasku'**
  String get menuOnBar;

  /// No description provided for @menuMore.
  ///
  /// In pl, this message translates to:
  /// **'Więcej'**
  String get menuMore;

  /// No description provided for @menuSettings.
  ///
  /// In pl, this message translates to:
  /// **'Ustawienia'**
  String get menuSettings;

  /// No description provided for @menuChangeBar.
  ///
  /// In pl, this message translates to:
  /// **'Zmień pasek'**
  String get menuChangeBar;

  /// No description provided for @barTitle.
  ///
  /// In pl, this message translates to:
  /// **'Dolny pasek'**
  String get barTitle;

  /// No description provided for @barText.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz od 2 do 5 zakładek, które mają być zawsze pod ręką. Kolejność zmienisz, przeciągając za uchwyt. Reszta będzie w menu bocznym.'**
  String get barText;

  /// No description provided for @barCount.
  ///
  /// In pl, this message translates to:
  /// **'Na dole ({n} z {max})'**
  String barCount(int n, int max);

  /// No description provided for @barSettingsNote.
  ///
  /// In pl, this message translates to:
  /// **'„Ustawienia” są zawsze w menu bocznym, żeby nie dało się ich zgubić.'**
  String get barSettingsNote;

  /// No description provided for @barReset.
  ///
  /// In pl, this message translates to:
  /// **'Przywróć domyślne'**
  String get barReset;

  /// No description provided for @barMin.
  ///
  /// In pl, this message translates to:
  /// **'Na dole muszą zostać co najmniej 2 zakładki.'**
  String get barMin;

  /// No description provided for @barMax.
  ///
  /// In pl, this message translates to:
  /// **'Na dole zmieści się najwyżej 5 zakładek.'**
  String get barMax;

  /// No description provided for @barDrag.
  ///
  /// In pl, this message translates to:
  /// **'Przeciągnij, żeby zmienić kolejność'**
  String get barDrag;

  /// No description provided for @locPickTrip.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz wyjazd, żeby zobaczyć, gdzie są współtowarzysze.'**
  String get locPickTrip;

  /// No description provided for @locNoTrips.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze wyjazdów. Dodaj wyjazd w zakładce „Wydatki”.'**
  String get locNoTrips;

  /// No description provided for @navTravel.
  ///
  /// In pl, this message translates to:
  /// **'Loty i przejazdy'**
  String get navTravel;

  /// No description provided for @trvFlights.
  ///
  /// In pl, this message translates to:
  /// **'Loty'**
  String get trvFlights;

  /// No description provided for @trvGround.
  ///
  /// In pl, this message translates to:
  /// **'Pociągi i busy'**
  String get trvGround;

  /// No description provided for @trvFrom.
  ///
  /// In pl, this message translates to:
  /// **'Skąd'**
  String get trvFrom;

  /// No description provided for @trvTo.
  ///
  /// In pl, this message translates to:
  /// **'Dokąd'**
  String get trvTo;

  /// No description provided for @trvSwap.
  ///
  /// In pl, this message translates to:
  /// **'Zamień kierunek'**
  String get trvSwap;

  /// No description provided for @trvDepart.
  ///
  /// In pl, this message translates to:
  /// **'Wylot'**
  String get trvDepart;

  /// No description provided for @trvReturn.
  ///
  /// In pl, this message translates to:
  /// **'Powrót'**
  String get trvReturn;

  /// No description provided for @trvAddReturn.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj powrót'**
  String get trvAddReturn;

  /// No description provided for @trvNoReturn.
  ///
  /// In pl, this message translates to:
  /// **'Bez powrotu'**
  String get trvNoReturn;

  /// No description provided for @trvPeople.
  ///
  /// In pl, this message translates to:
  /// **'Osoby: {n}'**
  String trvPeople(int n);

  /// No description provided for @trvLess.
  ///
  /// In pl, this message translates to:
  /// **'Mniej osób'**
  String get trvLess;

  /// No description provided for @trvMore.
  ///
  /// In pl, this message translates to:
  /// **'Więcej osób'**
  String get trvMore;

  /// No description provided for @trvDirect.
  ///
  /// In pl, this message translates to:
  /// **'Bez przesiadek'**
  String get trvDirect;

  /// No description provided for @trvSearch.
  ///
  /// In pl, this message translates to:
  /// **'Szukaj'**
  String get trvSearch;

  /// No description provided for @trvPickFirst.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz, skąd i dokąd lecisz.'**
  String get trvPickFirst;

  /// No description provided for @trvPlaceHint.
  ///
  /// In pl, this message translates to:
  /// **'Miasto albo lotnisko'**
  String get trvPlaceHint;

  /// No description provided for @trvTypeMore.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz co najmniej 2 litery.'**
  String get trvTypeMore;

  /// No description provided for @trvNoPlaces.
  ///
  /// In pl, this message translates to:
  /// **'Nic nie znaleziono.'**
  String get trvNoPlaces;

  /// No description provided for @trvPricesNote.
  ///
  /// In pl, this message translates to:
  /// **'To najtańsze bilety, które podróżni znaleźli w ostatnich dniach. Aktualną cenę i wolne miejsca zobaczysz po przejściu dalej.'**
  String get trvPricesNote;

  /// No description provided for @trvCheck.
  ///
  /// In pl, this message translates to:
  /// **'Sprawdź'**
  String get trvCheck;

  /// No description provided for @trvNonStop.
  ///
  /// In pl, this message translates to:
  /// **'bez przesiadek'**
  String get trvNonStop;

  /// No description provided for @trvStops.
  ///
  /// In pl, this message translates to:
  /// **'{n, plural, =1{1 przesiadka} few{{n} przesiadki} many{{n} przesiadek} other{{n} przesiadki}}'**
  String trvStops(int n);

  /// No description provided for @trvDuration.
  ///
  /// In pl, this message translates to:
  /// **'{h} godz. {m} min'**
  String trvDuration(int h, int m);

  /// No description provided for @trvNoOffers.
  ///
  /// In pl, this message translates to:
  /// **'Nie mamy jeszcze cen dla tej trasy i dat. Sprawdź je na Aviasales.'**
  String get trvNoOffers;

  /// No description provided for @trvNotConfigured.
  ///
  /// In pl, this message translates to:
  /// **'Ceny lotów pojawią się w aplikacji wkrótce. Na razie wyszukasz loty na Aviasales.'**
  String get trvNotConfigured;

  /// No description provided for @trvError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać cen. Spróbuj jeszcze raz.'**
  String get trvError;

  /// No description provided for @trvOpenAviasales.
  ///
  /// In pl, this message translates to:
  /// **'Wszystkie loty na Aviasales'**
  String get trvOpenAviasales;

  /// No description provided for @trvPartnerNote.
  ///
  /// In pl, this message translates to:
  /// **'Bilety kupujesz u sprzedawcy. Gdy kupisz przez nasz link, aplikacja może dostać prowizję, a cena się nie zmienia.'**
  String get trvPartnerNote;

  /// No description provided for @trvGroundText.
  ///
  /// In pl, this message translates to:
  /// **'Rozkład pociągów i autobusów sprawdzisz w Mapach Google, a bilety w Europie kupisz w Omio.'**
  String get trvGroundText;

  /// No description provided for @trvCity.
  ///
  /// In pl, this message translates to:
  /// **'Miasto'**
  String get trvCity;

  /// No description provided for @trvMaps.
  ///
  /// In pl, this message translates to:
  /// **'Rozkład w Mapach Google'**
  String get trvMaps;

  /// No description provided for @trvOmio.
  ///
  /// In pl, this message translates to:
  /// **'Bilety w Omio'**
  String get trvOmio;

  /// No description provided for @trvPickCities.
  ///
  /// In pl, this message translates to:
  /// **'Wpisz, skąd i dokąd jedziesz.'**
  String get trvPickCities;

  /// No description provided for @navWeather.
  ///
  /// In pl, this message translates to:
  /// **'Pogoda'**
  String get navWeather;

  /// No description provided for @wxIntro.
  ///
  /// In pl, this message translates to:
  /// **'Prognoza dla miejsc, w których będziesz. Dodaj miasto i daty pobytu.'**
  String get wxIntro;

  /// No description provided for @wxAdd.
  ///
  /// In pl, this message translates to:
  /// **'Dodaj miejsce'**
  String get wxAdd;

  /// No description provided for @wxDatesHelp.
  ///
  /// In pl, this message translates to:
  /// **'Kiedy tam będziesz?'**
  String get wxDatesHelp;

  /// No description provided for @wxNoDates.
  ///
  /// In pl, this message translates to:
  /// **'bez dat'**
  String get wxNoDates;

  /// No description provided for @wxForecastFrom.
  ///
  /// In pl, this message translates to:
  /// **'Prognoza pojawi się ok. {date}.'**
  String wxForecastFrom(String date);

  /// No description provided for @wxClimate.
  ///
  /// In pl, this message translates to:
  /// **'{month} średnio: {tmax}° / {tmin}°, opady {rain} mm'**
  String wxClimate(String month, int tmax, int tmin, int rain);

  /// No description provided for @wxTripOver.
  ///
  /// In pl, this message translates to:
  /// **'Ten pobyt już minął.'**
  String get wxTripOver;

  /// No description provided for @wxRemove.
  ///
  /// In pl, this message translates to:
  /// **'Usuń'**
  String get wxRemove;

  /// No description provided for @wxChangeDates.
  ///
  /// In pl, this message translates to:
  /// **'Zmień daty'**
  String get wxChangeDates;

  /// No description provided for @wxOptions.
  ///
  /// In pl, this message translates to:
  /// **'Opcje miejsca'**
  String get wxOptions;

  /// No description provided for @wxError.
  ///
  /// In pl, this message translates to:
  /// **'Nie udało się pobrać pogody. Spróbuj jeszcze raz.'**
  String get wxError;

  /// No description provided for @wxEmpty.
  ///
  /// In pl, this message translates to:
  /// **'Nie masz jeszcze miejsc. Dodaj miasto, do którego jedziesz.'**
  String get wxEmpty;

  /// No description provided for @wxSources.
  ///
  /// In pl, this message translates to:
  /// **'Prognoza: MET Norway. Średnie: NASA POWER. Licencja CC BY 4.0.'**
  String get wxSources;

  /// No description provided for @wxLimit.
  ///
  /// In pl, this message translates to:
  /// **'Masz już 30 miejsc. Usuń któreś, żeby dodać nowe.'**
  String get wxLimit;

  /// No description provided for @wxNoCoords.
  ///
  /// In pl, this message translates to:
  /// **'Dla tego miejsca nie mamy współrzędnych. Wybierz inne z listy.'**
  String get wxNoCoords;

  /// No description provided for @wxToday.
  ///
  /// In pl, this message translates to:
  /// **'dziś'**
  String get wxToday;

  /// No description provided for @wxSkyClear.
  ///
  /// In pl, this message translates to:
  /// **'słonecznie'**
  String get wxSkyClear;

  /// No description provided for @wxSkyPartly.
  ///
  /// In pl, this message translates to:
  /// **'częściowe zachmurzenie'**
  String get wxSkyPartly;

  /// No description provided for @wxSkyCloudy.
  ///
  /// In pl, this message translates to:
  /// **'pochmurno'**
  String get wxSkyCloudy;

  /// No description provided for @wxSkyRain.
  ///
  /// In pl, this message translates to:
  /// **'deszcz'**
  String get wxSkyRain;

  /// No description provided for @wxSkySleet.
  ///
  /// In pl, this message translates to:
  /// **'deszcz ze śniegiem'**
  String get wxSkySleet;

  /// No description provided for @wxSkySnow.
  ///
  /// In pl, this message translates to:
  /// **'śnieg'**
  String get wxSkySnow;

  /// No description provided for @wxSkyFog.
  ///
  /// In pl, this message translates to:
  /// **'mgła'**
  String get wxSkyFog;

  /// No description provided for @wxSkyStorm.
  ///
  /// In pl, this message translates to:
  /// **'burza'**
  String get wxSkyStorm;

  /// No description provided for @bestTitle.
  ///
  /// In pl, this message translates to:
  /// **'Kiedy najlepiej jechać?'**
  String get bestTitle;

  /// No description provided for @navBestTime.
  ///
  /// In pl, this message translates to:
  /// **'Kiedy jechać?'**
  String get navBestTime;

  /// No description provided for @bestIntro.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz miejsce, a podpowiemy, w których miesiącach jest tam najlepiej: pogoda, tłumy, ceny i atrakcje.'**
  String get bestIntro;

  /// No description provided for @bestPick.
  ///
  /// In pl, this message translates to:
  /// **'Wybierz miejsce'**
  String get bestPick;

  /// No description provided for @bestChange.
  ///
  /// In pl, this message translates to:
  /// **'Zmień miejsce'**
  String get bestChange;

  /// No description provided for @bestPrefWarm.
  ///
  /// In pl, this message translates to:
  /// **'Lubię upał'**
  String get bestPrefWarm;

  /// No description provided for @bestPrefCrowds.
  ///
  /// In pl, this message translates to:
  /// **'Bez tłumów'**
  String get bestPrefCrowds;

  /// No description provided for @bestPrefBudget.
  ///
  /// In pl, this message translates to:
  /// **'Taniej'**
  String get bestPrefBudget;

  /// No description provided for @bestTop.
  ///
  /// In pl, this message translates to:
  /// **'Najlepiej: {months}'**
  String bestTop(String months);

  /// No description provided for @bestWeather.
  ///
  /// In pl, this message translates to:
  /// **'{tmax}° / {tmin}°, opady {rain} mm'**
  String bestWeather(int tmax, int tmin, int rain);

  /// No description provided for @bestCrowds1.
  ///
  /// In pl, this message translates to:
  /// **'mało turystów'**
  String get bestCrowds1;

  /// No description provided for @bestCrowds2.
  ///
  /// In pl, this message translates to:
  /// **'średnio turystów'**
  String get bestCrowds2;

  /// No description provided for @bestCrowds3.
  ///
  /// In pl, this message translates to:
  /// **'tłumy'**
  String get bestCrowds3;

  /// No description provided for @bestPrices1.
  ///
  /// In pl, this message translates to:
  /// **'tanio'**
  String get bestPrices1;

  /// No description provided for @bestPrices2.
  ///
  /// In pl, this message translates to:
  /// **'średnie ceny'**
  String get bestPrices2;

  /// No description provided for @bestPrices3.
  ///
  /// In pl, this message translates to:
  /// **'drogo'**
  String get bestPrices3;

  /// No description provided for @bestAttr1.
  ///
  /// In pl, this message translates to:
  /// **'spokojnie'**
  String get bestAttr1;

  /// No description provided for @bestAttr2.
  ///
  /// In pl, this message translates to:
  /// **'coś się dzieje'**
  String get bestAttr2;

  /// No description provided for @bestAttr3.
  ///
  /// In pl, this message translates to:
  /// **'dużo się dzieje'**
  String get bestAttr3;

  /// No description provided for @bestNoAi.
  ///
  /// In pl, this message translates to:
  /// **'Oceny tłumów, cen i atrakcji są chwilowo niedostępne, więc liczymy tylko pogodę.'**
  String get bestNoAi;

  /// No description provided for @bestLimit.
  ///
  /// In pl, this message translates to:
  /// **'Dziś sprawdzono już dużo nowych miejsc. Oceny tłumów i cen wrócą jutro, teraz liczymy tylko pogodę.'**
  String get bestLimit;

  /// No description provided for @bestSources.
  ///
  /// In pl, this message translates to:
  /// **'Pogoda: średnie z wielu lat (NASA POWER, CC BY 4.0). Tłumy, ceny i atrakcje to szacunki AI: sprawdź przed rezerwacją.'**
  String get bestSources;
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'pl',
    'uk',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return LDe();
    case 'en':
      return LEn();
    case 'es':
      return LEs();
    case 'fr':
      return LFr();
    case 'it':
      return LIt();
    case 'pl':
      return LPl();
    case 'uk':
      return LUk();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
