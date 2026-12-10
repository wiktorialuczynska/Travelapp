import 'package:supabase_flutter/supabase_flutter.dart';

import 'weather.dart';

/// Ocena jednego miesiąca w miejscu (szacunki AI): 1 = mało/tanio/spokojnie, 3 = dużo/drogo/dużo atrakcji.
class SeasonMonth {
  const SeasonMonth({
    required this.month,
    required this.crowds,
    required this.prices,
    required this.attractions,
    this.note = '',
  });

  final int month;
  final int crowds;
  final int prices;
  final int attractions;
  final String note;

  factory SeasonMonth.fromJson(Map<String, dynamic> j) => SeasonMonth(
    month: j['month'] as int,
    crowds: (j['crowds'] as int).clamp(1, 3),
    prices: (j['prices'] as int).clamp(1, 3),
    attractions: (j['attractions'] as int).clamp(1, 3),
    note: (j['note'] as String?) ?? '',
  );
}

class SeasonNotes {
  const SeasonNotes({required this.summary, required this.months});

  final String summary;

  /// 12 miesięcy po kolei.
  final List<SeasonMonth> months;

  factory SeasonNotes.fromJson(Map<String, dynamic> j) => SeasonNotes(
    summary: (j['summary'] as String?) ?? '',
    months: [for (final m in j['months'] as List) SeasonMonth.fromJson(m as Map<String, dynamic>)]
      ..sort((a, b) => a.month.compareTo(b.month)),
  );
}

class BestTimeException implements Exception {
  const BestTimeException(this.code);

  /// limit (dzienny limit nowych miejsc), off (AI nie ustawione), busy, other
  final String code;
}

abstract class BestTimeRepository {
  Future<SeasonNotes> season({
    required String place,
    required String country,
    required double lat,
    required double lon,
    required String language,
  });
}

/// Przykładowe oceny (tryb demo i testy): szczyt sezonu latem danej półkuli.
class DemoBestTimeRepository implements BestTimeRepository {
  const DemoBestTimeRepository();

  static const _notes = {
    1: 'Po świętach spokojnie i tanio, część atrakcji krócej otwarta.',
    2: 'Karnawał w wielu miastach regionu.',
    3: 'Wiosna: pierwsze kwiaty i mniej ludzi niż latem.',
    4: 'Wielkanoc: więcej turystów w długi weekend.',
    5: 'Ciepło, ale jeszcze przed wakacyjnym szczytem.',
    6: 'Festyny i święta lokalne, długie dni.',
    7: 'Szczyt wakacji: najwięcej ludzi i najwyższe ceny.',
    8: 'Nadal tłoczno, w upały najlepiej zwiedzać rano.',
    9: 'Po wakacjach: ciepłe morze i spokojniej.',
    10: 'Złota jesień i sezon na lokalne wina.',
    11: 'Najtańszy miesiąc, częściej pada.',
    12: 'Jarmarki i świąteczne iluminacje.',
  };

  @override
  Future<SeasonNotes> season({
    required String place,
    required String country,
    required double lat,
    required double lon,
    required String language,
  }) async {
    final peak = lat >= 0 ? 7 : 1;
    int level(int m, {int shift = 0}) {
      final d = ((m - peak - shift) % 12 + 12) % 12;
      final dist = d > 6 ? 12 - d : d;
      return dist <= 1 ? 3 : (dist <= 3 ? 2 : 1);
    }

    return SeasonNotes(
      summary: 'Najprzyjemniej wiosną i wczesną jesienią: ciepło, a turystów i cen mniej niż w wakacje.',
      months: [
        for (var m = 1; m <= 12; m++)
          SeasonMonth(
            month: m,
            crowds: level(m),
            prices: level(m),
            attractions: m == peak || (m - peak).abs() == 3 || m == 12 ? 3 : 2,
            note: _notes[lat >= 0 ? m : ((m + 5) % 12) + 1]!,
          ),
      ],
    );
  }
}

class SupabaseBestTimeRepository implements BestTimeRepository {
  SupabaseBestTimeRepository(this._client);

  final SupabaseClient _client;
  final _cache = <String, SeasonNotes>{};

