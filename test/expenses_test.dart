import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

import 'package:podrozniczy/l10n/app_localizations.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/expenses.dart';
import 'package:podrozniczy/data/expenses_repository.dart';
import 'package:podrozniczy/data/money.dart';
import 'package:podrozniczy/features/expenses/expenses_screen.dart';

Expense expense(String paidBy, int amount, Map<String, int> shares) =>
    Expense(id: 'x', title: 'x', paidBy: paidBy, amountMinor: amount, shares: shares);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('pieniądze', () {
    test('formatowanie', () {
      expect(formatMinor(151230), '1 512,30 zł');
      expect(formatMinor(-8420), '-84,20 zł');
      expect(formatMinor(5, 'EUR'), '0,05 EUR');
    });

    test('czytanie kwot', () {
      expect(parseAmount('12'), 1200);
      expect(parseAmount('12,5'), 1250);
      expect(parseAmount('1 234,56'), 123456);
      expect(parseAmount('12.05'), 1205);
      expect(parseAmount('12,345'), isNull);
      expect(parseAmount('abc'), isNull);
      expect(parseAmount(''), isNull);
    });
  });

  group('rozliczenia', () {
    test('podział po równo nie gubi groszy', () {
      final s = splitEqually(10000, ['a', 'b', 'c']);
      expect(s, {'a': 3334, 'b': 3333, 'c': 3333});
      expect(s.values.reduce((a, b) => a + b), 10000);
    });

    test('saldo i najmniej przelewów', () {
      final all = ['a', 'b', 'c'];
      final expenses = [expense('a', 9000, splitEqually(9000, all)), expense('b', 3000, splitEqually(3000, all))];
      final balances = computeBalances(all, expenses, const []);
      expect(balances, {'a': 5000, 'b': -1000, 'c': -4000});
      expect(balances.values.reduce((a, b) => a + b), 0);
      expect(settleUp(balances), const [Transfer('c', 'a', 4000), Transfer('b', 'a', 1000)]);
    });

    test('spłata zeruje saldo', () {
      final expenses = [
        expense('a', 1000, {'a': 500, 'b': 500}),
      ];
      final settled = computeBalances(
        ['a', 'b'],
        expenses,
        const [Settlement(id: 's', from: 'b', to: 'a', amountMinor: 500)],
      );
      expect(settled, {'a': 0, 'b': 0});
      expect(settleUp(settled), isEmpty);
    });

    test('łańcuch długów upraszcza się do jednego przelewu', () {
      // a płaci za b, b płaci za c tyle samo: zostaje c → a.
      final expenses = [
        expense('a', 1000, {'b': 1000}),
        expense('b', 1000, {'c': 1000}),
      ];
      expect(settleUp(computeBalances(['a', 'b', 'c'], expenses, const [])), const [Transfer('c', 'a', 1000)]);
    });

    test('części muszą sumować się do kwoty', () {
      expect(() => checkShares(1000, {'a': 400, 'b': 500}), throwsArgumentError);
      expect(() => checkShares(1000, {}), throwsArgumentError);
      checkShares(1000, {'a': 400, 'b': 600});
      expect(looksEqual({'a': 3334, 'b': 3333}), isTrue);
      expect(looksEqual({'a': 4000, 'b': 6000}), isFalse);
    });

    test('imiona z przecinkami i liczba osób', () {
      expect(parseNames(' Ola, Kuba ,,ola; Ania '), ['Ola', 'Kuba', 'Ania']);
      final l = lookupL(const Locale('pl'));
      expect([1, 2, 5, 12, 22].map((n) => l.trSummary(n, '0 zł')), [
        '1 osoba · razem 0 zł',
        '2 osoby · razem 0 zł',
        '5 osób · razem 0 zł',
        '12 osób · razem 0 zł',
        '22 osoby · razem 0 zł',
      ]);
      expect(lookupL(const Locale('en')).trSummary(3, '0 zł'), '3 people · total 0 zł');
    });
  });

  group('ekrany', () {
    Future<void> pumpApp(WidgetTester tester, ExpensesRepository repo) async {
      tester.view.physicalSize = const Size(1200, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          home: Scaffold(body: ExpensesScreen(repository: repo)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('zaproszenie po e-mailu z nickiem', (tester) async {
      final repo = InMemoryExpensesRepository(demo: true);
      await pumpApp(tester, repo);
      await tester.tap(find.text('Lizbona'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Dodaj osobę'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('member-name')), 'Basia');
      await tester.enterText(find.byKey(const Key('member-email')), 'zly-adres');
      await tester.tap(find.text('Dodaj'));
      await tester.pump();
      expect(find.text('Wpisz poprawny adres e-mail.'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('member-email')), 'Basia@Example.com');
      await tester.tap(find.text('Dodaj'));
      await tester.pumpAndSettle();
      expect(find.text('Basia'), findsWidgets);
      expect(find.text('czeka na dołączenie'), findsOneWidget);
      final ledger = await repo.ledger('lizbona');
      expect(ledger.members.last.invitedEmail, 'basia@example.com');
    });

    testWidgets('przyjęcie zaproszenia dodaje wyjazd', (tester) async {
      final repo = InMemoryExpensesRepository()
        ..pendingInvites.add(
          const TripInvite(memberId: 'm1', tripId: 't1', tripName: 'Kreta', nickname: 'Wika', invitedBy: 'Ola'),
        );
      await pumpApp(tester, repo);
      expect(find.text('Ola zaprasza Cię na „Kreta”'), findsOneWidget);
      expect(find.text('Twój nick na tym wyjeździe: Wika'), findsOneWidget);
      await tester.tap(find.text('Dołącz'));
      await tester.pumpAndSettle();
      expect(find.text('Kreta'), findsOneWidget);
      expect(find.text('Dołącz'), findsNothing);
    });

    testWidgets('nowy wyjazd, wydatek po równo i spłata', (tester) async {
      final repo = InMemoryExpensesRepository();
      await pumpApp(tester, repo);
      expect(find.text('Nie masz jeszcze wyjazdów do rozliczenia.'), findsOneWidget);

      await tester.tap(find.text('Nowy wyjazd'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Nazwa'), 'Rzym');
      await tester.enterText(find.widgetWithText(TextField, 'Kto jedzie z Tobą?'), 'Ola');
      await tester.pump();
      await tester.tap(find.text('Utwórz wyjazd'));
      await tester.pumpAndSettle();

      expect(find.text('Rzym'), findsOneWidget);
      expect(find.text('Wszystko rozliczone'), findsOneWidget);

      await tester.tap(find.text('Dodaj wydatek'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Na co?'), 'Pizza');
      await tester.enterText(find.widgetWithText(TextField, 'Kwota'), '80');
      await tester.pump();
      await tester.tap(find.text('Zapisz wydatek'));
      await tester.pumpAndSettle();

      expect(find.text('Pizza'), findsOneWidget);
      expect(find.text('Dostaniesz łącznie'), findsOneWidget);
      expect(find.text('40,00 zł'), findsWidgets);
      expect(find.text('Ola → Ty'), findsOneWidget);

      await tester.tap(find.text('Spłacone'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Spłacone'));
      await tester.pumpAndSettle();
      expect(find.text('Wszystko rozliczone'), findsOneWidget);
      expect(find.text('Ola → Ty'), findsNothing);
    });

    testWidgets('podział na części wymaga pełnej kwoty', (tester) async {
      final repo = InMemoryExpensesRepository();
      final trip = await repo.createTrip('Rzym', ['Ola']);
      await pumpApp(tester, repo);
      await tester.tap(find.text(trip.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dodaj wydatek'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Na co?'), 'Bilety');
      await tester.enterText(find.widgetWithText(TextField, 'Kwota'), '100');
      await tester.tap(find.text('Na części'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Ty'), '30');
      await tester.pump();
      expect(find.text('Zostało do rozdzielenia: 70,00 zł'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Zapisz wydatek')).onPressed, isNull);

      await tester.enterText(find.widgetWithText(TextField, 'Ola'), '70');
      await tester.pump();
      expect(find.text('Wszystko rozdzielone'), findsOneWidget);
      await tester.tap(find.text('Zapisz wydatek'));
      await tester.pumpAndSettle();

      final ledger = await repo.ledger(trip.id);
      expect(ledger.expenses.single.shares.values.toList(), [3000, 7000]);
      expect(find.text('Do oddania łącznie'), findsNothing);
      expect(find.text('Dostaniesz łącznie'), findsOneWidget);
    });
  });
}
