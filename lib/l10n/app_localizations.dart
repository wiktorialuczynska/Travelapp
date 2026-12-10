import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pl.dart';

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
    Locale('en'),
    Locale('pl'),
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
}

class _LDelegate extends LocalizationsDelegate<L> {
  const _LDelegate();

  @override
  Future<L> load(Locale locale) {
    return SynchronousFuture<L>(lookupL(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'pl'].contains(locale.languageCode);

  @override
  bool shouldReload(_LDelegate old) => false;
}

L lookupL(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return LEn();
    case 'pl':
      return LPl();
  }

  throw FlutterError(
    'L.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
