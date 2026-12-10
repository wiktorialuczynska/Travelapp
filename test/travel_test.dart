import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podrozniczy/data/travel.dart';
import 'package:podrozniczy/features/travel/travel_search_screen.dart';

import 'test_app.dart';

const _waw = TravelPlace(code: 'WAW', name: 'Warszawa', country: 'Polska');
const _lis = TravelPlace(code: 'LIS', name: 'Lizbona', country: 'Portugalia');

void main() {
  group('linki', () {
    test('Aviasales: kody, daty DDMM i liczba osób', () {
      expect(
        aviasalesSearchUrl(FlightQuery(from: _waw, to: _lis, depart: DateTime(2027, 3, 5), adults: 2)),
        'https://www.aviasales.com/search/WAW0503LIS2',
      );
      expect(
        aviasalesSearchUrl(
          FlightQuery(from: _waw, to: _lis, depart: DateTime(2027, 3, 15), back: DateTime(2027, 3, 22)),
        ),
        'https://www.aviasales.com/search/WAW1503LIS22031',
      );
    });

    test('Mapy Google: rozkład transportu publicznego', () {
      final url = Uri.parse(transitMapsUrl('Kraków', 'Praga'));
      expect(url.host, 'www.google.com');
      expect(url.queryParameters['travelmode'], 'transit');
      expect(url.queryParameters['origin'], 'Kraków');
      expect(url.queryParameters['destination'], 'Praga');
    });

    test('odpowiedź funkcji zamienia się w ofertę', () {
      final o = FlightOffer.fromJson({
        'price': 912,
        'currency': 'PLN',
        'airline': 'TP',
        'flightNumber': '1245',
        'origin': 'WAW',
        'destination': 'LIS',
        'departureAt': '2027-03-15T06:10:00+01:00',
        'returnAt': null,
        'transfers': 0,
        'returnTransfers': null,
        'durationTo': 260,
        'durationBack': null,
        'url': 'https://www.aviasales.com/search/WAW1503LIS1',
      });
      expect(o.departureAt.toUtc(), DateTime.utc(2027, 3, 15, 5, 10));
      expect(o.returnAt, isNull);
      expect(airlineName(o.airline), 'TAP Air Portugal');
      expect(airlineName('XQ'), 'XQ');
    });
  });

  Future<(DemoTravelRepository, List<Uri>)> open(WidgetTester tester, {bool configured = true}) async {
    final repo = DemoTravelRepository(configured: configured);
    final opened = <Uri>[];
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: TravelSearchScreen(
            repository: repo,
            open: (u) async => opened.add(u),
            clock: () => DateTime(2027, 3, 1),
          ),
        ),
      ),
    );
    return (repo, opened);
  }

  Future<void> pick(WidgetTester tester, String field, String term, String key) async {
    await tester.tap(find.byKey(Key(field)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-search')), term);
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  testWidgets('loty: wybór miast, ceny i link partnerski', (tester) async {
    final (repo, opened) = await open(tester);
    // Bez miast: podpowiedź zamiast szukania.
    await tester.tap(find.byKey(const Key('travel-search')));
    await tester.pump();
    expect(find.text('Wybierz, skąd i dokąd lecisz.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await pick(tester, 'travel-from', 'war', 'place-WAW-c');
    await pick(tester, 'travel-to', 'lizb', 'place-LIS-c');
    expect(find.text('Warszawa (WAW)'), findsOneWidget);
    expect(find.text('Lizbona (LIS)'), findsOneWidget);

    await tester.tap(find.byKey(const Key('travel-more')));
    await tester.pump();
    expect(find.text('Osoby: 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('travel-search')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('offer-FR3104')), findsOneWidget);
    expect(find.textContaining('1 przesiadka'), findsNWidgets(2));
    expect(find.textContaining('bez przesiadek'), findsWidgets);

    // Tylko bez przesiadek.
    await tester.tap(find.byKey(const Key('travel-direct')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('travel-search')));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 przesiadka'), findsNothing);

    await tester.ensureVisible(find.byKey(const Key('offer-TP1245')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('offer-TP1245')));
    await tester.pumpAndSettle();
    expect(repo.partnerLinks.single, 'https://www.aviasales.com/search/WAW1503LIS2');
    expect(opened.single.toString(), 'https://www.aviasales.com/search/WAW1503LIS2');

    // Zamiana kierunku.
    await tester.drag(find.byKey(const Key('travel-list')), const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('travel-swap')));
    await tester.pump();
    final from = tester.widget<ListTile>(find.byKey(const Key('travel-from')));
    expect((from.subtitle as Text).data, 'Lizbona (LIS)');
  });

  testWidgets('bez kluczy Travelpayouts: komunikat i link do Aviasales', (tester) async {
    final (_, opened) = await open(tester, configured: false);
    await pick(tester, 'travel-from', 'krak', 'place-KRK-c');
    await pick(tester, 'travel-to', 'barc', 'place-BCN-c');
    await tester.tap(find.byKey(const Key('travel-search')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ceny lotów pojawią się w aplikacji wkrótce'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('travel-aviasales')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('travel-aviasales')));
    await tester.pumpAndSettle();
    expect(opened.single.toString(), 'https://www.aviasales.com/search/KRK1503BCN1');
  });

  testWidgets('pociągi i busy: miasta z lotów, Mapy Google i Omio', (tester) async {
    final (repo, opened) = await open(tester);
    await pick(tester, 'travel-from', 'war', 'place-WMI-a');
    await tester.tap(find.text('Pociągi i busy'));
    await tester.pumpAndSettle();
    // Lotnisko Modlin → miasto Warszawa.
    expect(find.widgetWithText(TextField, 'Warszawa'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ground-maps')));
    await tester.pump();
    expect(find.text('Wpisz, skąd i dokąd jedziesz.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('ground-to')), 'Berlin');
    await tester.tap(find.byKey(const Key('ground-maps')));
    await tester.pump();
    expect(opened.last.queryParameters['destination'], 'Berlin');
    expect(opened.last.queryParameters['origin'], 'Warszawa');

    await tester.tap(find.byKey(const Key('ground-omio')));
    await tester.pumpAndSettle();
    expect(repo.partnerLinks.last, 'https://www.omio.pl/');
    expect(opened.last.toString(), 'https://www.omio.pl/');
  });
}
