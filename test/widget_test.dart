import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_app.dart';

import 'package:podrozniczy/l10n/app_localizations.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/data/expenses_repository.dart';
import 'package:podrozniczy/data/planner_repository.dart';
import 'package:podrozniczy/app.dart';
import 'package:podrozniczy/data/auth_service.dart';
import 'package:podrozniczy/data/country_visits_repository.dart';
import 'package:podrozniczy/data/profile_repository.dart';
import 'package:podrozniczy/data/traveler_profile.dart';
import 'package:podrozniczy/data/account_repository.dart';
import 'package:podrozniczy/features/auth/login_screen.dart';
import 'package:podrozniczy/features/onboarding/onboarding_screen.dart';
import 'package:podrozniczy/features/profile/account_section.dart';
import 'package:podrozniczy/widgets/avatar.dart';
import 'package:podrozniczy/widgets/google_logo.dart';
import 'package:podrozniczy/config/links.dart';

class FakeAuth implements AuthService {
  String? sentTo;
  String? verified;
  CodePurpose? verifiedFor;
  String? signedIn;
  String? newPassword;
  bool limitReached = false;
  final accounts = <String, String>{'ola@example.com': 'tajnehaslo'};

  @override
  Future<void> sendCode(String email) async {
    if (limitReached) throw const TooManyEmails();
    sentTo = email;
  }

  @override
  Future<void> verifyCode(String email, String code, {CodePurpose purpose = CodePurpose.login}) async {
    if (code != '123456') throw const AuthFailure(AuthProblem.badCode);
    verified = email;
    verifiedFor = purpose;
  }

  @override
  Future<void> signInWithPassword(String email, String password) async {
    if (accounts[email] != password) throw const AuthFailure(AuthProblem.wrongPassword);
    signedIn = email;
  }

  @override
  Future<bool> signUp(String email, String password) async {
    if (accounts.containsKey(email)) throw const AuthFailure(AuthProblem.accountExists);
    accounts[email] = password;
    return true;
  }

  @override
  Future<void> sendPasswordReset(String email) async => sentTo = email;

  Set<SocialProvider> social = {};
  SocialProvider? socialSignIn;

  @override
  Future<Set<SocialProvider>> socialProviders() async => social;

  @override
  Future<void> signInWith(SocialProvider provider) async => socialSignIn = provider;

