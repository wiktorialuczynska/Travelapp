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

/// Logowanie bez haseł: link z e-maila otwiera aplikację, albo 6-cyfrowy kod,
/// gdy szablon e-maila go zawiera (wymaga własnego SMTP w Supabase).
abstract class AuthService {
  Future<void> sendCode(String email);
  Future<void> verifyCode(String email, String code);
  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sendCode(String email) =>
      _client.auth.signInWithOtp(email: email.trim(), emailRedirectTo: currentLoginRedirect);

  @override
  Future<void> verifyCode(String email, String code) =>
      _client.auth.verifyOTP(type: OtpType.email, email: email.trim(), token: code.trim());

  @override
  Future<void> signOut() => _client.auth.signOut();
}
