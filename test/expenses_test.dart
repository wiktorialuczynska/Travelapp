import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_app.dart';

import 'package:podrozniczy/l10n/app_localizations.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/expenses.dart';
import 'package:podrozniczy/data/expenses_repository.dart';
import 'package:podrozniczy/data/money.dart';
import 'package:podrozniczy/features/expenses/add_expense_screen.dart';
import 'package:podrozniczy/features/expenses/expenses_screen.dart';

import 'dart:typed_data';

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

    test('waluty bez groszy i przeliczanie kursem', () {
      expect(formatMinor(150000, 'JPY'), '150 000 JPY');
      expect(parseAmount('1500', 'JPY'), 1500);
      expect(parseAmount('1500,5', 'JPY'), isNull);
      expect(parseAmount('19,2', 'EUR'), 1920);
      // 19,20 EUR po 4,2311 = 81,24 zł; 1500 JPY po 0,0252 = 37,80 zł; 100 zł po 39,6825 = 3968 JPY.
      expect(convertMinor(1920, from: 'EUR', to: 'PLN', rate: 4.2311), 8124);
      expect(convertMinor(1500, from: 'JPY', to: 'PLN', rate: 0.0252), 3780);
      expect(convertMinor(10000, from: 'PLN', to: 'JPY', rate: 39.6825), 3968);
      expect(convertMinor(500, from: 'PLN', to: 'PLN', rate: 2), 500);
      expect(parseRate('4,2311'), 4.2311);
      expect(parseRate('0'), isNull);
      expect(parseRate('abc'), isNull);
      expect(formatRate(4.2311), '4,2311');
      expect(formatRate(4.5), '4,5');
      expect(formatRate(0.025212), '0,02521');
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
      // W demo poczty nie ma: aplikacja proponuje wysłać zaproszenie samemu.
      expect(find.text('Wyślij zaproszenie sam'), findsOneWidget);
      expect(find.textContaining('Twój nick: Basia. Zaloguj się adresem basia@example.com'), findsOneWidget);
      await tester.tap(find.text('Zamknij'));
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

    testWidgets('wydatek w euro przeliczony kursem EBC', (tester) async {
      final repo = InMemoryExpensesRepository();
      final trip = await repo.createTrip('Rzym', ['Ola']);
      await pumpApp(tester, repo);
      await tester.tap(find.text(trip.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dodaj wydatek'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Na co?'), 'Muzeum');
      await tester.enterText(find.byKey(const Key('expense-amount')), '20');
      await tester.tap(find.byKey(const Key('expense-currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EUR').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('Kurs EBC z'), findsOneWidget);
      expect(find.text('Razem w walucie wyjazdu: 84,60 zł'), findsOneWidget);

      // Kurs z karty zamiast EBC.
      await tester.enterText(find.byKey(const Key('expense-rate')), '4,3');
      await tester.pump();
      expect(find.text('Razem w walucie wyjazdu: 86,00 zł'), findsOneWidget);
      await tester.tap(find.text('Zapisz wydatek'));
      await tester.pumpAndSettle();

      final e = (await repo.ledger(trip.id)).expenses.single;
      expect(e.amountMinor, 8600);
      expect(e.original?.amountMinor, 2000);
      expect(e.original?.currency, 'EUR');
      expect(e.original?.rate, 4.3);
      expect(find.text('86,00 zł'), findsOneWidget);
      expect(find.text('20,00 EUR'), findsOneWidget);
    });

    testWidgets('bez kursu z sieci można go wpisać ręcznie', (tester) async {
      final repo = InMemoryExpensesRepository();
      final trip = await repo.createTrip('Oslo', ['Ola']);
      await pumpApp(tester, repo);
      await tester.tap(find.text(trip.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dodaj wydatek'));
      await tester.pumpAndSettle();

      await tester.enterText(find.widgetWithText(TextField, 'Na co?'), 'Prom');
      await tester.enterText(find.byKey(const Key('expense-amount')), '100');
      await tester.tap(find.byKey(const Key('expense-currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('NOK').last);
      await tester.pumpAndSettle();
      expect(find.text('Nie udało się pobrać kursu. Wpisz go ręcznie.'), findsOneWidget);
      expect(tester.widget<FilledButton>(find.widgetWithText(FilledButton, 'Zapisz wydatek')).onPressed, isNull);

      await tester.enterText(find.byKey(const Key('expense-rate')), '0,36');
      await tester.pump();
      expect(find.text('Razem w walucie wyjazdu: 36,00 zł'), findsOneWidget);
    });

    testWidgets('wyjazd w euro', (tester) async {
      final repo = InMemoryExpensesRepository();
      await pumpApp(tester, repo);
      await tester.tap(find.text('Nowy wyjazd'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Nazwa'), 'Paryż');
      await tester.tap(find.byKey(const Key('trip-currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EUR').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Utwórz wyjazd'));
      await tester.pumpAndSettle();
      expect((await repo.trips()).single.currency, 'EUR');
    });

    testWidgets('poprawienie wydatku: kwota, waluta i podział', (tester) async {
      final repo = InMemoryExpensesRepository();
      final trip = await repo.createTrip('Rzym', ['Ola']);
      final ids = (await repo.ledger(trip.id)).members.map((m) => m.id).toList();
      await repo.addExpense(
        trip.id,
        title: 'Pizza',
        paidBy: ids[0],
        amountMinor: 8000,
        shares: splitEqually(8000, ids),
      );
      await pumpApp(tester, repo);
      await tester.tap(find.text(trip.name));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Pizza'));
      await tester.pumpAndSettle();
      expect(find.text('Popraw wydatek'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Pizza'), findsOneWidget);
      expect(find.widgetWithText(TextField, '80,00'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Na co?'), 'Pizza i wino');
      await tester.enterText(find.byKey(const Key('expense-amount')), '20');
      await tester.tap(find.byKey(const Key('expense-currency')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('EUR').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Na części'));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Ty'), '50,76');
      await tester.enterText(find.widgetWithText(TextField, 'Ola'), '33,84');
      await tester.pump();
      expect(find.text('Wszystko rozdzielone'), findsOneWidget);
      await tester.tap(find.text('Zapisz zmiany'));
      await tester.pumpAndSettle();

      final e = (await repo.ledger(trip.id)).expenses.single;
      expect(e.title, 'Pizza i wino');
      expect(e.amountMinor, 8460);
      expect(e.original?.currency, 'EUR');
      expect(e.equalSplit, isFalse);
      expect(e.shares.values.toList(), [5076, 3384]);
      expect(find.text('Pizza i wino'), findsOneWidget);
      expect(find.text('20,00 EUR'), findsOneWidget);

      // Ponowne otwarcie pokazuje kwotę w euro i kurs.
      await tester.tap(find.text('Pizza i wino'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '20,00'), findsOneWidget);
      expect(find.widgetWithText(TextField, '4,23'), findsOneWidget);
      expect(find.widgetWithText(TextField, '50,76'), findsOneWidget);
    });

    testWidgets('budżet wyjazdu: ustawienie, przekroczenie i usunięcie', (tester) async {
      final repo = InMemoryExpensesRepository();
      final trip = await repo.createTrip('Rzym', ['Ola']);
      final ids = (await repo.ledger(trip.id)).members.map((m) => m.id).toList();
      await repo.addExpense(
        trip.id,
        title: 'Hotel',
        paidBy: ids[0],
        amountMinor: 120000,
        shares: splitEqually(120000, ids),
      );
      await pumpApp(tester, repo);
      await tester.tap(find.text(trip.name));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('budget-set')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('budget-amount')), '2000');
      await tester.pump();
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(find.text('Zostało 800,00 zł'), findsOneWidget);
      expect(find.text('Wydane 1 200,00 zł z 2 000,00 zł'), findsOneWidget);

      await tester.tap(find.byKey(const Key('budget-card')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('budget-amount')), '1000');
      await tester.pump();
      await tester.tap(find.text('Zapisz'));
      await tester.pumpAndSettle();
      expect(find.text('Ponad budżet o 200,00 zł'), findsOneWidget);

      await tester.tap(find.byKey(const Key('budget-card')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Usuń budżet'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('budget-set')), findsOneWidget);
      expect((await repo.trips()).single.budgetMinor, isNull);
    });

    testWidgets('mail z zaproszeniem: wysłany, a potem ponownie z listy osób', (tester) async {
      final repo = InMemoryExpensesRepository(demo: true)..inviteDelivery = InviteDelivery.sent;
      await pumpApp(tester, repo);
      await tester.tap(find.text('Lizbona'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Dodaj osobę'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('member-name')), 'Basia');
      await tester.enterText(find.byKey(const Key('member-email')), 'basia@example.com');
      await tester.tap(find.text('Dodaj'));
      await tester.pumpAndSettle();
      expect(find.text('Wysłaliśmy zaproszenie na basia@example.com.'), findsOneWidget);
      expect(repo.sentInvites, hasLength(1));
      expect(repo.lastInviteLanguage, 'pl');

      await tester.tap(find.text('czeka na dołączenie'));
      await tester.pumpAndSettle();
      expect(find.text('Zaproszenie dla Basia'), findsOneWidget);
      await tester.tap(find.text('Wyślij ponownie maila'));
      await tester.pumpAndSettle();
      expect(repo.sentInvites, hasLength(2));
    });

    group('skan paragonu', () {
      Future<(InMemoryExpensesRepository, String)> openForm(WidgetTester tester, {String mime = 'image/jpeg'}) async {
        final repo = InMemoryExpensesRepository();
        final trip = await repo.createTrip('Lizbona', ['Ola']);
        final ledger = await repo.ledger(trip.id);
        bool? usedCamera;
        await tester.pumpWidget(
          testApp(
            home: AddExpenseScreen(
              repository: repo,
              ledger: ledger,
              pickReceipt: ({required bool camera}) async {
                usedCamera = camera;
                return (bytes: Uint8List.fromList([1, 2, 3]), mimeType: mime);
              },
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('scan-receipt')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('scan-camera')));
        await tester.pumpAndSettle();
        expect(usedCamera, isTrue);
        return (repo, trip.id);
      }

      testWidgets('wypełnia tytuł, kwotę w euro z kursem i kategorię', (tester) async {
        final (repo, tripId) = await openForm(tester);
        expect(repo.scans, 1);
        expect(find.text('Sprawdź odczytane dane przed zapisem.'), findsOneWidget);
        expect(find.text('Pastéis de Belém'), findsOneWidget);
        expect(tester.widget<TextField>(find.byKey(const Key('expense-amount'))).controller!.text, '12,60');
        expect(find.text('Razem w walucie wyjazdu: 53,30\u00A0zł'), findsOneWidget);
        expect(tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Jedzenie')).selected, isTrue);

        await tester.pump(const Duration(seconds: 6)); // komunikat znika i nie zasłania przycisku
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(find.text('Zapisz wydatek'), 200, scrollable: find.byType(Scrollable).first);
        await tester.tap(find.text('Zapisz wydatek'));
        await tester.pumpAndSettle();
        final e = (await repo.ledger(tripId)).expenses.single;
        expect(e.original?.currency, 'EUR');
        expect(e.original?.amountMinor, 1260);
        expect(e.category, ExpenseCategory.food);
      });

      testWidgets('zdjęcie bez paragonu daje jasny komunikat', (tester) async {
        final repo = InMemoryExpensesRepository()..demoScan = null;
        final trip = await repo.createTrip('Lizbona', ['Ola']);
        await tester.pumpWidget(
          testApp(
            home: AddExpenseScreen(
              repository: repo,
              ledger: await repo.ledger(trip.id),
              pickReceipt: ({required bool camera}) async => (bytes: Uint8List(3), mimeType: 'image/png'),
            ),
          ),
        );
        await tester.tap(find.byKey(const Key('scan-receipt')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('scan-gallery')));
        await tester.pumpAndSettle();
        expect(find.text('Na zdjęciu nie widać paragonu. Spróbuj wyraźniejszego zdjęcia.'), findsOneWidget);
        expect(tester.widget<TextField>(find.byKey(const Key('expense-amount'))).controller!.text, isEmpty);
      });

      testWidgets('nieobsługiwany plik nie idzie do AI', (tester) async {
        final (repo, _) = await openForm(tester, mime: 'image/heic');
        expect(repo.scans, 0);
        expect(find.text('Nie udało się odczytać paragonu. Wpisz dane ręcznie.'), findsOneWidget);
      });

      test('odpowiedź funkcji: kwota w groszach, waluty bez groszy', () {
        final eur = ReceiptScan.fromJson({'title': 'Bar', 'total': 12.6, 'currency': 'EUR', 'category': 'food'});
        expect(eur.amountMinor, 1260);
        final jpy = ReceiptScan.fromJson({'title': 'Ramen', 'total': 1200, 'currency': 'JPY', 'category': 'x'});
        expect([jpy.amountMinor, jpy.category], [1200, ExpenseCategory.other]);
      });
    });
  });
}
