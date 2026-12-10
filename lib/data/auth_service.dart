import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/env.dart';

/// Adres, pod który wraca link logowania z e-maila (zarejestrowany w Android i iOS).
const loginRedirectUrl = 'pl.podrozniczy://login-callback';

/// Na webie wraca pod adres strony razem ze ścieżką (np. GitHub Pages: /podrozniczy-web/).
String get currentLoginRedirect => kIsWeb ? webLoginRedirect(Uri.base) : loginRedirectUrl;

/// Adres strony razem ze ścieżką, bez nazwy pliku, zapytania i fragmentu, zawsze zakończony "/".
String webLoginRedirect(Uri page) {
  final path = page.path.substring(0, page.path.lastIndexOf('/') + 1);
  return '${page.origin}${path.isEmpty ? '/' : path}';
}

/// Logowanie kontem innej firmy.
enum SocialProvider { apple, google }

/// Które logowania (Apple, Google) są włączone w ustawieniach Supabase: odpowiedź GET /auth/v1/settings.
Set<SocialProvider> enabledProvidersFromSettings(Map<String, dynamic> settings) {
  final external = settings['external'];
  if (external is! Map) return {};
  return {
    for (final p in SocialProvider.values)
      if (external[p.name] == true) p,
  };
}

/// Do czego służy kod z e-maila.
enum CodePurpose {
  /// Logowanie bez hasła.
  login,

  /// Potwierdzenie adresu po założeniu konta z hasłem.
  signup,

  /// Ustawienie nowego hasła („Nie pamiętam hasła”).
  recovery,
}

/// Co poszło nie tak przy logowaniu; ekran zamienia to na komunikat w wybranym języku.
enum AuthProblem { tooManyEmails, wrongPassword, emailNotConfirmed, accountExists, weakPassword, badCode, other }

class AuthFailure implements Exception {
  const AuthFailure(this.problem);
  final AuthProblem problem;
  @override
  String toString() => 'AuthFailure($problem)';
}

/// Supabase odmówił wysłania wiadomości, bo przekroczono limit maili.
class TooManyEmails extends AuthFailure {
  const TooManyEmails() : super(AuthProblem.tooManyEmails);
}

/// Zamienia błąd Supabase na [AuthFailure].
AuthFailure mapAuthError(AuthException e) {
  final code = e.code ?? '';
  if (e.statusCode == '429' || code.contains('rate_limit')) return const TooManyEmails();
  switch (code) {
    case 'invalid_credentials':
      return const AuthFailure(AuthProblem.wrongPassword);
    case 'email_not_confirmed':
      return const AuthFailure(AuthProblem.emailNotConfirmed);
    case 'user_already_exists':
    case 'email_exists':
      return const AuthFailure(AuthProblem.accountExists);
    case 'weak_password':
      return const AuthFailure(AuthProblem.weakPassword);
    case 'otp_expired':
    case 'otp_disabled':
      return const AuthFailure(AuthProblem.badCode);
  }
  return const AuthFailure(AuthProblem.other);
}

/// Logowanie kodem z e-maila albo e-mailem i hasłem.
/// Szablony e-maili w Supabase muszą zawierać {{ .Token }} (instrukcja: docs/SUPABASE.md).
abstract class AuthService {
  Future<void> sendCode(String email);
  Future<void> verifyCode(String email, String code, {CodePurpose purpose = CodePurpose.login});
  Future<void> signInWithPassword(String email, String password);

  /// Zakłada konto. Zwraca true, gdy trzeba jeszcze potwierdzić adres kodem z e-maila.
  Future<bool> signUp(String email, String password);
  Future<void> sendPasswordReset(String email);

  /// Kod z e-maila „Nie pamiętam hasła” + nowe hasło; po tym użytkownik jest zalogowany.
  Future<void> resetPassword(String email, String code, String newPassword);

  /// Logowania Apple i Google włączone w panelu Supabase; przyciski pokazujemy tylko dla nich.
  Future<Set<SocialProvider>> socialProviders();

  /// Przenosi do strony Apple albo Google; po powrocie użytkownik jest zalogowany.
  Future<void> signInWith(SocialProvider provider);
  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  // Adres i klucz publiczny projektu: do odczytu, które logowania są włączone.
  SupabaseAuthService(this._client) : _url = Env.supabaseUrl, _key = Env.supabaseAnonKey;

  final SupabaseClient _client;
  final String _url;
  final String _key;
  GoTrueClient get _auth => _client.auth;

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthException catch (e) {
      throw mapAuthError(e);
    }
  }

  @override
  Future<void> sendCode(String email) =>
      _guard(() => _auth.signInWithOtp(email: email.trim(), emailRedirectTo: currentLoginRedirect));

  @override
  Future<void> verifyCode(String email, String code, {CodePurpose purpose = CodePurpose.login}) => _guard(
    () => _auth.verifyOTP(
      type: switch (purpose) {
        CodePurpose.login => OtpType.email,
        CodePurpose.signup => OtpType.signup,
        CodePurpose.recovery => OtpType.recovery,
      },
      email: email.trim(),
      token: code.trim(),
    ),
  );

  @override
  Future<void> signInWithPassword(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<bool> signUp(String email, String password) => _guard(() async {
    final res = await _auth.signUp(email: email.trim(), password: password, emailRedirectTo: currentLoginRedirect);
    // Gdy adres już ma konto, Supabase (dla ochrony prywatności) zwraca użytkownika bez tożsamości.
    if (res.user != null && (res.user!.identities?.isEmpty ?? false)) {
      throw const AuthFailure(AuthProblem.accountExists);
    }
    return res.session == null;
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.resetPasswordForEmail(email.trim(), redirectTo: currentLoginRedirect));

  @override
  Future<void> resetPassword(String email, String code, String newPassword) => _guard(() async {
    await _auth.verifyOTP(type: OtpType.recovery, email: email.trim(), token: code.trim());
    await _auth.updateUser(UserAttributes(password: newPassword));
  });

  @override
  Future<Set<SocialProvider>> socialProviders() async {
    try {
      final res = await http
          .get(Uri.parse('$_url/auth/v1/settings'), headers: {'apikey': _key})
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return {};
      return enabledProvidersFromSettings(jsonDecode(res.body) as Map<String, dynamic>);
    } catch (_) {
      return {};
    }
  }

  @override
  Future<void> signInWith(SocialProvider provider) => _guard(() async {
    final launched = await _auth.signInWithOAuth(
      switch (provider) {
        SocialProvider.apple => OAuthProvider.apple,
        SocialProvider.google => OAuthProvider.google,
      },
      redirectTo: currentLoginRedirect,
      // W aplikacji strona logowania otwiera się w przeglądarce, a link pl.podrozniczy:// wraca do aplikacji.
      authScreenLaunchMode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
    );
    if (!launched) throw const AuthFailure(AuthProblem.other);
  });

  @override
  Future<void> signOut() => _auth.signOut();
}