  @override
  Future<void> resetPassword(String email, String code, String newPassword) async {
    if (code != '123456') throw const AuthFailure(AuthProblem.badCode);
    this.newPassword = newPassword;
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Granice krajów wczytane w poprzednim teście należą do jego (udawanego) czasu: wczytujemy je od nowa.
    rootBundle.evict('assets/geo/countries.json');
  });

  testWidgets('Dolny pasek przełącza cztery zakładki', (tester) async {
    await tester.pumpWidget(
      testApp(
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
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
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

  testWidgets('Przesunięcie palcem zmienia zakładkę, a przeciąganie globusa nie', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: HomeShell(
          profiles: InMemoryProfileRepository(),
          visits: InMemoryCountryVisitsRepository.demo(),
          planner: DemoPlannerRepository(delay: Duration.zero),
          expenses: InMemoryExpensesRepository(demo: true),
        ),
      ),
    );
    await tester.pump();
    int selected() => tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;
    expect(selected(), 0);

    await tester.fling(find.byKey(const Key('home-pages')), const Offset(-400, 0), 1500);
    // Mapa jeszcze się wczytuje (kręci się wskaźnik), więc zamiast pumpAndSettle kilka klatek.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(selected(), 1);
    for (var i = 0; i < 200 && find.byKey(const Key('world-map')).evaluate().isEmpty; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pump();
    }
    await tester.drag(find.byKey(const Key('world-map')), const Offset(-300, 0));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(selected(), 1, reason: 'globus się obraca, zakładka zostaje');

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(selected(), 3);
    expect(find.text('Jak lubisz podróżować?'), findsOneWidget);
    await tester.fling(find.byKey(const Key('home-pages')), const Offset(400, 0), 1500);
    await tester.pumpAndSettle();
    expect(selected(), 2);
  });

  testWidgets('Profil zapisuje zmienione preferencje', (tester) async {
    final repo = InMemoryProfileRepository(const TravelerProfile(interests: {'Jedzenie'}));
    await tester.pumpWidget(
      testApp(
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
    await tester.scrollUntilVisible(
      find.text('Zapisz preferencje'),
      200,
      // Pionowa lista na zakładce Profil (ostatnia z zachowanych zakładek).
      scrollable: find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).last,
    );
    await tester.tap(find.text('Zapisz preferencje'));
    await tester.pumpAndSettle();

    final saved = await repo.load();
    expect(saved.interests, {'Jedzenie', 'Muzea'});
    expect(saved.style, TravelStyle.luxury);
  });

  testWidgets('Logowanie: e-mail, potem kod', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(testApp(home: LoginScreen(auth: auth)));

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
    await tester.pumpWidget(testApp(home: LoginScreen(auth: auth)));
    await tester.enterText(find.byKey(const Key('login-email')), 'ola@example.com');
    await tester.tap(find.text('Wyślij kod'));
    await tester.pumpAndSettle();
    expect(find.textContaining('za godzinę'), findsOneWidget);
    expect(find.byKey(const Key('login-code')), findsNothing);
  });

  testWidgets('Logowanie hasłem: złe hasło, nowe konto z kodem, reset hasła', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(testApp(home: LoginScreen(auth: auth)));
    await tester.tap(find.text('Hasło'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('login-email')), 'ola@example.com');
    await tester.enterText(find.byKey(const Key('login-password')), 'krotkie');
    await tester.tap(find.text('Zaloguj'));
    await tester.pump();
    expect(find.text('Hasło musi mieć co najmniej 8 znaków.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-password')), 'zlehaslo1');
    await tester.tap(find.text('Zaloguj'));
    await tester.pumpAndSettle();
    expect(find.text('Zły e-mail albo hasło.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('login-password')), 'tajnehaslo');
    await tester.tap(find.text('Zaloguj'));
    await tester.pumpAndSettle();
    expect(auth.signedIn, 'ola@example.com');

    await tester.enterText(find.byKey(const Key('login-email')), 'kuba@example.com');
    await tester.enterText(find.byKey(const Key('login-password')), 'nowehaslo1');
    await tester.tap(find.text('Załóż konto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Konto prawie gotowe'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('login-code')), '123456');
    await tester.tap(find.text('Zaloguj'));
    await tester.pumpAndSettle();
    expect(auth.verifiedFor, CodePurpose.signup);

    await tester.tap(find.text('Zmień e-mail'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nie pamiętam hasła'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login-code')), '123456');
    await tester.enterText(find.byKey(const Key('login-new-password')), 'calkiemnowe1');
    await tester.tap(find.text('Ustaw nowe hasło'));
    await tester.pumpAndSettle();
    expect(auth.newPassword, 'calkiemnowe1');
  });

  testWidgets('Logowanie po angielsku', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: LoginScreen(auth: FakeAuth()),
        locale: const Locale('en'),
      ),
    );
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('Email code'), findsOneWidget);
  });

  testWidgets('Apple i Google: przyciski tylko dla włączonych logowań', (tester) async {
    final auth = FakeAuth();
    await tester.pumpWidget(testApp(home: LoginScreen(auth: auth)));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-apple')), findsNothing);
    expect(find.byKey(const Key('login-google')), findsNothing);

    auth.social = {SocialProvider.google};
    await tester.pumpWidget(
      testApp(
        home: LoginScreen(key: UniqueKey(), auth: auth),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-apple')), findsNothing);
    expect(
      find.descendant(of: find.byKey(const Key('login-google')), matching: find.byType(GoogleLogo)),
      findsOneWidget,
    );
    await tester.tap(find.text('Kontynuuj z Google'));
    await tester.pumpAndSettle();
    expect(auth.socialSignIn, SocialProvider.google);

    auth.social = {SocialProvider.apple, SocialProvider.google};
    await tester.pumpWidget(
      testApp(
        home: LoginScreen(key: UniqueKey(), auth: auth),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kontynuuj z Apple'));
    await tester.pumpAndSettle();
    expect(auth.socialSignIn, SocialProvider.apple);
  });

  test('ustawienia Supabase: które logowania są włączone', () {
    expect(enabledProvidersFromSettings({}), isEmpty);
    expect(
      enabledProvidersFromSettings({
        'external': {'apple': false, 'google': true, 'email': true},
      }),
      {SocialProvider.google},
    );
  });

  testWidgets('Logowanie po niemiecku i ukraińsku', (tester) async {
    for (final (code, text) in [('de', 'Code senden'), ('uk', 'Надіслати код')]) {
      await tester.pumpWidget(
        testApp(
          home: LoginScreen(auth: FakeAuth()),
          locale: Locale(code),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget, reason: code);
    }
  });

  testWidgets('Powitanie pokazuje 7 języków', (tester) async {
    await tester.pumpWidget(
      testApp(
        home: OnboardingScreen(
          account: const Account(email: 'ola@example.com'),
          repository: InMemoryAccountRepository(const Account(email: 'ola@example.com')),
          onLanguage: (_) {},
          onDone: (_) {},
          pickPhoto: noPhoto,
        ),
      ),
    );
    for (final code in ['pl', 'en', 'de', 'es', 'fr', 'it', 'uk']) {
      expect(find.byKey(Key('lang-$code')), findsOneWidget, reason: code);
    }
    expect(L.supportedLocales.length, 7);
  });

  testWidgets('Powitanie: język, nick i zapis konta', (tester) async {
    final repo = InMemoryAccountRepository(const Account(email: 'ola.nowak@example.com'));
    String? language;
    Account? done;
    await tester.pumpWidget(
      testApp(
        home: OnboardingScreen(
          account: const Account(email: 'ola.nowak@example.com'),
          repository: repo,
          onLanguage: (l) => language = l,
          onDone: (a) => done = a,
          pickPhoto: noPhoto,
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('lang-en')));
    await tester.pump();
    expect(language, 'en');
    await tester.tap(find.text('Dalej'));
    await tester.pumpAndSettle();
    expect(find.text('Ola'), findsWidgets);

    await tester.enterText(find.byKey(const Key('onb-nick')), '  ');
    await tester.tap(find.text('Zaczynamy'));
    await tester.pump();
    expect(find.text('Nick musi mieć od 1 do 40 znaków.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('onb-nick')), 'Olka');
    await tester.tap(find.text('Zaczynamy'));
    await tester.pumpAndSettle();
    expect(done?.nickname, 'Olka');
    expect(done?.language, 'en');
    expect(done?.onboarded, isTrue);
  });

  testWidgets('Profil: zmiana nicku i ustawienie hasła', (tester) async {
    final repo = InMemoryAccountRepository();
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AccountSection(repository: repo, onLanguage: (_) {}, pickPhoto: noPhoto),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('account-nick')), 'Wiktoria');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.check));
    await tester.pumpAndSettle();
    expect((await repo.load()).nickname, 'Wiktoria');

    await tester.tap(find.text('Ustaw hasło'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('set-password')), 'mojehaslo1');
    await tester.tap(find.text('Zapisz'));
    await tester.pumpAndSettle();
    expect(repo.password, 'mojehaslo1');
  });

  testWidgets('usunięcie konta wymaga wpisania USUŃ, eksport kopiuje dane', (tester) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = InMemoryAccountRepository();
    var deleted = false;
    String? clipboard;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') clipboard = (call.arguments as Map)['text'] as String;
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(
      testApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AccountSection(
              repository: repo,
              onLanguage: (_) {},
              pickPhoto: noPhoto,
              onDeleted: () => deleted = true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('export-data')));
    await tester.pumpAndSettle();
    expect(clipboard, contains('demo@podrozniczy.pl'));

    await tester.tap(find.byKey(const Key('delete-account')));
    await tester.pumpAndSettle();
    expect(find.text('Usunąć konto na zawsze?'), findsOneWidget);
    final confirm = find.widgetWithText(FilledButton, 'Usuń na zawsze');
    expect(tester.widget<FilledButton>(confirm).onPressed, isNull);
    await tester.enterText(find.byKey(const Key('delete-word')), 'usuń');
    await tester.pump();
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(repo.deleted, isTrue);
    expect(deleted, isTrue);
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

  test('Logo Google mieści się w siatce 48×48', () {
    for (final (_, d) in [
      (0, 'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0z'),
      (0, 'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59H24v9.02h1V20z'),
    ]) {
      final b = parseSvgPath(d).getBounds();
      expect(b.left, greaterThanOrEqualTo(0));
      expect(b.right, lessThanOrEqualTo(48));
    }
    final s = parseSvgPath('M10 10s5 0 10 10').getBounds();
    expect(s.right, closeTo(20, 0.01));
    expect(() => parseSvgPath('M0 0a1 1 0 0 0 1 1'), throwsFormatException);
  });

  test('Polityka prywatności otwiera się w języku aplikacji', () {
    expect(privacyPolicyUrlFor('pl'), endsWith('privacy.html#pl'));
    expect(privacyPolicyUrlFor('uk'), endsWith('#uk'));
    expect(privacyPolicyUrlFor('xx'), endsWith('#en'));
    final html = File('web/privacy.html').readAsStringSync();
    for (final lang in privacyPolicyLanguages) {
      expect(html, contains('<section id="$lang"'), reason: lang);
    }
    for (final lang in appLanguages.keys) {
      expect(privacyPolicyLanguages, contains(lang));
    }
  });
}
