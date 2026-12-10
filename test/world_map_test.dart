import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

import 'package:podrozniczy/l10n/app_localizations.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/countries.dart';
import 'package:podrozniczy/data/country_visits_repository.dart';
import 'package:podrozniczy/features/map/world_map_screen.dart';

/// Dwa „kraje” w kształcie prostokątów, żeby testować dotknięcia mapy.
List<Country> fakeCountries() => [
  Country(
    iso: 'AA',
    name: 'Alfa',
    isUnMember: true,
    rings: [
      Float32List.fromList([-180, 90, 0, 90, 0, -90, -180, -90]),
    ],
  ),
  Country(
    iso: 'BB',
    name: 'Beta',
    isUnMember: true,
    rings: [
      Float32List.fromList([0, 90, 180, 90, 180, -90, 0, -90]),
    ],
  ),
];

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('granice krajów (prawdziwe dane)', () {
    late List<Country> countries;
    setUpAll(() => countries = parseCountries(File('assets/geo/countries.json').readAsStringSync()));

    test('ma ponad 200 krajów, 195 państw z polskimi nazwami', () {
      expect(countries.length, greaterThan(200));
      expect(countries.firstWhere((c) => c.iso == 'PL').name, 'Polska');
      expect(countries.firstWhere((c) => c.iso == 'DE').name, 'Niemcy');
      expect(countries.map((c) => c.iso).toSet().length, countries.length, reason: 'kody ISO bez powtórzeń');
      expect(countries.where((c) => c.isUnMember).length, worldCountryCount);
      expect(countries.firstWhere((c) => c.iso == 'GL').isUnMember, isFalse); // Grenlandia to terytorium Danii
    });

    test('nazwy krajów w każdym języku aplikacji', () {
      final de = countries.firstWhere((c) => c.iso == 'DE');
      expect(de.nameIn('pl'), 'Niemcy');
      expect(de.nameIn('en'), 'Germany');
      expect(de.nameIn('de'), 'Deutschland');
      expect(de.nameIn('es'), 'Alemania');
      expect(de.nameIn('fr'), 'Allemagne');
      expect(de.nameIn('it'), 'Germania');
      expect(de.nameIn('uk'), 'Німеччина');
      for (final lang in ['de', 'es', 'fr', 'it', 'uk']) {
        expect(countries.where((c) => c.isUnMember && c.names[lang] == null), isEmpty, reason: lang);
      }
    });

    test('rozpoznaje kraj po współrzędnych', () {
      expect(countryAt(countries, 21.01, 52.23)?.iso, 'PL'); // Warszawa
      expect(countryAt(countries, -7.91, 38.57)?.iso, 'PT'); // Évora
      expect(countryAt(countries, 139.69, 35.69)?.iso, 'JP'); // Tokio
      expect(countryAt(countries, 27.48, -29.31)?.iso, 'LS'); // Maseru: Lesotho wewnątrz RPA
      expect(countryAt(countries, -30.0, 30.0), isNull); // Atlantyk
    });
  });

  test('polskie formy i procent', () {
    final l = lookupL(const Locale('pl'));
    expect(l.mapVisitedTitle(0), 'Zaznacz, gdzie byłaś');
    expect(l.mapVisitedTitle(1), 'Byłam w 1 kraju');
    expect(l.mapVisitedTitle(23), 'Byłam w 23 krajach');
    expect(lookupL(const Locale('en')).mapVisitedTitle(23), '23 countries visited');
    expect(formatPercent(23 / 195, 'en'), '11.8%');
    expect(formatPercent(23 / 195), '11,8%');
  });

  testWidgets('dotknięcie kraju i oznaczenie go jako odwiedzony zapisuje się', (tester) async {
    final repo = InMemoryCountryVisitsRepository();
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WorldMapScreen(repository: repo, countriesLoader: () async => fakeCountries()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Zaznacz, gdzie byłaś'), findsOneWidget);

    final map = tester.getRect(find.byKey(const Key('world-map')));
    await tester.tapAt(map.centerRight - Offset(map.width / 4, 0)); // prawa połowa = Beta
    await tester.pumpAndSettle();
    expect(find.text('Beta'), findsWidgets);
    await tester.tap(find.text('Byłam tu'));
    await tester.pumpAndSettle();

    expect(await repo.load(), {'BB': VisitStatus.visited});
    expect(find.text('Byłam w 1 kraju'), findsOneWidget);
    expect(find.text('0,5%'), findsOneWidget);
  });

  testWidgets('wyszukiwarka krajów i usuwanie z mapy', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = InMemoryCountryVisitsRepository({'AA': VisitStatus.planned});
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WorldMapScreen(repository: repo, countriesLoader: () async => fakeCountries()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Planuję (1)'), findsOneWidget);

    await tester.tap(find.text('Znajdź kraj'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('country-search')), 'alf');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Alfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Usuń z mapy'));
    await tester.pumpAndSettle();

    expect(await repo.load(), isEmpty);
    expect(find.text('Planuję (1)'), findsNothing);
  });

  test('punkt w wielokącie', () {
    final square = Float32List.fromList([0, 0, 10, 0, 10, 10, 0, 10]);
    expect(pointInRing(square, 5, 5), isTrue);
    expect(pointInRing(square, 15, 5), isFalse);
  });

  test('Mapa: punkt na ekranie → współrzędne (bez Antarktydy)', () {
    const size = Size(720, 284);
    expect(mapToLonLat(Offset.zero, size), (-180.0, 84.0));
    final (lon, lat) = mapToLonLat(const Offset(360, 284), size);
    expect(lon, 0);
    expect(lat, closeTo(-58, 1e-9));
  });
}
