import 'package:supabase_flutter/supabase_flutter.dart';

/// Status kraju na mapie. Wartości zgodne z bazą (country_visits.status).
enum VisitStatus {
  visited('visited'),
  planned('planned');

  const VisitStatus(this.dbValue);
  final String dbValue;

  static VisitStatus? fromDb(String? v) => VisitStatus.values.where((s) => s.dbValue == v).firstOrNull;
}

/// Kraje odwiedzone i planowane przez użytkownika.
abstract class CountryVisitsRepository {
  /// Kod ISO → status.
  Future<Map<String, VisitStatus>> load();

  /// Ustawia status; null usuwa kraj z mapy.
  Future<void> set(String iso, VisitStatus? status);
}

class InMemoryCountryVisitsRepository implements CountryVisitsRepository {
  InMemoryCountryVisitsRepository([Map<String, VisitStatus>? initial]) : _visits = {...?initial};

  /// Przykładowe dane trybu demo.
  factory InMemoryCountryVisitsRepository.demo() => InMemoryCountryVisitsRepository({
    for (final iso in ['PL', 'DE', 'CZ', 'SK', 'AT', 'HU', 'HR', 'IT', 'FR', 'ES', 'GR', 'GB', 'NL'])
      iso: VisitStatus.visited,
    for (final iso in ['PT', 'JP']) iso: VisitStatus.planned,
  });

  final Map<String, VisitStatus> _visits;

  @override
  Future<Map<String, VisitStatus>> load() async => {..._visits};

  @override
  Future<void> set(String iso, VisitStatus? status) async =>
      status == null ? _visits.remove(iso) : _visits[iso] = status;
}

class SupabaseCountryVisitsRepository implements CountryVisitsRepository {
  SupabaseCountryVisitsRepository(this._client);

  final SupabaseClient _client;

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw StateError('Użytkownik nie jest zalogowany');
    return id;
  }

  @override
  Future<Map<String, VisitStatus>> load() async {
    final rows = await _client.from('country_visits').select('country_code, status').eq('user_id', _uid);
    return {
      for (final r in rows)
        if (VisitStatus.fromDb(r['status'] as String?) case final s?) r['country_code'] as String: s,
    };
  }

  @override
  Future<void> set(String iso, VisitStatus? status) async {
    final table = _client.from('country_visits');
    if (status == null) {
      await table.delete().eq('user_id', _uid).eq('country_code', iso);
    } else {
      await table.upsert({'user_id': _uid, 'country_code': iso, 'status': status.dbValue});
    }
  }
}
