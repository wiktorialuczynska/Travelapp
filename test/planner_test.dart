import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

import 'package:podrozniczy/l10n/app_localizations.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/planner_repository.dart';
import 'package:podrozniczy/data/trip_plan.dart';
import 'package:podrozniczy/features/planner/planner_screen.dart';

/// Repozytorium bez planu na starcie, które zapamiętuje prośby.
class FakePlanner implements PlannerRepository {
  TripRequest? created;
  String? feedback;
  PlannerException? error;
  int _version = 0;

  @override
  Future<PlanVersion?> latest() async => null;

  @override
  Future<PlanVersion> create(TripRequest request) async {
    if (error != null) throw error!;
    created = request;
    return PlanVersion(planId: 'p1', version: _version = 1, plan: demoPlan);
  }

  @override
  Future<PlanVersion> refine(String planId, String feedback) async {
    if (error != null) throw error!;
    this.feedback = feedback;
    return PlanVersion(planId: planId, version: ++_version, plan: demoPlan);
  }
}

Future<void> pumpPlanner(WidgetTester tester, PlannerRepository repo) async {
  // Wysoki ekran, żeby cały plan mieścił się bez przewijania.
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    testApp(
      home: Scaffold(body: PlannerScreen(repository: repo)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  test('plan z JSON-a funkcji', () {
    final plan = TripPlan.fromJson({
      'title': 'Kraków',
      'summary': 'Dzień w Krakowie.',
      'totalCostPln': 120.5,
      'tips': ['Wygodne buty'],
      'days': [
        {
          'day': 1,
          'theme': 'Stare Miasto',
          'stops': [
            {
              'time': '10:00',
              'name': 'Wawel',
              'description': 'Zamek.',
              'category': 'sight',
              'durationMinutes': 120,
              'costPln': 45,
              'openingHours': '9:30-17:00',
              'transport': 'pieszo, 10 min',
              'hiddenGem': false,
              'funFact': 'Smok!',
            },
          ],
        },
      ],
    });
    expect(plan.days.single.stops.single.name, 'Wawel');
    expect(plan.days.single.stops.single.costPln, 45);
    expect(
      stopDetails(plan.days.single.stops.single, lookupL(const Locale('pl'))),
      'Otwarte 9:30-17:00 · 45 zł · pieszo, 10 min',
    );
  });

  test('kwoty i liczba dni po polsku', () {
    expect(formatPln(1180), '1 180 zł');
    expect(formatPln(99.6), '100 zł');
    expect(lookupL(const Locale('pl')).plDaysCount(1), '1 dzień');
    expect(lookupL(const Locale('pl')).plDaysCount(4), '4 dni');
    expect(lookupL(const Locale('en')).plDaysCount(4), '4 days');
  });

  test('prośba wysyła tylko wypełnione pola', () {
    expect(const TripRequest(destination: ' Rzym ', days: 2, notes: ' ').toJson(), {
      'destination': 'Rzym',
      'days': 2,
      'language': 'pl',
    });
    expect(
      TripRequest(destination: 'Rzym', days: 2, startDate: DateTime(2027, 5, 1)).toJson()['startDate'],
      '2027-05-01',
    );
  });

  testWidgets('bez planu pokazuje formularz i układa plan', (tester) async {
    final repo = FakePlanner();
    await pumpPlanner(tester, repo);
    expect(find.text('Nowy plan'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Lizbona');
    await tester.pump();
    await tester.tap(find.byTooltip('Mniej dni'));
    await tester.pump();
    await tester.tap(find.text('Ułóż plan'));
    await tester.pumpAndSettle();

    expect(repo.created?.destination, 'Lizbona');
    expect(repo.created?.days, 2);
    expect(find.text('Plan · wersja 1'), findsOneWidget);
    expect(find.text('Lizbona, 2 dni'), findsOneWidget);
  });

  testWidgets('popraw plan tworzy kolejną wersję', (tester) async {
    final repo = FakePlanner();
    await pumpPlanner(tester, repo);
    await tester.enterText(find.byType(TextField).first, 'Lizbona');
    await tester.pump();
    await tester.tap(find.text('Ułóż plan'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mniej muzeów');
    await tester.pump();
    await tester.tap(find.text('Popraw plan'));
    await tester.pumpAndSettle();

    expect(repo.feedback, 'mniej muzeów');
    expect(find.text('Plan · wersja 2'), findsOneWidget);
  });

  testWidgets('błąd planera pokazuje komunikat', (tester) async {
    final repo = FakePlanner()..error = const PlannerException('daily_limit');
    await pumpPlanner(tester, repo);
    await tester.enterText(find.byType(TextField).first, 'Lizbona');
    await tester.pump();
    await tester.tap(find.text('Ułóż plan'));
    await tester.pumpAndSettle();

    expect(find.text('Na dziś wykorzystano limit planów. Spróbuj jutro.'), findsOneWidget);
    expect(find.text('Nowy plan'), findsOneWidget);
  });

  testWidgets('przełączanie dni', (tester) async {
    await pumpPlanner(tester, DemoPlannerRepository(delay: Duration.zero));
    expect(find.text('Pastéis de Belém'), findsOneWidget);
    await tester.tap(find.text('Dzień 2'));
    await tester.pump();
    expect(find.text('Oceanário'), findsOneWidget);
    expect(find.text('Pastéis de Belém'), findsNothing);
  });
}
