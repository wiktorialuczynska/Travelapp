import 'dart:math' as math;

import 'package:supabase_flutter/supabase_flutter.dart';

/// Miejsce, w którym będę (miasto z datami pobytu), do śledzenia pogody.
class WeatherPlace {
  const WeatherPlace({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.country = '',
    this.start,
    this.end,
  });

  final String id;
  final String name;
  final String country;
  final double lat;
  final double lon;
  final DateTime? start;
  final DateTime? end;

  factory WeatherPlace.fromRow(Map<String, dynamic> r) => WeatherPlace(
    id: r['id'] as String,
    name: r['name'] as String,
    country: (r['country'] as String?) ?? '',
    lat: (r['lat'] as num).toDouble(),
    lon: (r['lon'] as num).toDouble(),
    start: r['start_date'] == null ? null : DateTime.parse(r['start_date'] as String),
    end: r['end_date'] == null ? null : DateTime.parse(r['end_date'] as String),
  );

  WeatherPlace withDates(DateTime? start, DateTime? end) =>
      WeatherPlace(id: id, name: name, country: country, lat: lat, lon: lon, start: start, end: end);
}

/// Rodzaj pogody (z kodów MET Norway, bez pory dnia).
enum Sky { clear, partly, cloudy, rain, sleet, snow, fog, storm }

Sky skyFromSymbol(String symbol) {
  if (symbol.contains('thunder')) return Sky.storm;
  if (symbol.contains('sleet')) return Sky.sleet;
  if (symbol.contains('snow')) return Sky.snow;
  if (symbol.contains('rain')) return Sky.rain;
  if (symbol.contains('fog')) return Sky.fog;
  if (symbol == 'cloudy') return Sky.cloudy;
  if (symbol.contains('partlycloudy')) return Sky.partly;
  return Sky.clear;
}

class ForecastDay {
  const ForecastDay({
    required this.date,
    required this.tmax,
    required this.tmin,
    required this.precip,
    required this.sky,
  });

  final DateTime date;
  final int tmax;
  final int tmin;

  /// Opady w mm na dobę.
  final double precip;
  final Sky sky;

  factory ForecastDay.fromJson(Map<String, dynamic> j) => ForecastDay(
    date: DateTime.parse(j['date'] as String),
    tmax: (j['tmax'] as num).round(),
    tmin: (j['tmin'] as num).round(),
    precip: (j['precip'] as num).toDouble(),
    sky: skyFromSymbol(j['symbol'] as String),
  );
}

/// Średnie z wielu lat dla miesiąca (NASA POWER).
class ClimateMonth {
  const ClimateMonth({required this.month, this.tmax, this.tmin, this.precip, this.humidity});

  final int month;
  final double? tmax;
  final double? tmin;

  /// Suma opadów w miesiącu, mm.
  final int? precip;
  final int? humidity;

  factory ClimateMonth.fromJson(Map<String, dynamic> j) => ClimateMonth(
    month: j['month'] as int,
    tmax: (j['tmax'] as num?)?.toDouble(),
    tmin: (j['tmin'] as num?)?.toDouble(),
    precip: (j['precip'] as num?)?.round(),
    humidity: (j['humidity'] as num?)?.round(),
  );
}

/// Ile dni naprzód sięga prognoza (MET Norway: 9 dni).
const forecastDays = 9;

class WeatherException implements Exception {
  const WeatherException(this.code);

  /// limit, busy, other
  final String code;
}

abstract class WeatherRepository {
  Future<List<WeatherPlace>> places();
  Future<WeatherPlace> addPlace({
    required String name,
    required String country,
    required double lat,
    required double lon,
    DateTime? start,
    DateTime? end,
  });
  Future<void> setDates(String id, DateTime? start, DateTime? end);
  Future<void> removePlace(String id);
  Future<List<ForecastDay>> forecast(double lat, double lon);
  Future<List<ClimateMonth>> climate(double lat, double lon);
}

