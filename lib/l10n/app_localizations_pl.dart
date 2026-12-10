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
}
