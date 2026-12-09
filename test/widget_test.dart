import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/expenses_repository.dart';
import 'package:podrozniczy/data/planner_repository.dart';
import 'package:podrozniczy/app.dart';
import 'package:podrozniczy/data/auth_service.dart';
import 'package:podrozniczy/data/country_visits_repository.dart';
import 'package:podrozniczy/data/profile_repository.dart';
import 'package:podrozniczy/data/traveler_profile.dart';
import 'package:podrozniczy/features/auth/login_screen.dart';

class FakeAuth implements AuthService {
  String? sentTo;
  String? verified;
  bool limitReached = false;
  @override
  Future<void> sendCode(String email) async {
    if (limitReached) throw const TooManyEmails();
    sentTo = email;
  }

  @override
  Future<void> verifyCode(String email, String code) async {
    if (code != '123456') throw Exception('zły kod');
    verified = email;
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Dolny pasek przełącza cztery zakładki', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeShell(
          profiles: InMemoryProfileRepository(),
          visits: InMemoryCountryVisitsRepository.demo(),
          planner: DemoPlannerRepository(delay: Duration.zero),
          expenses: InMemoryExpensesRepository(demo: true),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Lizbona, 2 dni'), findsOneWidget);

    await tester.tap(find.text('Mapa'));
    // Granice krajów wczytują się z pliku: czekamy na prawdziwe I/O.
    for (var i = 0; i < 50 && find.text('Byłam w 13 krajach').evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    expect(find.text('Byłam w 13 krajach'), findsOneWidget);

    await tester.tap(find.text('Wydatki'));
    await tester.pumpAndSettle();
    expect(find.text('Lizbona'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Jak lubisz podróżować?'), findsOneWidget);
  });

  testWidgets('Profil zapisuje zmienione preferencje', (tester) async {
    final repo = InMemoryProfileRepository(const TravelerProfile(interests: {'Jedzenie'}));
    await tester.pumpWidget(
      MaterialApp(
        home: HomeShell(
          profiles: repo,
          visits: InMemoryCountryVisitsRepository(),
          planner: DemoPlannerRepository(delay: Duration.zero),
          expenses: InMemoryExpensesRepository(demo: true),
        ),
      ),
    );
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Muzea'));
    await tester.tap(find.text('Luksus'));
    await tester.pump();
    await tester.scrollUntilVisible(find.text('Zapisz preferencje'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Zapisz preferencje'));
    await tester.pumpAndSettle();

    final saved = await repo.load();
    expect(saved.interests, {'Jedzenie', 'Muzea'});
    expect(saved.style, TravelStyle.luxury);
  });

  testWidgets('Logowanie: e-mail, potem kod', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(MaterialApp(home: LoginScreen(auth: auth)));

    await tester.enterText(find.byKey(const Key('login-email')), 'zly-adres');
    await tester.tap(find.text('Wyślij kod'));
    await tester.pump();
    expect(find.text('Wpisz poprawny adres e-mail.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-email')), 'ola@example.com');
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    expect(auth.sentTo, 'ola@example.com');

    await tester.enterText(find.byKey(const Key('login-code')), '000000');
    await tester.tap(find.text('Zaloguj'));
    await tester.pumpAndSettle();
    expect(find.textContaining('nieprawidłowy'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-code')), '123456');
    await tester.tap(find.text('Zaloguj'));
    await tester.pumpAndSettle();
    expect(auth.verified, 'ola@example.com');
  });

  testWidgets('Logowanie: limit maili pokazuje jasny komunikat', (tester) async {
    final auth = FakeAuth()..limitReached = true;
    await tester.pumpWidget(MaterialApp(home: LoginScreen(auth: auth)));
    await tester.enterText(find.byKey(const Key('login-email')), 'ola@example.com');
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    expect(find.textContaining('za godzinę'), findsOneWidget);
    expect(find.byKey(const Key('login-code')), findsNothing);
  });

  test('Profil podróżnika: zapis i odczyt wiersza bazy', () {
    const p = TravelerProfile(
      interests: {'Widoki', 'Historia'},
      birthYear: 1999,
      style: TravelStyle.backpacker,
      tempo: 4,
      dailyBudget: 300,
    );
    final back = TravelerProfile.fromRow(p.toRow());
    expect(back.interests, p.interests);
    expect(back.birthYear, 1999);
    expect(back.style, TravelStyle.backpacker);
    expect(back.tempo, 4);
    expect(back.dailyBudget, 300);
    expect(p.toRow()['interests'], ['Historia', 'Widoki']);
  });
}
