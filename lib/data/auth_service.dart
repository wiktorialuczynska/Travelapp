import 'package:supabase_flutter/supabase_flutter.dart';

/// Adres, pod który wraca link logowania z e-maila (zarejestrowany w Android i iOS).
const loginRedirectUrl = 'pl.podrozniczy://login-callback';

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
      _client.auth.signInWithOtp(email: email.trim(), emailRedirectTo: loginRedirectUrl);

  @override
  Future<void> verifyCode(String email, String code) =>
      _client.auth.verifyOTP(type: OtpType.email, email: email.trim(), token: code.trim());

  @override
  Future<void> signOut() => _client.auth.signOut();
}
