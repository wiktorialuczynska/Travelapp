import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:podrozniczy/data/expenses.dart';
import 'package:podrozniczy/data/expenses_repository.dart';
import 'package:podrozniczy/data/location.dart';
import 'package:podrozniczy/data/locator.dart';
import 'package:podrozniczy/features/expenses/expenses_screen.dart';
import 'package:podrozniczy/features/location/location_uploader.dart';
import 'package:podrozniczy/features/location/trip_location_screen.dart';

import 'test_app.dart';

class FakeLocator implements Locator {
  FakeLocator({this.access = LocatorAccess.granted});

  LocatorAccess access;
  int requests = 0;
  final _positions = StreamController<GeoPoint>.broadcast();
  int listeners = 0;

  void move(GeoPoint p) => _positions.add(p);

  @override
  Future<LocatorAccess> check() async => access;

  @override
  Future<LocatorAccess> request() async {
    requests++;
    return access;
  }

  @override
  Stream<GeoPoint> positions({int distanceM = 75}) {
    listeners++;
    return _positions.stream;
  }

  @override
  Future<bool> openSettings() async => true;
}

const _ledger = TripLedger(
  trip: Trip(id: 'lizbona', name: 'Lizbona'),
  members: [
    Member(id: 'me', name: 'Ty', isMe: true, hasAccount: true),
    Member(id: 'ola', name: 'Ola', hasAccount: true),
    Member(id: 'kuba', name: 'Kuba', hasAccount: true),
    Member(id: 'gosc', name: 'Gość'),
  ],
);

