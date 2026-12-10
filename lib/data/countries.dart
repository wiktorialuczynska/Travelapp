import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/services.dart';

/// Kraj na mapie świata. Granice: Natural Earth 1:50m (domena publiczna).
class Country {
  Country({
    required this.iso,
    required this.name,
    String? nameEn,
    this.names = const {},
    required this.isUnMember,
    required this.rings,
  }) : nameEn = nameEn ?? name;

  /// Kod ISO 3166-1 alfa-2, np. "PT".
  final String iso;

  /// Nazwa po polsku.
  final String name;

  /// Nazwa po angielsku.
  final String nameEn;

  /// Nazwy w pozostałych językach aplikacji (de, es, fr, it, uk).
  final Map<String, String> names;

  /// Nazwa w języku aplikacji (kod języka, np. „pl”, „en”, „de”); gdy brak, po angielsku.
  String nameIn(String language) {
    final code = language.split(RegExp('[_-]')).first;
    if (code == 'pl') return name;
    if (code == 'en') return nameEn;
    return names[code] ?? nameEn;
  }

  /// Czy liczy się do „% świata” (państwo, a nie terytorium zależne).
  final bool isUnMember;

  /// Obrysy w stopniach: [lon0, lat0, lon1, lat1, ...] dla każdej części kraju.
  final List<Float32List> rings;

  Path? _path;

  /// Ścieżka w układzie mapy 360 × 180 (x = lon + 180, y = 90 − lat).
  Path get path => _path ??= _buildPath();

  Path _buildPath() {
    final p = Path();
    for (final r in rings) {
      p.moveTo(r[0] + 180, 90 - r[1]);
      for (var i = 2; i < r.length; i += 2) {
        p.lineTo(r[i] + 180, 90 - r[i + 1]);
      }
      p.close();
    }
    return p;
  }

  Rect get bounds => path.getBounds();

  /// Czy punkt (długość, szerokość geograficzna) leży w kraju.
  bool contains(double lon, double lat) => rings.any((r) => pointInRing(r, lon, lat));
}

/// Test „punkt w wielokącie” metodą promienia.
bool pointInRing(Float32List r, double x, double y) {
  var inside = false;
  final n = r.length ~/ 2;
  for (var i = 0, j = n - 1; i < n; j = i++) {
    final xi = r[i * 2], yi = r[i * 2 + 1];
    final xj = r[j * 2], yj = r[j * 2 + 1];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inside = !inside;
  }
  return inside;
}

/// Liczba państw, od której liczymy % świata (193 członków ONZ + Watykan + Palestyna).
const worldCountryCount = 195;

List<Country> parseCountries(String json) {
  final data = jsonDecode(json) as Map<String, dynamic>;
  return [
    for (final c in data['countries'] as List)
      Country(
        iso: c['iso'] as String,
        name: c['name'] as String,
        nameEn: c['name_en'] as String?,
        names: {
          for (final l in const ['de', 'es', 'fr', 'it', 'uk'])
            if (c['name_$l'] case final String n) l: n,
        },
        isUnMember: c['un'] as bool,
        rings: [
          for (final r in c['rings'] as List) Float32List.fromList([for (final v in r as List) (v as num).toDouble()]),
        ],
      ),
  ]..sort((a, b) => a.name.compareTo(b.name));
}

Future<List<Country>> loadCountries([AssetBundle? bundle]) async =>
    parseCountries(await (bundle ?? rootBundle).loadString('assets/geo/countries.json'));

/// Kraj w punkcie mapy; przy nakładaniu (np. Lesotho w RPA) wygrywa mniejszy.
Country? countryAt(List<Country> countries, double lon, double lat) {
  Country? best;
  double bestArea = double.infinity;
  for (final c in countries) {
    final b = c.bounds;
    if (!b.contains(Offset(lon + 180, 90 - lat))) continue;
    if (!c.contains(lon, lat)) continue;
    final area = b.width * b.height;
    if (area < bestArea) {
      best = c;
      bestArea = area;
    }
  }
  return best;
}
