import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podrozniczy/data/travel.dart';
import 'package:podrozniczy/data/weather.dart';
import 'package:podrozniczy/features/weather/weather_screen.dart';

import 'test_app.dart';

final _now = DateTime(2027, 3, 1, 9);

void main() {
  group('dane', () {
    test('kody MET Norway → rodzaj pogody', () {
      expect(skyFromSymbol('clearsky'), Sky.clear);
      expect(skyFromSymbol('fair'), Sky.clear);
      expect(skyFromSymbol('partlycloudy'), Sky.partly);
      expect(skyFromSymbol('cloudy'), Sky.cloudy);
      expect(skyFromSymbol('lightrainshowers'), Sky.rain);
      expect(skyFromSymbol('heavyrainandthunder'), Sky.storm);
      expect(skyFromSymbol('lightsleet'), Sky.sleet);
      expect(skyFromSymbol('snowshowers'), Sky.snow);
      expect(skyFromSymbol('fog'), Sky.fog);
    });

    test('odpowiedzi funkcji i wiersze bazy', () {
      final d = ForecastDay.fromJson({'date': '2027-03-02', 'tmax': 19, 'tmin': 11, 'precip': 0.5, 'symbol': 'rain'});
      expect(d.date, DateTime(2027, 3, 2));
      expect(d.sky, Sky.rain);
      final m = ClimateMonth.fromJson({'month': 3, 'tmax': 18.4, 'tmin': null, 'precip': 61, 'humidity': 72});
      expect(m.tmin, isNull);
      final p = WeatherPlace.fromRow({
        'id': 'x',
        'name': 'Lizbona',
        'country': 'Portugalia',
        'lat': 38.72,
        'lon': -9.14,
        'start_date': '2027-03-15',
        'end_date': null,
      });
      expect(p.start, DateTime(2027, 3, 15));
      expect(p.end, isNull);
    });

    test('limit 30 miejsc', () async {
      final repo = InMemoryWeatherRepository();
      for (var i = 0; i < 30; i++) {
        await repo.addPlace(name: 'P$i', country: '', lat: 1, lon: 1);
      }
      expect(
        () => repo.addPlace(name: 'P30', country: '', lat: 1, lon: 1),
        throwsA(isA<WeatherException>().having((e) => e.code, 'code', 'limit')),
      );
    });
  });

  Future<InMemoryWeatherRepository> open(WidgetTester tester, {bool demo = true}) async {
    final repo = InMemoryWeatherRepository(demo: demo, clock: () => _now);
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WeatherScreen(repository: repo, places: DemoTravelRepository(), clock: () => _now),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return repo;
  }

  testWidgets('prognoza dla bliskiego pobytu, średnie dla dalekiego', (tester) async {
    await open(tester);
    expect(find.text('Lizbona'), findsOneWidget);
    expect(find.text('dziś'), findsOneWidget);
    // Lizbona: pobyt 4–7 marca, prognoza na 9 dni.
    final day = tester.widget<Container>(find.byKey(const Key('day-4')));
    expect((day.decoration as BoxDecoration).color, isNotNull);
    final before = tester.widget<Container>(find.byKey(const Key('day-2')));
    expect((before.decoration as BoxDecoration).color, isNull);

    // Tokio za 75 dni: średnie z maja i data, od której będzie prognoza.
    expect(find.textContaining('Maj średnio:'), findsOneWidget);
    expect(find.textContaining('Prognoza pojawi się ok.'), findsOneWidget);
    expect(find.text('Prognoza: MET Norway. Średnie: NASA POWER. Licencja CC BY 4.0.'), findsOneWidget);
  });

  testWidgets('dodanie miejsca z datami, zmiana dat i usunięcie', (tester) async {
    final repo = await open(tester, demo: false);
    expect(find.byKey(const Key('weather-empty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('weather-add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-search')), 'barc');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('place-BCN-c')));
    await tester.pumpAndSettle();
    // Wybór dat: bez dat (anuluj).
    expect(find.text('Kiedy tam będziesz?'), findsOneWidget);
    await tester.tap(
      find.byTooltip(MaterialLocalizations.of(tester.element(find.text('Kiedy tam będziesz?'))).closeButtonTooltip),
    );
    await tester.pumpAndSettle();

    final places = await repo.places();
    expect(places.single.name, 'Barcelona');
    expect(places.single.lat, 41.39);
    expect(find.textContaining('bez dat'), findsOneWidget);
    expect(find.text('dziś'), findsOneWidget);

    // Zmiana dat przez repozytorium (okno kalendarza testuje Flutter) i odświeżenie przez usunięcie.
    await repo.setDates(places.single.id, DateTime(2027, 6, 1), DateTime(2027, 6, 5));
    await tester.tap(find.byKey(Key('weather-options-${places.single.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('weather-remove')));
    await tester.pumpAndSettle();
    expect(await repo.places(), isEmpty);
    expect(find.byKey(const Key('weather-empty')), findsOneWidget);
  });

  testWidgets('pobyt, który już minął', (tester) async {
    final repo = InMemoryWeatherRepository(clock: () => _now);
    await repo.addPlace(
      name: 'Rzym',
      country: 'Włochy',
      lat: 41.9,
      lon: 12.5,
      start: DateTime(2027, 2, 1),
      end: DateTime(2027, 2, 5),
    );
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: WeatherScreen(repository: repo, places: DemoTravelRepository(), clock: () => _now),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Ten pobyt już minął.'), findsOneWidget);
  });
}
