import 'package:supabase_flutter/supabase_flutter.dart';

import 'traveler_profile.dart';

/// Odczyt i zapis preferencji podróżnika.
abstract class ProfileRepository {
  Future<TravelerProfile> load();
  Future<void> save(TravelerProfile profile);
}

/// Wersja demo: trzyma dane w pamięci (bez logowania, do testów i makiet).
class InMemoryProfileRepository implements ProfileRepository {
  InMemoryProfileRepository([TravelerProfile? initial])
    : _profile = initial ?? const TravelerProfile(interests: {'Jedzenie', 'Widoki', 'Historia'}, birthYear: 2000);

  TravelerProfile _profile;

  @override
  Future<TravelerProfile> load() async => _profile;

  @override
  Future<void> save(TravelerProfile profile) async => _profile = profile;
}

/// Wersja z bazą Supabase: tabela traveler_profiles zalogowanego użytkownika.
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw StateError('Użytkownik nie jest zalogowany');
    return id;
  }

  @override
  Future<TravelerProfile> load() async {
    final row = await _client.from('traveler_profiles').select().eq('user_id', _uid).maybeSingle();
    return row == null ? const TravelerProfile() : TravelerProfile.fromRow(row);
  }

  @override
  Future<void> save(TravelerProfile profile) async {
    await _client.from('traveler_profiles').upsert({
      'user_id': _uid,
      ...profile.toRow(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
