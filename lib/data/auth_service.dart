import 'package:supabase_flutter/supabase_flutter.dart';

/// Logowanie jednorazowym kodem z e-maila (bez haseł).
abstract class AuthService {
  Future<void> sendCode(String email);
  Future<void> verifyCode(String email, String code);
  Future<void> signOut();
}

class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;

  @override
  Future<void> sendCode(String email) => _client.auth.signInWithOtp(email: email.trim());

  @override
  Future<void> verifyCode(String email, String code) =>
      _client.auth.verifyOTP(type: OtpType.email, email: email.trim(), token: code.trim());

  @override
  Future<void> signOut() => _client.auth.signOut();
}
