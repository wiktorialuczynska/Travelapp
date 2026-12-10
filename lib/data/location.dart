import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Punkt na Ziemi (stopnie) z dokładnością pomiaru w metrach.
class GeoPoint {
  const GeoPoint(this.lat, this.lon, {this.accuracyM});

  final double lat;
  final double lon;
  final double? accuracyM;

  /// Odległość po powierzchni Ziemi w metrach (wzór haversine).
  double distanceTo(GeoPoint other) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(other.lat - lat), dLon = rad(other.lon - lon);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) * math.cos(rad(other.lat)) * math.pow(math.sin(dLon / 2), 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(a)));
  }
}

/// Co widać o udostępnianiu jednej osoby.
enum ShareStatus {
  /// Jest ostatnia pozycja.
  live,

  /// Zgoda jest, ale pozycja jeszcze nie przyszła.
  waiting,

  /// Pauza do [SharedLocation.pausedUntil].
  paused,

  /// Tryb ducha: inni widzą tylko „ukryta”.
  hidden,
}

/// Zgoda jednej osoby na wyjeździe (wiersz location_shares).
class SharedLocation {
  const SharedLocation({
    required this.memberId,
    required this.expiresAt,
    this.ghost = false,
    this.pausedUntil,
    this.point,
    this.updatedAt,
  });

  final String memberId;
  final DateTime expiresAt;
  final bool ghost;
  final DateTime? pausedUntil;
  final GeoPoint? point;
  final DateTime? updatedAt;

  bool isPaused(DateTime now) => pausedUntil != null && pausedUntil!.isAfter(now);

  bool isExpired(DateTime now) => !expiresAt.isAfter(now);

  ShareStatus status(DateTime now) {
    if (ghost) return ShareStatus.hidden;
    if (isPaused(now)) return ShareStatus.paused;
    return point == null ? ShareStatus.waiting : ShareStatus.live;
  }

  /// Czy telefon ma wysyłać pozycję dla tej zgody.
  bool wantsUpdates(DateTime now) => !isExpired(now) && !ghost && !isPaused(now);

  factory SharedLocation.fromRow(Map<String, dynamic> r) {
    final lat = (r['lat'] as num?)?.toDouble(), lon = (r['lon'] as num?)?.toDouble();
    DateTime? time(String k) => r[k] == null ? null : DateTime.parse(r[k] as String).toLocal();
    return SharedLocation(
      memberId: r['member_id'] as String,
      expiresAt: time('expires_at')!,
      ghost: r['ghost'] as bool? ?? false,
      pausedUntil: time('paused_until'),
      point: lat == null || lon == null ? null : GeoPoint(lat, lon, accuracyM: (r['accuracy_m'] as num?)?.toDouble()),
      updatedAt: time('updated_at'),
    );
  }

  SharedLocation copyWith({
    DateTime? expiresAt,
    bool? ghost,
    DateTime? Function()? pausedUntil,
    GeoPoint? Function()? point,
    DateTime? Function()? updatedAt,
  }) => SharedLocation(
    memberId: memberId,
    expiresAt: expiresAt ?? this.expiresAt,
    ghost: ghost ?? this.ghost,
    pausedUntil: pausedUntil == null ? this.pausedUntil : pausedUntil(),
    point: point == null ? this.point : point(),
    updatedAt: updatedAt == null ? this.updatedAt : updatedAt(),
  );
}

/// Czy wysyłać pozycję teraz, a jeśli nie, to kiedy sprawdzić znowu (koniec pauzy).
typedef UploadPlan = ({bool active, DateTime? resumeAt});

UploadPlan planFor(Iterable<SharedLocation> mine, DateTime now) {
  DateTime? resume;
  for (final s in mine) {
    if (s.wantsUpdates(now)) return (active: true, resumeAt: null);
    if (!s.isExpired(now) && !s.ghost && s.isPaused(now)) {
      final at = s.pausedUntil!.isBefore(s.expiresAt) ? s.pausedUntil! : s.expiresAt;
      if (resume == null || at.isBefore(resume)) resume = at;
    }
  }
  return (active: false, resumeAt: resume);
}

/// Udostępnianie lokalizacji na wyjazdach (tabela location_shares i funkcje w Supabase).
abstract class LocationRepository {
  /// Zgody na wyjeździe, na bieżąco (Realtime).
  Stream<List<SharedLocation>> watch(String tripId);

  /// Włącza (albo odnawia) moje udostępnianie na [duration]; zwraca, kiedy wygaśnie.
  Future<DateTime> start(String tripId, Duration duration);

  /// Pauza (null = bez pauzy) i tryb ducha.
  Future<void> setPrivacy(String tripId, {required bool ghost, DateTime? pausedUntil});

  /// Wycofuje zgodę i kasuje moją ostatnią pozycję.
  Future<void> stop(String tripId);

  /// Wysyła moją pozycję do wszystkich wyjazdów, gdzie udostępniam; zwraca ich liczbę.
  Future<int> report(GeoPoint point);

  /// Czy mam choć jedną zgodę, dla której trzeba wysyłać pozycję, a jeśli nie,
  /// to kiedy najwcześniej skończy się pauza.
  Future<UploadPlan> uploadPlan();

  /// Sygnał po każdej mojej zmianie (start, pauza, stop), żeby telefon zaczął albo przestał wysyłać.
  Listenable get changes;
}

