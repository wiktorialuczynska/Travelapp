import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podrozniczy/data/countries.dart';
import 'package:podrozniczy/data/country_visits_repository.dart';
import 'package:podrozniczy/data/facts.dart';
import 'package:podrozniczy/features/facts/facts_screen.dart';

import 'test_app.dart';

Country _c(String iso, String name, String en) =>
    Country(iso: iso, name: name, nameEn: en, isUnMember: true, rings: [Float32List(0)]);

final _countries = [
  _c('PT', 'Portugalia', 'Portugal'),
  _c('JP', 'Japonia', 'Japan'),
  _c('PL', 'Polska', 'Poland'),
  _c('IT', 'Włochy', 'Italy'),
];

class _FailingFacts implements FactsRepository {
  _FailingFacts(this.failure);

  final FactsFailure failure;

  @override
  Future<List<CountryFact>> facts(String iso, {required String countryName, required String language}) async =>
      throw FactsException(failure);
}

void main() {
  test('flaga z kodu kraju i dzień roku', () {
    expect(flagEmoji('PT'), '🇵🇹');
    expect(dayOfYear(DateTime(2026, 1, 1)), 1);
    expect(dayOfYear(DateTime(2026, 12, 31)), 365);
  });

  Future<DemoFactsRepository> open(
    WidgetTester tester, {
    Map<String, VisitStatus>? visits,
    FactsRepository? repo,
    Locale locale = const Locale('pl'),
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final demo = DemoFactsRepository();
    await tester.pumpWidget(
      testApp(
        locale: locale,
        home: Scaffold(
          body: FactsScreen(
            repository: repo ?? demo,
            visits: InMemoryCountryVisitsRepository(visits ?? {'PT': VisitStatus.planned, 'PL': VisitStatus.visited}),
            countriesLoader: () async => _countries,
            // 2 stycznia: dzień 2 → kraj 2 % 2 = pierwszy z (PT, PL), ciekawostka 2 % 4 = trzecia.
            clock: () => DateTime(2026, 1, 2),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return demo;
  }

  testWidgets('najpierw kraje z mapy, ciekawostka dnia i reszta pod spodem', (tester) async {
    final repo = await open(tester);
    expect(repo.asked, ['PT']);
    expect(find.text('Czy wiesz, że…'), findsOneWidget);
    expect(find.text('Ciekawostka dnia'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const Key('facts-featured')), matching: find.text('Kraina korka')),
      findsOneWidget,
    );
    expect(find.text('Najstarsza działająca księgarnia'), findsOneWidget);
    expect(find.byKey(const Key('facts-chip-PL')), findsOneWidget);

    await tester.tap(find.byKey(const Key('facts-chip-PL')));
    await tester.pumpAndSettle();
    expect(repo.asked.last, 'PL');
    expect(find.text('Kaplica z soli'), findsOneWidget);
  });

  testWidgets('wybór kraju z listy z wyszukiwarką', (tester) async {
    final repo = await open(tester);
    await tester.tap(find.byKey(const Key('facts-country')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('facts-search')), 'jap');
    await tester.pumpAndSettle();
    expect(find.widgetWithText(ListTile, 'Portugalia'), findsNothing);
    await tester.tap(find.text('Japonia'));
    await tester.pumpAndSettle();
    expect(repo.asked.last, 'JP');
    expect(find.text('Pierwsza szybka kolej'), findsOneWidget);
  });

  testWidgets('bez krajów na mapie losuje z popularnych, po angielsku', (tester) async {
    final repo = await open(tester, visits: {}, locale: const Locale('en'));
    expect(repo.asked, hasLength(1));
    expect(popularFactCountries, contains(repo.asked.single));
    await tester.tap(find.byKey(const Key('facts-shuffle')));
    await tester.pumpAndSettle();
    expect(repo.asked, hasLength(2));
    expect(repo.asked[1], isNot(repo.asked[0]));
  });

  testWidgets('limit nowych krajów ma swój komunikat', (tester) async {
    await open(tester, repo: _FailingFacts(FactsFailure.dailyLimit));
    expect(find.text('Na dziś wyczerpał się limit nowych krajów. Wróć jutro.'), findsOneWidget);
    expect(find.text('Spróbuj ponownie'), findsNothing);
  });

  testWidgets('błąd: można spróbować ponownie', (tester) async {
    await open(tester, repo: _FailingFacts(FactsFailure.other));
    expect(find.text('Spróbuj ponownie'), findsOneWidget);
  });

  test('ciekawostka z bazy', () {
    final f = CountryFact.fromJson({'title': 'A', 'text': 'B', 'category': 'food'});
    expect(f.category, FactCategory.food);
    expect(CountryFact.fromJson({'title': 'A', 'text': 'B', 'category': 'x'}).category, FactCategory.curious);
  });
}
