import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podrozniczy/data/best_time.dart';
import 'package:podrozniczy/data/travel.dart';
import 'package:podrozniczy/data/weather.dart';
import 'package:podrozniczy/features/best_time/best_time_screen.dart';

import 'test_app.dart';

ClimateMonth _c(int month, double tmax, int precip) =>
    ClimateMonth(month: month, tmax: tmax, tmin: tmax - 8, precip: precip);

SeasonNotes _flat({int crowds = 2, int prices = 2, int attractions = 2}) => SeasonNotes(
  summary: '',
  months: [
    for (var m = 1; m <= 12; m++) SeasonMonth(month: m, crowds: crowds, prices: prices, attractions: attractions),
  ],
);

class _FailingRepository implements BestTimeRepository {
  const _FailingRepository(this.code);

  final String code;

  @override
  Future<SeasonNotes> season({
    required String place,
    required String country,
    required double lat,
    required double lon,
    required String language,
  }) async => throw BestTimeException(code);
}

void main() {
  group('dane i wynik', () {
    test('odpowiedź funkcji: miesiące po kolei, oceny w zakresie 1–3', () {
      final n = SeasonNotes.fromJson({
        'summary': 'Wiosną.',
        'months': [
          {'month': 2, 'crowds': 5, 'prices': 1, 'attractions': 2, 'note': 'Karnawał'},
          {'month': 1, 'crowds': 1, 'prices': 0, 'attractions': 3},
        ],
      });
      expect(n.months.map((m) => m.month), [1, 2]);
      expect(n.months[1].crowds, 3);
      expect(n.months[0].prices, 1);
      expect(n.months[0].note, '');
    });

    test('pogoda: przyjemne ciepło bez deszczu najwyżej, upał dla lubiących upał', () {
      expect(weatherScore(_c(6, 24, 30)), 1.0);
      expect(weatherScore(_c(1, 10, 30))!, lessThan(0.3));
      expect(weatherScore(_c(6, 24, 200))!, lessThan(0.5));
      expect(weatherScore(_c(8, 31, 10))!, lessThan(weatherScore(_c(8, 31, 10), warm: true)!));
      expect(weatherScore(const ClimateMonth(month: 1)), isNull);
      expect(weatherScore(null), isNull);
    });

    test('bez ocen AI liczy się tylko pogoda', () {
      final climate = [for (var m = 1; m <= 12; m++) _c(m, m == 5 ? 24 : 12, 30)];
      final scores = scoreMonths(climate, null, const BestTimePrefs());
      expect(scores.length, 12);
      expect(scores[4].total, 10.0);
      expect(scores[4].crowds, isNull);
      expect(bestMonths(scores).first, 5);
    });

    test('„bez tłumów” przesuwa wybór na spokojniejszy miesiąc', () {
      // Lipiec i wrzesień: ta sama pogoda, lipiec ma więcej atrakcji, ale i więcej ludzi.
      final climate = [for (var m = 1; m <= 12; m++) _c(m, (m == 7 || m == 9) ? 25 : 5, 20)];
      final notes = SeasonNotes(
        summary: '',
        months: [
          for (var m = 1; m <= 12; m++)
            SeasonMonth(month: m, crowds: m == 7 ? 2 : 1, prices: 2, attractions: m == 7 ? 3 : 1),
        ],
      );
      final normal = bestMonths(scoreMonths(climate, notes, const BestTimePrefs()), count: 1);
      final calm = bestMonths(scoreMonths(climate, notes, const BestTimePrefs(avoidCrowds: true)), count: 1);
      expect(normal, [7]);
      expect(calm, [9]);
    });

    test('remis: wcześniejszy miesiąc pierwszy', () {
      final climate = [for (var m = 1; m <= 12; m++) _c(m, 24, 30)];
      expect(bestMonths(scoreMonths(climate, _flat(), const BestTimePrefs())), [1, 2, 3]);
    });
  });

  Future<void> open(WidgetTester tester, {BestTimeRepository? repository, BestTimePlace? initial}) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: BestTimeScreen(
            repository: repository ?? const DemoBestTimeRepository(),
            weather: InMemoryWeatherRepository(),
            places: DemoTravelRepository(),
            initial: initial,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  const lisbon = BestTimePlace(name: 'Lizbona', country: 'Portugalia', lat: 38.72, lon: -9.14);

  testWidgets('miejsce z listy pogody: najlepsze miesiące i 12 ocen', (tester) async {
    await open(tester, initial: lisbon);
    expect(find.byKey(const Key('best-place')), findsOneWidget);
    expect(find.textContaining('Najlepiej:'), findsOneWidget);
    expect(find.textContaining('Najprzyjemniej wiosną'), findsOneWidget);
    expect(find.byKey(const Key('best-no-ai')), findsNothing);

    final climate = await InMemoryWeatherRepository().climate(lisbon.lat, lisbon.lon);
    final notes = await const DemoBestTimeRepository().season(
      place: 'Lizbona',
      country: '',
      lat: lisbon.lat,
      lon: lisbon.lon,
      language: 'pl',
    );
    final best = bestMonths(scoreMonths(climate, notes, const BestTimePrefs()));
    for (final m in best) {
      final tile = find.byKey(Key('best-month-$m'));
      await tester.scrollUntilVisible(tile, 200, scrollable: find.byType(Scrollable).first);
      expect(find.descendant(of: tile, matching: find.byIcon(Icons.star)), findsOneWidget);
    }
    final july = find.byKey(const Key('best-month-7'));
    await tester.scrollUntilVisible(july, 200, scrollable: find.byType(Scrollable).first);
    expect(find.descendant(of: july, matching: find.text('tłumy')), findsOneWidget);
    expect(find.descendant(of: july, matching: find.text('drogo')), findsOneWidget);
  });

  testWidgets('preferencje zmieniają podpowiedź', (tester) async {
    await open(tester, initial: lisbon);
    String top() => tester
        .widget<Text>(
          find.descendant(of: find.byKey(const Key('best-top')), matching: find.textContaining('Najlepiej:')),
        )
        .data!;
    final before = top();
    await tester.tap(find.byKey(const Key('best-warm')));
    await tester.pumpAndSettle();
    expect(top(), isNot(before));
  });

  testWidgets('bez ocen AI: tylko pogoda i informacja', (tester) async {
    await open(tester, repository: const _FailingRepository('off'), initial: lisbon);
    expect(find.byKey(const Key('best-no-ai')), findsOneWidget);
    expect(find.textContaining('chwilowo niedostępne'), findsOneWidget);
    expect(find.textContaining('Najlepiej:'), findsOneWidget);
    expect(find.text('tłumy'), findsNothing);
  });

  testWidgets('limit nowych miejsc na dziś', (tester) async {
    await open(tester, repository: const _FailingRepository('limit'), initial: lisbon);
    expect(find.textContaining('wrócą jutro'), findsOneWidget);
  });

  testWidgets('wybór miejsca z wyszukiwarki', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('best-place')), findsNothing);
    await tester.tap(find.byKey(const Key('best-pick')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('place-search')), 'barc');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('place-BCN-c')));
    await tester.pumpAndSettle();
    expect(find.text('Barcelona'), findsOneWidget);
    expect(find.textContaining('Najlepiej:'), findsOneWidget);
  });
}
