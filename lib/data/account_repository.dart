import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Języki aplikacji (kod -> nazwa w tym języku).
/// Języki aplikacji: kod → nazwa w tym języku (kolejność jak na liście wyboru).
const appLanguages = {
  'pl': 'Polski',
  'en': 'English',
  'de': 'Deutsch',
  'es': 'Español',
  'fr': 'Français',
  'it': 'Italiano',
  'uk': 'Українська',
};

/// Dane konta: nick, język, zdjęcie i czy użytkownik przeszedł powitanie.
class Account {
  const Account({this.email, this.nickname, this.language = 'pl', this.avatarUrl, this.onboarded = false});

  final String? email;
  final String? nickname;
  final String language;
  final String? avatarUrl;
  final bool onboarded;

  Account copyWith({String? nickname, String? language, String? avatarUrl, bool? onboarded}) => Account(
    email: email,
    nickname: nickname ?? this.nickname,
    language: language ?? this.language,
    avatarUrl: avatarUrl ?? this.avatarUrl,
    onboarded: onboarded ?? this.onboarded,
  );
}

/// Sprawdza nick; null = w porządku.
bool isValidNickname(String text) {
  final t = text.trim();
  return t.isNotEmpty && t.length <= 40;
}

abstract class AccountRepository {
  Future<Account> load();
  Future<Account> save({String? nickname, String? language, bool? onboarded});

  /// Wgrywa zdjęcie profilowe (JPG/PNG/WebP, do 2 MB) i zwraca jego adres.
  Future<String> uploadAvatar(Uint8List bytes, String mimeType);

  /// Ustawia hasło do logowania e-mailem i hasłem.
  Future<void> setPassword(String password);

  /// Wszystkie dane konta do pobrania (prawo dostępu z RODO).
  Future<Map<String, dynamic>> exportData();

  /// Usuwa konto na zawsze i wylogowuje.
  Future<void> deleteAccount();
}

/// Wersja demo: dane w pamięci.
class InMemoryAccountRepository implements AccountRepository {
  InMemoryAccountRepository([Account? initial])
    : _account = initial ?? const Account(email: 'demo@podrozniczy.pl', nickname: 'Wika', onboarded: true);

  Account _account;
  String? password;

  /// Czy konto zostało usunięte (do testów).
  bool deleted = false;

  @override
  Future<Account> load() async => _account;

  @override
  Future<Account> save({String? nickname, String? language, bool? onboarded}) async =>
      _account = _account.copyWith(nickname: nickname, language: language, onboarded: onboarded);

  @override
  Future<String> uploadAvatar(Uint8List bytes, String mimeType) async {
    final url = Uri.dataFromBytes(bytes, mimeType: mimeType).toString();
    _account = _account.copyWith(avatarUrl: url);
    return url;
  }

  @override
  Future<void> setPassword(String password) async => this.password = password;

  @override
  Future<Map<String, dynamic>> exportData() async => {
    'account': {'email': _account.email, 'nickname': _account.nickname, 'language': _account.language},
  };

  @override
  Future<void> deleteAccount() async => deleted = true;
}

/// Wersja z Supabase: tabela profiles i schowek „avatars” (folder = id użytkownika).
class SupabaseAccountRepository implements AccountRepository {
  SupabaseAccountRepository(this._client);

  final SupabaseClient _client;

  User get _user {
    final u = _client.auth.currentUser;
    if (u == null) throw StateError('Użytkownik nie jest zalogowany');
    return u;
  }

  String? _publicUrl(String? path) => path == null ? null : _client.storage.from('avatars').getPublicUrl(path);

  Account _fromRow(Map<String, dynamic> row) => Account(
    email: _user.email,
    nickname: row['display_name'] as String?,
    language: (row['language'] as String?) ?? 'pl',
    avatarUrl: _publicUrl(row['avatar_path'] as String?),
    onboarded: row['onboarded_at'] != null,
  );

  @override
  Future<Account> load() async {
    final row = await _client
        .from('profiles')
        .select('display_name, language, avatar_path, onboarded_at')
        .eq('id', _user.id)
        .single();
    return _fromRow(row);
  }

  @override
  Future<Account> save({String? nickname, String? language, bool? onboarded}) async {
    final row = await _client
        .from('profiles')
        .update({
          'display_name': ?nickname?.trim(),
          'language': ?language,
          if (onboarded == true) 'onboarded_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', _user.id)
        .select('display_name, language, avatar_path, onboarded_at')
        .single();
    return _fromRow(row);
  }

  @override
  Future<String> uploadAvatar(Uint8List bytes, String mimeType) async {
    final ext = switch (mimeType) {
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => 'jpg',
    };
    // Nowa nazwa przy każdej zmianie, żeby przeglądarki nie pokazywały starego zdjęcia z pamięci.
    final path = '${_user.id}/avatar-${DateTime.now().millisecondsSinceEpoch}.$ext';
    final bucket = _client.storage.from('avatars');
    await bucket.uploadBinary(path, bytes, fileOptions: FileOptions(contentType: mimeType));
    final old = await _client.from('profiles').select('avatar_path').eq('id', _user.id).single();
    await _client.from('profiles').update({'avatar_path': path}).eq('id', _user.id);
    final oldPath = old['avatar_path'] as String?;
    if (oldPath != null && oldPath != path) {
      try {
        await bucket.remove([oldPath]);
      } catch (_) {
        // Stary plik zostanie; nie blokujemy zmiany zdjęcia.
      }
    }
    return _publicUrl(path)!;
  }

  @override
  Future<void> setPassword(String password) => _client.auth.updateUser(UserAttributes(password: password));

  @override
  Future<Map<String, dynamic>> exportData() async {
    final uid = _user.id;
    final results = await Future.wait<dynamic>([
      _client.from('profiles').select().eq('id', uid).single(),
      _client.from('traveler_profiles').select().eq('user_id', uid).maybeSingle(),
      _client.from('country_visits').select().eq('user_id', uid),
      _client.from('trip_plans').select().eq('user_id', uid),
      _client
          .from('trips')
          .select(
            'id, name, currency, budget_minor, created_at, trip_members(id, display_name, user_id), '
            'expenses(title, amount_minor, currency, category, spent_on, paid_by, original_amount_minor, '
            'original_currency, fx_rate, expense_shares(member_id, amount_minor)), '
            'settlements(from_member, to_member, amount_minor, created_at)',
          ),
      _client
          .from('location_shares')
          .select('trip_id, consented_at, expires_at, ghost, paused_until, lat, lon, accuracy_m, updated_at')
          .eq('user_id', uid),
      _client
          .from('weather_places')
          .select('name, country, lat, lon, start_date, end_date, created_at')
          .eq('user_id', uid),
    ]);
    return {
      'exported_at': DateTime.now().toUtc().toIso8601String(),
      'email': _user.email,
      'profile': results[0],
      'traveler_profile': results[1],
      'visited_countries': results[2],
      'trip_plans': results[3],
      'trips': results[4],
      'location_sharing': results[5],
      'weather_places': results[6],
    };
  }

  @override
  Future<void> deleteAccount() async {
    await _client.functions.invoke('delete-account', body: {'confirm': true});
    // Konta już nie ma, więc wylogowujemy tylko na tym urządzeniu.
    await _client.auth.signOut(scope: SignOutScope.local);
  }
}
