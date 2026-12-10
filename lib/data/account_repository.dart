import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Języki aplikacji (kod -> nazwa w tym języku).
const appLanguages = {'pl': 'Polski', 'en': 'English'};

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
}

/// Wersja demo: dane w pamięci.
class InMemoryAccountRepository implements AccountRepository {
  InMemoryAccountRepository([Account? initial])
    : _account = initial ?? const Account(email: 'demo@podrozniczy.pl', nickname: 'Wika', onboarded: true);

  Account _account;
  String? password;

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
}
