import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

import 'package:podrozniczy/l10n/app_localizations.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/countries.dart';
import 'package:podrozniczy/data/country_visits_repository.dart';
import 'package:podrozniczy/features/map/globe.dart';
import 'package:podrozniczy/features/map/globe_map.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  setUp(() => SharedPreferences.setMockInitialValues({}));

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
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = InMemoryCountryVisitsRepository();
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WorldMapScreen(repository: repo, countriesLoader: () async => fakeCountries(), autoRotate: false),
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

  testWidgets('przełącznik Globus | Mapa, stuknięcie na płaskiej mapie i zdrapka zapamiętane', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = InMemoryCountryVisitsRepository();
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WorldMapScreen(repository: repo, countriesLoader: () async => fakeCountries(), autoRotate: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    GlobeMapState state() => tester.state<GlobeMapState>(find.byType(GlobeMap));
    expect(state().morph, 0);

    await tester.tap(find.text('Mapa'));
    await tester.pump(const Duration(milliseconds: 16)); // przebudowa
    await tester.pump(const Duration(milliseconds: 16)); // pierwsza klatka animacji
    await tester.pump(const Duration(milliseconds: 550));
    expect(state().morph, closeTo(0.5, 0.05)); // płynne przejście
    await tester.pumpAndSettle();
    expect(state().morph, 1);

    // Płaska mapa przesunięta o 15° na wschód: lewa ćwiartka od środka to wciąż zachodnia półkula.
    final map = tester.getRect(find.byKey(const Key('world-map')));
    await tester.tapAt(map.center - Offset(map.width / 4, 0));
    await tester.pumpAndSettle();
    expect(find.text('Alfa'), findsWidgets);
    await tester.tap(find.text('Byłam tu'));
    await tester.pumpAndSettle();
    expect(await repo.load(), {'AA': VisitStatus.visited});

    await tester.tap(find.text('Zdrapka'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('map_mode'), 'flat');
    expect(prefs.getString('map_look'), 'scratch');
  });

  testWidgets('zapamiętany widok: płaska mapa od razu po otwarciu', (tester) async {
    SharedPreferences.setMockInitialValues({'map_mode': 'flat'});
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WorldMapScreen(
            repository: InMemoryCountryVisitsRepository(),
            countriesLoader: () async => fakeCountries(),
            autoRotate: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.state<GlobeMapState>(find.byType(GlobeMap)).morph, 1);
  });

  testWidgets('wyszukiwarka krajów i usuwanie z mapy', (tester) async {
    tester.view.physicalSize = const Size(800, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = InMemoryCountryVisitsRepository({'AA': VisitStatus.planned});
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WorldMapScreen(repository: repo, countriesLoader: () async => fakeCountries(), autoRotate: false),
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

  group('globus i mapa', () {
    const size = Size(400, 400);

    test('środek globusa to środek widoku, a punkt poza kulą nic nie trafia', () {
      final g = GlobeProjection(size: size, lon0: -15, tilt: -35);
      final (lon, lat) = g.invert(const Offset(200, 200))!;
      expect(lon, closeTo(15, 1e-9));
      expect(lat, closeTo(35, 1e-9));
      expect(g.invert(const Offset(2, 2)), isNull);
    });

    test('globus i płaska mapa: rzut i odwrócenie wracają do tego samego miejsca', () {
      for (final t in [0.0, 1.0]) {
        final g = GlobeProjection(size: size, t: t, lon0: -15, tilt: t == 0 ? -35 : 0, zoom: 1.4);
        for (final (lon, lat) in [(21.0, 52.2), (-9.1, 38.7), (139.7, 35.7), (-43.2, -22.9)]) {
          final v = ringToVectors(Float32List.fromList([lon, lat]));
          if (g.project(v[0], v[1], v[2], forLines: true) == null) continue; // druga strona globusa
          final p = g.project(v[0], v[1], v[2])!;
          final back = g.invert(Offset(p.x, p.y));
          expect(back!.$1, closeTo(lon, 1e-3), reason: 't=$t lon');
          expect(back.$2, closeTo(lat, 1e-3), reason: 't=$t lat');
        }
      }
    });

    test('w trakcie przejścia stuknięcia są ignorowane, a płaska mapa jest szersza niż wysoka', () {
      expect(GlobeProjection(size: size, t: 0.5).invert(const Offset(200, 200)), isNull);
      final b = GlobeProjection(size: size, t: 1).outline().getBounds();
      expect(b.width / b.height, closeTo(2.05, 0.05));
    });

    test('uproszczenie obrysów zostawia kształt i małe wyspy', () {
      final countries = parseCountries(File('assets/geo/countries.json').readAsStringSync());
      final ru = countries.firstWhere((c) => c.iso == 'RU');
      final before = ru.rings.fold<int>(0, (a, r) => a + r.length);
      final after = ru.rings.fold<int>(0, (a, r) => a + simplifyRing(r, 0.18).length);
      expect(after, lessThan(before / 2));
      final mt = countries.firstWhere((c) => c.iso == 'MT');
      expect(simplifyRing(mt.rings.first, 0.18).length, greaterThanOrEqualTo(8));
    });
  });
}
