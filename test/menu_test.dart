import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:podrozniczy/app.dart';
import 'package:podrozniczy/data/best_time.dart';
import 'package:podrozniczy/data/country_visits_repository.dart';
import 'package:podrozniczy/data/expenses_repository.dart';
import 'package:podrozniczy/data/facts.dart';
import 'package:podrozniczy/data/location.dart';
import 'package:podrozniczy/data/locator.dart';
import 'package:podrozniczy/data/planner_repository.dart';
import 'package:podrozniczy/data/profile_repository.dart';
import 'package:podrozniczy/data/travel.dart';
import 'package:podrozniczy/data/weather.dart';
import 'package:podrozniczy/features/home/sections.dart';
import 'package:podrozniczy/features/location/location_trips_screen.dart';
import 'package:podrozniczy/features/location/trip_location_screen.dart';

import 'test_app.dart';

/// Lokalizator bez zgody: w tych testach nikt nie wysyła pozycji.
class _NoLocator implements Locator {
  @override
  Future<LocatorAccess> check() async => LocatorAccess.denied;
  @override
  Future<LocatorAccess> request() async => LocatorAccess.denied;
  @override
  Stream<GeoPoint> positions({int distanceM = 75}) => const Stream.empty();
  @override
  Future<bool> openSettings() async => false;
}

const _all = {
  AppSection.plan,
  AppSection.map,
  AppSection.facts,
  AppSection.expenses,
  AppSection.location,
  AppSection.profile,
};

Widget _shell() => testApp(
  home: HomeShell(
    profiles: InMemoryProfileRepository(),
    visits: InMemoryCountryVisitsRepository.demo(),
    planner: DemoPlannerRepository(delay: Duration.zero),
    expenses: InMemoryExpensesRepository(demo: true),
    location: InMemoryLocationRepository(demo: true),
    locator: _NoLocator(),
    facts: DemoFactsRepository(),
    travel: DemoTravelRepository(),
    weather: InMemoryWeatherRepository(demo: true),
    bestTime: const DemoBestTimeRepository(),
  ),
);

/// Etykiety na dolnym pasku, od lewej.
List<String> _barLabels(WidgetTester tester) => [
  for (final d in tester.widgetList<NavigationDestination>(
    find.descendant(of: find.byKey(const Key('bottom-bar')), matching: find.byType(NavigationDestination)),
  ))
    d.label,
];

/// Ekran jak w telefonie (390×844), żeby całe menu boczne się mieściło.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('menu-open')));
  await tester.pumpAndSettle();
}