  @override
  Future<SeasonNotes> season({
    required String place,
    required String country,
    required double lat,
    required double lon,
    required String language,
  }) async {
    final key = '${lat.toStringAsFixed(1)},${lon.toStringAsFixed(1)},$language';
    final hit = _cache[key];
    if (hit != null) return hit;
    try {
      final res = await _client.functions.invoke(
        'best-time',
        body: {'place': place, 'country': country, 'lat': lat, 'lon': lon, 'language': language},
      );
      return _cache[key] = SeasonNotes.fromJson(Map<String, dynamic>.from(res.data as Map));
    } on FunctionException catch (e) {
      final code = e.details is Map ? (e.details as Map)['error'] : null;
      throw BestTimeException(switch (code) {
        'daily_limit' => 'limit',
        'not_configured' => 'off',
        'busy' => 'busy',
        _ => 'other',
      });
    }
  }
}

/// Czego szuka osoba: ciepła (upał zamiast umiarkowanego ciepła), mniej ludzi, niższych cen.
class BestTimePrefs {
  const BestTimePrefs({this.warm = false, this.avoidCrowds = false, this.budget = false});

  final bool warm;
  final bool avoidCrowds;
  final bool budget;

  BestTimePrefs copyWith({bool? warm, bool? avoidCrowds, bool? budget}) => BestTimePrefs(
    warm: warm ?? this.warm,
    avoidCrowds: avoidCrowds ?? this.avoidCrowds,
    budget: budget ?? this.budget,
  );
}

/// Wynik miesiąca: części od 0 do 1 (null, gdy brak danych) i razem od 0 do 10.
class MonthScore {
  const MonthScore({
    required this.month,
    required this.total,
    this.weather,
    this.crowds,
    this.prices,
    this.attractions,
    this.climate,
    this.season,
  });

  final int month;
  final double total;
  final double? weather;
  final double? crowds;
  final double? prices;
  final double? attractions;
  final ClimateMonth? climate;
  final SeasonMonth? season;
}

/// Pogoda z wieloletnich średnich: temperatura w dzień w przyjemnym zakresie i niewiele deszczu.
double? weatherScore(ClimateMonth? c, {bool warm = false}) {
  final tmax = c?.tmax;
  if (c == null || tmax == null) return null;
  final (lo, hi) = warm ? (26.0, 33.0) : (20.0, 27.0);
  final off = tmax < lo ? lo - tmax : (tmax > hi ? tmax - hi : 0.0);
  final temp = (1 - off * 0.08).clamp(0.0, 1.0);
  final rain = (((c.precip ?? 0) - 50) / 250).clamp(0.0, 0.6);
  return (temp - rain).clamp(0.0, 1.0);
}

double _less(int level) => const {1: 1.0, 2: 0.55, 3: 0.1}[level]!;
double _more(int level) => const {1: 0.2, 2: 0.6, 3: 1.0}[level]!;

/// Łączy pogodę i oceny AI w wynik dla każdego miesiąca; brak części zmniejsza jej wagę do zera.
List<MonthScore> scoreMonths(List<ClimateMonth> climate, SeasonNotes? notes, BestTimePrefs prefs) {
  return [
    for (var m = 1; m <= 12; m++)
      () {
        final c = climate.where((x) => x.month == m).firstOrNull;
        final s = notes?.months.where((x) => x.month == m).firstOrNull;
        final parts = <(double?, double)>[
          (weatherScore(c, warm: prefs.warm), 0.4),
          (s == null ? null : _less(s.crowds), prefs.avoidCrowds ? 0.4 : 0.2),
          (s == null ? null : _less(s.prices), prefs.budget ? 0.4 : 0.2),
          (s == null ? null : _more(s.attractions), 0.2),
        ];
        var sum = 0.0, weights = 0.0;
        for (final (v, w) in parts) {
          if (v == null) continue;
          sum += v * w;
          weights += w;
        }
        final total = weights == 0 ? 0.0 : (sum / weights * 100).round() / 10;
        return MonthScore(
          month: m,
          total: total,
          weather: parts[0].$1,
          crowds: parts[1].$1,
          prices: parts[2].$1,
          attractions: parts[3].$1,
          climate: c,
          season: s,
        );
      }(),
  ];
}

/// Najlepsze miesiące (do [count]), od najlepszego; przy remisie wcześniejszy miesiąc.
List<int> bestMonths(List<MonthScore> scores, {int count = 3}) {
  final sorted = [...scores.where((s) => s.total > 0)]
    ..sort((a, b) {
      final byTotal = b.total.compareTo(a.total);
      return byTotal != 0 ? byTotal : a.month.compareTo(b.month);
    });
  return [for (final s in sorted.take(count)) s.month];
}
