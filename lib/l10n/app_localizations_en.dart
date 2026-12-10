// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LEn extends L {
  LEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Podróżniczy';

  @override
  String get navPlan => 'Plan';

  @override
  String get navMap => 'Map';

  @override
  String get navExpenses => 'Expenses';

  @override
  String get navProfile => 'Profile';

  @override
  String get loginWithCode => 'Email code';

  @override
  String get loginWithPassword => 'Password';

  @override
  String get loginIntroCode =>
      'Sign in with your email. We will send you a one-time code, no password needed.';

  @override
  String get loginIntroPassword =>
      'Sign in with your email and password, or create a new account.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get codeLabel => 'Code from the email';

  @override
  String get sendCode => 'Send code';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get changeEmail => 'Change email';

  @override
  String get back => 'Back';

  @override
  String codeSentTo(String email) {
    return 'We sent a code to $email. Enter it below. Check your spam folder too.';
  }

  @override
  String confirmSignupTo(String email) {
    return 'Almost done. Enter the code we sent to $email to confirm your address.';
  }

  @override
  String resetSentTo(String email) {
    return 'We sent a code to $email. Enter it and choose a new password.';
  }

  @override
  String get setNewPassword => 'Set new password';

  @override
  String get pleaseWait => 'One moment…';

  @override
  String get errEmail => 'Enter a valid email address.';

  @override
  String get errCodeFormat => 'Enter the code from the email (digits only).';

  @override
  String get errPasswordShort =>
      'The password must be at least 8 characters long.';

  @override
  String get errSend =>
      'Could not send the email. Check your connection and try again. You can request a new one every minute.';

  @override
  String get errTooManyEmails =>
      'We have sent too many emails. Please try again in an hour.';

  @override
  String get errCode => 'The code is wrong or has expired. Request a new one.';

  @override
  String get errWrongPassword => 'Wrong email or password.';

  @override
  String get errEmailNotConfirmed =>
      'This address is not confirmed yet. Sign in with an email code.';

  @override
  String get errAccountExists =>
      'An account with this email already exists. Sign in or use “Forgot password”.';

  @override
  String get errWeakPassword =>
      'This password is too weak. Use a longer one with digits or symbols.';

  @override
  String get errGeneric => 'Something went wrong. Please try again.';

  @override
  String get onbLanguageTitle => 'Choose your language';

  @override
  String get onbLanguageText => 'You can change it later in your profile.';

  @override
  String get onbProfileTitle => 'How should your friends see you?';

  @override
  String get onbProfileText =>
      'Your nickname and photo are visible to people you share trips and expenses with.';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get errNickname => 'The nickname must be 1 to 40 characters long.';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get errPhoto =>
      'Could not upload the photo. Choose a JPG or PNG up to 2 MB.';

  @override
  String get next => 'Next';

  @override
  String get start => 'Let’s go';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get cancel => 'Cancel';

  @override
  String get accountSection => 'Account';

  @override
  String get languageLabel => 'App language';

  @override
  String get setPassword => 'Set password';

  @override
  String get setPasswordText =>
      'With a password you can sign in with email and password, without waiting for a code.';

  @override
  String get passwordSaved => 'Password saved.';

  @override
  String get accountSaved => 'Saved.';

  @override
  String get errSave => 'Could not save. Please try again.';

  @override
  String get errLoad => 'Could not load your data.';

  @override
  String get retry => 'Try again';

  @override
  String get signOut => 'Sign out';
}