/// Wersja w pamięci: demo i testy.
class InMemoryLocationRepository implements LocationRepository {
  InMemoryLocationRepository({bool demo = false, DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    if (demo) _seed();
  }

  final DateTime Function() _clock;
  final _shares = <String, Map<String, SharedLocation>>{};
  final _controllers = <String, StreamController<List<SharedLocation>>>{};
  final _changes = ValueNotifier(0);

  /// Id mojego uczestnika na każdym wyjeździe (w demo „me”).
  final myMemberIds = <String, String>{};

  /// Wysłane pozycje (do testów).
  final reported = <GeoPoint>[];

  void _seed() {
    final now = _clock();
    _shares['lizbona'] = {
      'ola': SharedLocation(
        memberId: 'ola',
        expiresAt: now.add(const Duration(days: 3)),
        point: const GeoPoint(38.7108, -9.1365, accuracyM: 20),
        updatedAt: now.subtract(const Duration(minutes: 3)),
      ),
      'kuba': SharedLocation(memberId: 'kuba', expiresAt: now.add(const Duration(days: 3)), ghost: true),
    };
  }

  String _me(String tripId) => myMemberIds[tripId] ?? 'me';

  List<SharedLocation> _current(String tripId) {
    final now = _clock();
    return [
      for (final s in (_shares[tripId] ?? const <String, SharedLocation>{}).values)
        if (!s.isExpired(now)) s,
    ];
  }

  void _emit(String tripId) {
    _controllers[tripId]?.add(_current(tripId));
    _changes.value++;
  }

  @override
  Stream<List<SharedLocation>> watch(String tripId) {
    final c = _controllers.putIfAbsent(tripId, StreamController<List<SharedLocation>>.broadcast);
    return Stream.multi((out) {
      out.add(_current(tripId));
      final sub = c.stream.listen(out.add);
      out.onCancel = sub.cancel;
    });
  }

  @override
  Future<DateTime> start(String tripId, Duration duration) async {
    final expires = _clock().add(duration);
    final map = _shares.putIfAbsent(tripId, () => {});
    final old = map[_me(tripId)];
    map[_me(tripId)] = SharedLocation(
      memberId: _me(tripId),
      expiresAt: expires,
      point: old?.point,
      updatedAt: old?.updatedAt,
    );
    _emit(tripId);
    return expires;
  }

  @override
  Future<void> setPrivacy(String tripId, {required bool ghost, DateTime? pausedUntil}) async {
    final map = _shares[tripId];
    final mine = map?[_me(tripId)];
    if (mine == null) throw StateError('not_sharing');
    final hide = ghost || (pausedUntil != null && pausedUntil.isAfter(_clock()));
    map![_me(tripId)] = mine.copyWith(
      ghost: ghost,
      pausedUntil: () => pausedUntil,
      point: hide ? () => null : null,
      updatedAt: hide ? () => null : null,
    );
    _emit(tripId);
  }

  @override
  Future<void> stop(String tripId) async {
    _shares[tripId]?.remove(_me(tripId));
    _emit(tripId);
  }

  @override
  Future<int> report(GeoPoint point) async {
    reported.add(point);
    final now = _clock();
    var n = 0;
    for (final MapEntry(key: tripId, value: map) in _shares.entries) {
      final mine = map[_me(tripId)];
      if (mine == null || !mine.wantsUpdates(now)) continue;
      map[_me(tripId)] = mine.copyWith(point: () => point, updatedAt: () => now);
      _controllers[tripId]?.add(_current(tripId));
      n++;
    }
    return n;
  }

  @override
  Future<UploadPlan> uploadPlan() async => planFor([for (final e in _shares.entries) ?e.value[_me(e.key)]], _clock());

  @override
  Listenable get changes => _changes;
}

class SupabaseLocationRepository implements LocationRepository {
  SupabaseLocationRepository(this._client);

  final SupabaseClient _client;
  final _changes = ValueNotifier(0);

  void _changed() => _changes.value++;

  @override
  Stream<List<SharedLocation>> watch(String tripId) =>
      _client.from('location_shares').stream(primaryKey: ['trip_id', 'member_id']).eq('trip_id', tripId).map((rows) {
        final now = DateTime.now();
        return [
          for (final r in rows)
            if (!SharedLocation.fromRow(r).isExpired(now)) SharedLocation.fromRow(r),
        ];
      });

  @override
  Future<DateTime> start(String tripId, Duration duration) async {
    final res = await _client.rpc('start_location_sharing', params: {'p_trip': tripId, 'p_hours': duration.inHours});
    _changed();
    return DateTime.parse(res as String).toLocal();
  }

  @override
  Future<void> setPrivacy(String tripId, {required bool ghost, DateTime? pausedUntil}) async {
    await _client.rpc(
      'set_location_privacy',
      params: {'p_trip': tripId, 'p_ghost': ghost, 'p_paused_until': pausedUntil?.toUtc().toIso8601String()},
    );
    _changed();
  }

  @override
  Future<void> stop(String tripId) async {
    await _client.rpc('stop_location_sharing', params: {'p_trip': tripId});
    _changed();
  }

  @override
  Future<int> report(GeoPoint point) async {
    final res = await _client.rpc(
      'report_location',
      params: {'p_lat': point.lat, 'p_lon': point.lon, 'p_accuracy': point.accuracyM},
    );
    return (res as num?)?.toInt() ?? 0;
  }

  @override
  Future<UploadPlan> uploadPlan() async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) return (active: false, resumeAt: null);
    final rows = await _client
        .from('location_shares')
        .select('member_id, expires_at, ghost, paused_until')
        .eq('user_id', uid);
    return planFor(rows.map(SharedLocation.fromRow), DateTime.now());
  }

  @override
  Listenable get changes => _changes;
}