String _day(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Przykładowe dane (tryb demo i testy): prognoza i klimat liczone z szerokości geograficznej.
class InMemoryWeatherRepository implements WeatherRepository {
  InMemoryWeatherRepository({bool demo = false, DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    if (demo) {
      final today = _today();
      _places.addAll([
        WeatherPlace(
          id: 'lizbona',
          name: 'Lizbona',
          country: 'Portugalia',
          lat: 38.72,
          lon: -9.14,
          start: today.add(const Duration(days: 3)),
          end: today.add(const Duration(days: 6)),
        ),
        WeatherPlace(
          id: 'tokio',
          name: 'Tokio',
          country: 'Japonia',
          lat: 35.68,
          lon: 139.69,
          start: today.add(const Duration(days: 75)),
          end: today.add(const Duration(days: 85)),
        ),
      ]);
    }
  }

  final DateTime Function() _clock;
  final _places = <WeatherPlace>[];
  int _next = 0;

  DateTime _today() {
    final n = _clock();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  Future<List<WeatherPlace>> places() async => List.of(_places);

  @override
  Future<WeatherPlace> addPlace({
    required String name,
    required String country,
    required double lat,
    required double lon,
    DateTime? start,
    DateTime? end,
  }) async {
    if (_places.length >= 30) throw const WeatherException('limit');
    final p = WeatherPlace(id: 'p${_next++}', name: name, country: country, lat: lat, lon: lon, start: start, end: end);
    _places.add(p);
    return p;
  }

  @override
  Future<void> setDates(String id, DateTime? start, DateTime? end) async {
    final i = _places.indexWhere((p) => p.id == id);
    if (i >= 0) _places[i] = _places[i].withDates(start, end);
  }

  @override
  Future<void> removePlace(String id) async => _places.removeWhere((p) => p.id == id);

  @override
  Future<List<ForecastDay>> forecast(double lat, double lon) async {
    final today = _today();
    final base = 30 - lat.abs() * 0.45;
    const skies = [
      Sky.clear,
      Sky.partly,
      Sky.partly,
      Sky.rain,
      Sky.cloudy,
      Sky.clear,
      Sky.storm,
      Sky.partly,
      Sky.clear,
    ];
    return [
      for (var i = 0; i < forecastDays; i++)
        ForecastDay(
          date: today.add(Duration(days: i)),
          tmax: (base + 3 * math.sin(i / 2)).round(),
          tmin: (base - 8 + 2 * math.sin(i / 3)).round(),
          precip: switch (skies[i]) {
            Sky.rain => 4.2,
            Sky.storm => 11.0,
            _ => 0,
          },
          sky: skies[i],
        ),
    ];
  }

  @override
  Future<List<ClimateMonth>> climate(double lat, double lon) async {
    // Półkula północna: najcieplej w lipcu, południowa: w styczniu.
    final north = lat >= 0;
    final mean = 31 - lat.abs() * 0.35;
    return [
      for (var m = 1; m <= 12; m++)
        () {
          final phase = math.cos((m - (north ? 7 : 1)) / 12 * 2 * math.pi);
          final tmax = mean + 6 * phase;
          return ClimateMonth(
            month: m,
            tmax: (tmax * 10).round() / 10,
            tmin: ((tmax - 8) * 10).round() / 10,
            precip: (70 - 50 * phase).round(),
            humidity: (70 - 8 * phase).round(),
          );
        }(),
    ];
  }
}

class SupabaseWeatherRepository implements WeatherRepository {
  SupabaseWeatherRepository(this._client);

  final SupabaseClient _client;

  /// Prognozy i klimat w pamięci na czas działania aplikacji (serwer i tak pamięta je dłużej).
  final _forecasts = <String, (DateTime, List<ForecastDay>)>{};
  final _climates = <String, List<ClimateMonth>>{};

  @override
  Future<List<WeatherPlace>> places() async {
    final rows = await _client
        .from('weather_places')
        .select('id, name, country, lat, lon, start_date, end_date')
        .order('start_date', nullsFirst: false)
        .order('created_at');
    return [for (final r in rows) WeatherPlace.fromRow(r)];
  }

  @override
  Future<WeatherPlace> addPlace({
    required String name,
    required String country,
    required double lat,
    required double lon,
    DateTime? start,
    DateTime? end,
  }) async {
    try {
      final row = await _client
          .from('weather_places')
          .insert({
            'name': name,
            'country': country,
            'lat': lat,
            'lon': lon,
            'start_date': start == null ? null : _day(start),
            'end_date': end == null ? null : _day(end),
          })
          .select('id, name, country, lat, lon, start_date, end_date')
          .single();
      return WeatherPlace.fromRow(row);
    } on PostgrestException catch (e) {
      if (e.message.contains('weather_places_limit')) throw const WeatherException('limit');
      rethrow;
    }
  }

  @override
  Future<void> setDates(String id, DateTime? start, DateTime? end) => _client
      .from('weather_places')
      .update({'start_date': start == null ? null : _day(start), 'end_date': end == null ? null : _day(end)})
      .eq('id', id);

  @override
  Future<void> removePlace(String id) => _client.from('weather_places').delete().eq('id', id);

  Future<Map> _call(Map<String, dynamic> body) async {
    try {
      final res = await _client.functions.invoke('weather', body: body);
      return res.data as Map;
    } on FunctionException catch (e) {
      final code = e.details is Map ? (e.details as Map)['error'] : null;
      throw WeatherException(code == 'busy' ? 'busy' : 'other');
    }
  }

  @override
  Future<List<ForecastDay>> forecast(double lat, double lon) async {
    final key = '${lat.toStringAsFixed(2)},${lon.toStringAsFixed(2)}';
    final hit = _forecasts[key];
    if (hit != null && DateTime.now().difference(hit.$1) < const Duration(minutes: 30)) return hit.$2;
    final data = await _call({'action': 'forecast', 'lat': lat, 'lon': lon});
    final days = [for (final d in data['days'] as List) ForecastDay.fromJson(d as Map<String, dynamic>)];
    _forecasts[key] = (DateTime.now(), days);
    return days;
  }

  @override
  Future<List<ClimateMonth>> climate(double lat, double lon) async {
    final key = '${(lat * 2).round()},${(lon * 2).round()}';
    final hit = _climates[key];
    if (hit != null) return hit;
    final data = await _call({'action': 'climate', 'lat': lat, 'lon': lon});
    return _climates[key] = [for (final m in data['months'] as List) ClimateMonth.fromJson(m as Map<String, dynamic>)];
  }
}