void main() {
  final now = DateTime(2026, 12, 10, 12);

  group('model', () {
    test('status: na żywo, czeka, pauza, ukryta', () {
      final base = SharedLocation(memberId: 'a', expiresAt: now.add(const Duration(days: 1)));
      expect(base.status(now), ShareStatus.waiting);
      expect(base.copyWith(point: () => const GeoPoint(1, 2)).status(now), ShareStatus.live);
      expect(base.copyWith(pausedUntil: () => now.add(const Duration(hours: 1))).status(now), ShareStatus.paused);
      expect(
        base.copyWith(pausedUntil: () => now.subtract(const Duration(minutes: 1))).status(now),
        ShareStatus.waiting,
      );
      expect(base.copyWith(ghost: true).status(now), ShareStatus.hidden);
      expect(base.isExpired(now.add(const Duration(days: 2))), isTrue);
    });

    test('plan wysyłania: aktywna zgoda albo koniec najbliższej pauzy', () {
      final exp = now.add(const Duration(days: 1));
      final paused = SharedLocation(memberId: 'a', expiresAt: exp, pausedUntil: now.add(const Duration(hours: 2)));
      final paused2 = SharedLocation(memberId: 'b', expiresAt: exp, pausedUntil: now.add(const Duration(hours: 1)));
      final ghost = SharedLocation(
        memberId: 'c',
        expiresAt: exp,
        ghost: true,
        pausedUntil: now.add(const Duration(minutes: 5)),
      );
      expect(planFor([paused, paused2, ghost], now), (active: false, resumeAt: now.add(const Duration(hours: 1))));
      expect(planFor([paused, SharedLocation(memberId: 'd', expiresAt: exp)], now).active, isTrue);
      expect(planFor([ghost], now), (active: false, resumeAt: null));
      expect(planFor([], now), (active: false, resumeAt: null));
    });

    test('wiersz z bazy i odległość', () {
      final s = SharedLocation.fromRow({
        'member_id': 'm',
        'expires_at': '2026-12-11T10:00:00Z',
        'ghost': false,
        'paused_until': null,
        'lat': 38.71,
        'lon': -9.14,
        'accuracy_m': 12,
        'updated_at': '2026-12-10T10:00:00Z',
      });
      expect(s.point!.lat, 38.71);
      expect(s.point!.accuracyM, 12);
      expect(s.expiresAt.isUtc, isFalse);
      // Lizbona → Porto to ok. 274 km w linii prostej.
      expect(const GeoPoint(38.7223, -9.1393).distanceTo(const GeoPoint(41.1579, -8.6291)) / 1000, closeTo(274, 5));
    });
  });

  group('repozytorium w pamięci', () {
    test('start, pozycja, pauza i duch kasują pozycję, stop usuwa zgodę', () async {
      var clock = now;
      final repo = InMemoryLocationRepository(clock: () => clock);
      expect(await repo.report(const GeoPoint(1, 1)), 0);
      final exp = await repo.start('t', const Duration(days: 3));
      expect(exp, now.add(const Duration(days: 3)));
      expect(await repo.report(const GeoPoint(1, 1)), 1);
      expect((await repo.watch('t').first).single.status(clock), ShareStatus.live);

      await repo.setPrivacy('t', ghost: false, pausedUntil: now.add(const Duration(hours: 1)));
      var mine = (await repo.watch('t').first).single;
      expect(mine.point, isNull);
      expect(await repo.report(const GeoPoint(2, 2)), 0);
      expect((await repo.uploadPlan()).resumeAt, now.add(const Duration(hours: 1)));

      clock = now.add(const Duration(hours: 2));
      expect((await repo.uploadPlan()).active, isTrue);
      await repo.setPrivacy('t', ghost: true);
      expect(await repo.report(const GeoPoint(2, 2)), 0);

      await repo.stop('t');
      expect(await repo.watch('t').first, isEmpty);

      await repo.start('t', const Duration(days: 1));
      clock = now.add(const Duration(days: 30));
      expect(await repo.watch('t').first, isEmpty, reason: 'wygasła zgoda znika');
      mine = SharedLocation(memberId: 'x', expiresAt: clock);
      expect(mine.wantsUpdates(clock), isFalse);
    });
  });

  group('wysyłanie pozycji', () {
    testWidgets('słucha GPS tylko przy aktywnej zgodzie i zgodzie telefonu', (tester) async {
      final repo = InMemoryLocationRepository();
      final locator = FakeLocator();
      final up = LocationUploader(repository: repo, locator: locator);
      addTearDown(up.dispose);
      up.start();
      await tester.pump();
      expect(up.isRunning, isFalse);

      await repo.start('t', const Duration(days: 1));
      await tester.pump();
      expect(up.isRunning, isTrue);
      locator.move(const GeoPoint(38.7, -9.1));
      await tester.pump();
      expect(repo.reported, hasLength(1));

      // Po zminimalizowaniu aplikacji przestaje słuchać.
      up.didChangeAppLifecycleState(AppLifecycleState.paused);
      await tester.pump();
      expect(up.isRunning, isFalse);
      up.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await tester.pump();
      expect(up.isRunning, isTrue);

      await repo.stop('t');
      await tester.pump();
      expect(up.isRunning, isFalse);
    });

    testWidgets('bez zgody telefonu nie słucha GPS', (tester) async {
      final repo = InMemoryLocationRepository();
      final locator = FakeLocator(access: LocatorAccess.denied);
      final up = LocationUploader(repository: repo, locator: locator);
      addTearDown(up.dispose);
      await repo.start('t', const Duration(days: 1));
      up.start();
      await tester.pump();
      expect(up.isRunning, isFalse);
      expect(locator.listeners, 0);
    });
  });

  group('ekran „Gdzie jesteśmy”', () {
    Future<(InMemoryLocationRepository, FakeLocator)> open(WidgetTester tester, {FakeLocator? locator}) async {
      tester.view.physicalSize = const Size(800, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = InMemoryLocationRepository(demo: true);
      final loc = locator ?? FakeLocator();
      await tester.pumpWidget(
        testApp(
          home: TripLocationScreen(repository: repo, locator: loc, ledger: _ledger, showTiles: false),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      return (repo, loc);
    }

    testWidgets('pokazuje osoby, ich status i pinezkę', (tester) async {
      await open(tester);
      expect(find.byKey(const Key('location-map')), findsOneWidget);
      expect(find.text('Ola · 3 min temu'), findsOneWidget);
      expect(find.text('3 min temu'), findsOneWidget);
      expect(find.text('ukryta'), findsOneWidget);
      // Gość bez konta nie ma na liście.
      expect(find.text('Gość'), findsNothing);
      expect(find.byKey(const Key('location-start')), findsOneWidget);
    });

    testWidgets('zgoda, pauza, tryb ducha i wyłączenie', (tester) async {
      final (repo, locator) = await open(tester);
      await tester.tap(find.byKey(const Key('location-start')));
      await tester.pumpAndSettle();
      expect(find.text('Udostępnić lokalizację?'), findsOneWidget);
      expect(find.text('Ola, Kuba'), findsOneWidget);
      await tester.tap(find.byKey(const Key('share-for-7')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('share-confirm')));
      await tester.pumpAndSettle();
      expect(locator.requests, 1);
      expect(find.textContaining('Udostępniasz do'), findsOneWidget);
      expect(find.text('Kto widzi moją lokalizację'), findsOneWidget);

      // Moja pozycja: przy innych pojawia się odległość.
      await repo.report(const GeoPoint(38.7139, -9.1394));
      await tester.pump();
      await tester.pump();
      expect(find.textContaining('od Ciebie'), findsOneWidget);

      await tester.tap(find.byKey(const Key('location-pause-1h')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pauza do'), findsOneWidget);
      await tester.tap(find.byKey(const Key('location-resume')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Udostępniasz do'), findsOneWidget);

      await tester.tap(find.byKey(const Key('location-ghost')));
      await tester.pumpAndSettle();
      expect(find.text('Tryb ducha: inni widzą tylko „ukryta”.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('location-stop')));
      await tester.pumpAndSettle();
      expect(find.text('Udostępnianie wyłączone. Twoja pozycja została usunięta.'), findsOneWidget);
      expect(find.byKey(const Key('location-start')), findsOneWidget);
    });

    testWidgets('bez zgody telefonu nic nie włącza', (tester) async {
      final (repo, _) = await open(tester, locator: FakeLocator(access: LocatorAccess.deniedForever));
      await tester.tap(find.byKey(const Key('location-start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('share-confirm')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Telefon nie pozwala'), findsOneWidget);
      expect(find.text('Otwórz ustawienia'), findsOneWidget);
      expect((await repo.uploadPlan()).active, isFalse);
    });
  });

  testWidgets('wyjazd ma przycisk „Pokaż, gdzie jesteśmy”', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: ExpensesScreen(
            repository: InMemoryExpensesRepository(demo: true),
            location: InMemoryLocationRepository(demo: true),
            locator: FakeLocator(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lizbona'));
    await tester.pumpAndSettle();
    expect(find.text('Pokaż, gdzie jesteśmy'), findsOneWidget);
  });
}
