import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';

/// Adres, pod który wraca link logowania z e-maila (zarejestrowany w Android i iOS).
const loginRedirectUrl = 'pl.podrozniczy://login-callback';

/// W przeglądarce link wraca na stronę, z której wysłano e-mail.
String get currentLoginRedirect => kIsWeb ? webLoginRedirect(Uri.base) : loginRedirectUrl;

/// Adres strony razem ze ścieżką (np. GitHub Pages: /podrozniczy-web/), bez nazwy pliku,
/// zapytania i fragmentu, zawsze zakończony "/".
String webLoginRedirect(Uri page) {
  final path = page.path.substring(0, page.path.lastIndexOf('/') + 1);
  return '${page.origin}${path.isEmpty ? '/' : path}';
}

/// Logowanie bez haseł kodem z e-maila. Szablony e-maili w Supabase muszą zawierać {{ .Token }}
/// (a do ich edycji potrzebny jest własny SMTP). Link z wiadomości nadal działa jako zapas.
/// Supabase odmówił wysłania wiadomości, bo przekroczono limit maili.
class TooManyEmails implements Exception {
  const TooManyEmails();
}

abstract class AuthService {
  Future<void> sendCode(String email);
  Future<void> verifyCode(String email, String code);
  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sendCode(String email) async {
    try {
      await _client.auth.signInWithOtp(email: email.trim(), emailRedirectTo: currentLoginRedirect);
    } on AuthException catch (e) {
      if (e.statusCode == '429') throw const TooManyEmails();
      rethrow;
    }
  }

  @override
  Future<void> verifyCode(String email, String code) =>
      _client.auth.verifyOTP(type: OtpType.email, email: email.trim(), token: code.trim());

  @override
  Future<void> signOut() => _client.auth.signOut();
}