/// Strzałka wstecz na pasku u góry ekranu.
Future<void> _back(WidgetTester tester) async {
  final context = tester.element(find.byType(AppBar).last);
  await tester.tap(find.byTooltip(MaterialLocalizations.of(context).backButtonTooltip).last);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('zapis paska', () {
    test('brak zapisu albo zły zapis daje domyślny pasek', () {
      expect(parseBar(null, _all), defaultBarSections);
      expect(parseBar('', _all), defaultBarSections);
      expect(parseBar('cos,innego', _all), defaultBarSections);
      // Jedna sekcja to za mało.
      expect(parseBar('map', _all), defaultBarSections);
    });

    test('kolejność z zapisu, bez powtórek i niedostępnych sekcji, najwyżej 5', () {
      expect(parseBar('facts,plan,facts,location', _all), [AppSection.facts, AppSection.plan, AppSection.location]);
      expect(parseBar('facts,plan,location', {AppSection.plan, AppSection.map, AppSection.facts}), [
        AppSection.facts,
        AppSection.plan,
      ]);
      expect(parseBar('plan,map,facts,expenses,location,profile', _all).length, maxBarSections);
      expect(encodeBar([AppSection.expenses, AppSection.plan]), 'expenses,plan');
    });

    test('domyślny pasek bez sekcji, których nie ma w tej wersji', () {
      expect(parseBar(null, {AppSection.plan, AppSection.expenses}), [AppSection.plan, AppSection.expenses]);
    });
  });

  testWidgets('menu boczne: sekcje z paska i „Więcej”', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_shell());
    await tester.pump();
    expect(_barLabels(tester), ['Plan', 'Mapa', 'Wydatki', 'Profil']);

    await _openMenu(tester);
    expect(find.text('Na dolnym pasku'), findsOneWidget);
    expect(find.text('Więcej'), findsOneWidget);
    expect(find.byKey(const Key('menu-facts')), findsOneWidget);
    expect(find.byKey(const Key('menu-location')), findsOneWidget);
    expect(find.byKey(const Key('menu-travel')), findsOneWidget);
    expect(find.byKey(const Key('menu-weather')), findsOneWidget);
    expect(find.byKey(const Key('menu-bestTime')), findsOneWidget);
    expect(find.text('Ustawienia'), findsOneWidget);

    // Sekcja z paska: skok do zakładki.
    await tester.tap(find.byKey(const Key('menu-expenses')));
    await tester.pumpAndSettle();
    expect(find.text('Lizbona'), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byKey(const Key('bottom-bar')));
    expect(bar.selectedIndex, 2);

    // Sekcja spoza paska: osobny ekran ze strzałką wstecz.
    await _openMenu(tester);
    await tester.tap(find.byKey(const Key('menu-facts')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('section-facts')), findsOneWidget);
    expect(find.text('Czy wiesz, że…'), findsOneWidget);
    await _back(tester);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('section-facts')), findsNothing);
  });

  testWidgets('pogoda: „Kiedy najlepiej jechać?” dla miejsca z listy', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_shell());
    await tester.pump();
    await _openMenu(tester);
    await tester.tap(find.byKey(const Key('menu-weather')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(const Key('weather-best-lizbona')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('best-time-page')), findsOneWidget);
    expect(tester.widget<Text>(find.byKey(const Key('best-place'))).data, 'Lizbona');
    expect(find.textContaining('Najlepiej:'), findsOneWidget);
  });

  testWidgets('ustawienia paska: dodanie, limity, zapis i przywrócenie', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_shell());
    await tester.pump();
    await _openMenu(tester);
    await tester.ensureVisible(find.byKey(const Key('menu-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu-settings')));
    await tester.pumpAndSettle();
    expect(find.text('Dolny pasek'), findsOneWidget);
    expect(find.text('Na dole (4 z 5)'), findsOneWidget);

    // Ciekawostki na dół.
    await tester.tap(find.byKey(const ValueKey('bar-facts')));
    await tester.pumpAndSettle();
    expect(find.text('Na dole (5 z 5)'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(barPrefsKey), 'plan,map,expenses,profile,facts');

    // Szósta się nie zmieści.
    await tester.tap(find.byKey(const ValueKey('bar-location')));
    await tester.pump();
    expect(find.text('Na dole zmieści się najwyżej 5 zakładek.'), findsOneWidget);
    expect(find.text('Na dole (5 z 5)'), findsOneWidget);

    // Zostawiamy dwie; trzeciej nie da się zdjąć.
    for (final s in ['map', 'expenses', 'profile']) {
      await tester.tap(find.byKey(ValueKey('bar-$s')));
      await tester.pump();
    }
    expect(prefs.getString(barPrefsKey), 'plan,facts');
    await tester.tap(find.byKey(const ValueKey('bar-plan')));
    await tester.pump();
    expect(find.text('Na dole muszą zostać co najmniej 2 zakładki.'), findsOneWidget);
    expect(prefs.getString(barPrefsKey), 'plan,facts');

    await _back(tester);
    await tester.pumpAndSettle();
    expect(_barLabels(tester), ['Plan', 'Ciekawostki']);

    await _openMenu(tester);
    await tester.ensureVisible(find.byKey(const Key('menu-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('menu-settings')));
    await tester.pumpAndSettle();
    // Komunikat o limicie zasłania dół ekranu, dopóki sam nie zniknie.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('bar-reset')),
      200,
      scrollable: find.descendant(of: find.byType(BarSettingsScreen), matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.byKey(const Key('bar-reset')));
    await tester.pumpAndSettle();
    expect(prefs.getString(barPrefsKey), 'plan,map,expenses,profile');
  });

  testWidgets('kolejność zmienia się przeciągnięciem za uchwyt', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: BarSettingsScreen(available: _all.toList(), bar: defaultBarSections, onChanged: (_) {}),
      ),
    );
    final handle = find.descendant(
      of: find.byKey(const ValueKey('bar-profile')),
      matching: find.byIcon(Icons.drag_handle),
    );
    final row = tester.getSize(find.byKey(const ValueKey('bar-plan'))).height;
    final gesture = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, -row * 3.5 / 10));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    final preview = find.byKey(const Key('bar-preview'));
    final labels = [
      for (final t in tester.widgetList<Text>(find.descendant(of: preview, matching: find.byType(Text)))) t.data,
    ];
    expect(labels, ['Profil', 'Plan', 'Mapa', 'Wydatki']);
  });

  testWidgets('zapisany pasek wraca po ponownym uruchomieniu', (tester) async {
    SharedPreferences.setMockInitialValues({barPrefsKey: 'expenses,plan,location'});
    _phone(tester);
    await tester.pumpWidget(_shell());
    await tester.pumpAndSettle();
    expect(_barLabels(tester), ['Wydatki', 'Plan', 'Gdzie jesteśmy']);
    expect(find.text('Lizbona'), findsOneWidget);

    await _openMenu(tester);
    expect(find.byKey(const Key('menu-map')), findsOneWidget);
    expect(find.byKey(const Key('menu-profile')), findsOneWidget);
    expect(find.byKey(const Key('menu-facts')), findsOneWidget);
  });

  testWidgets('„Gdzie jesteśmy”: lista wyjazdów otwiera mapę wyjazdu', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: LocationTripsScreen(
            expenses: InMemoryExpensesRepository(demo: true),
            repository: InMemoryLocationRepository(demo: true),
            locator: _NoLocator(),
            showTiles: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gdzie jesteśmy'), findsOneWidget);
    await tester.tap(find.byKey(const Key('location-trip-lizbona')));
    await tester.pumpAndSettle();
    expect(find.byType(TripLocationScreen), findsOneWidget);
  });

  testWidgets('„Gdzie jesteśmy” bez wyjazdów', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: LocationTripsScreen(
            expenses: InMemoryExpensesRepository(),
            repository: InMemoryLocationRepository(),
            locator: _NoLocator(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('location-no-trips')), findsOneWidget);
  });
}
