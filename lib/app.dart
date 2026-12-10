import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/env.dart';
import 'data/account_repository.dart';
import 'data/auth_service.dart';
import 'data/country_visits_repository.dart';
import 'data/expenses_repository.dart';
import 'data/facts.dart';
import 'data/location.dart';
import 'data/locator.dart';
import 'data/planner_repository.dart';
import 'data/profile_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/expenses/expenses_screen.dart';
import 'features/facts/facts_screen.dart';
import 'features/location/location_uploader.dart';
import 'features/map/world_map_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/planner/planner_screen.dart';
import 'features/profile/profile_screen.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

/// Język aplikacji; null = język telefonu (polski albo angielski, inaczej polski).
final appLocale = ValueNotifier<Locale?>(null);

void setAppLanguage(String code) => appLocale.value = Locale(code);

class PodrozniczyApp extends StatelessWidget {
  const PodrozniczyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale?>(
      valueListenable: appLocale,
      builder: (context, locale, _) => MaterialApp(
        title: 'Podróżniczy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        locale: locale,
        supportedLocales: L.supportedLocales,
        localizationsDelegates: const [
          L.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        localeListResolutionCallback: (wanted, supported) {
          for (final w in wanted ?? const <Locale>[]) {
            for (final s in supported) {
              if (s.languageCode == w.languageCode) return s;
            }
          }
          return const Locale('pl');
        },
        home: Env.hasSupabase
            ? const AuthGate()
            : HomeShell(
                profiles: InMemoryProfileRepository(),
                account: InMemoryAccountRepository(),
                visits: InMemoryCountryVisitsRepository.demo(),
                planner: DemoPlannerRepository(),
                expenses: InMemoryExpensesRepository(demo: true),
                location: InMemoryLocationRepository(demo: true),
                facts: DemoFactsRepository(),
              ),
      ),
    );
  }
}

/// Pokazuje logowanie albo aplikację, zależnie od sesji w Supabase.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    final auth = SupabaseAuthService(client);
    return StreamBuilder<AuthState>(
      stream: client.auth.onAuthStateChange,
      builder: (context, _) {
        if (client.auth.currentSession == null) return LoginScreen(auth: auth);
        final account = SupabaseAccountRepository(client);
        return AccountGate(
          key: ValueKey(client.auth.currentUser?.id),
          repository: account,
          home: HomeShell(
            profiles: SupabaseProfileRepository(client),
            account: account,
            visits: SupabaseCountryVisitsRepository(client),
            planner: SupabasePlannerRepository(client),
            expenses: SupabaseExpensesRepository(client),
            location: SupabaseLocationRepository(client),
            facts: SupabaseFactsRepository(client),
            onSignOut: auth.signOut,
          ),
        );
      },
    );
  }
}

/// Po zalogowaniu: wczytuje konto, ustawia język i przy pierwszym logowaniu pokazuje powitanie.
class AccountGate extends StatefulWidget {
  const AccountGate({super.key, required this.repository, required this.home});

  final AccountRepository repository;
  final Widget home;

  @override
  State<AccountGate> createState() => _AccountGateState();
}

class _AccountGateState extends State<AccountGate> {
  Account? _account;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final a = await widget.repository.load();
      if (!mounted) return;
      if (a.onboarded) setAppLanguage(a.language);
      setState(() => _account = a);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = _account;
    if (a == null) {
      return Scaffold(
        body: Center(
          child: _failed
              ? FilledButton(onPressed: _load, child: Text(L.of(context).retry))
              : const CircularProgressIndicator(),
        ),
      );
    }
    if (!a.onboarded) {
      return OnboardingScreen(
        account: a.copyWith(language: appLocale.value?.languageCode ?? Localizations.localeOf(context).languageCode),
        repository: widget.repository,
        onLanguage: setAppLanguage,
        onDone: (saved) => setState(() => _account = saved),
      );
    }
    return widget.home;
  }
}

/// Główny ekran z dolnym paskiem zakładek (plan, mapa, ciekawostki, wydatki, profil).
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.profiles,
    required this.visits,
    required this.planner,
    required this.expenses,
    this.account,
    this.onSignOut,
    this.location,
    this.locator = const DeviceLocator(),
    this.facts,
  });

  final ProfileRepository profiles;
  final CountryVisitsRepository visits;
  final PlannerRepository planner;
  final ExpensesRepository expenses;

  /// Konto (nick, zdjęcie, język); null w testach bez konta.
  final AccountRepository? account;

  /// Wylogowanie; null w trybie demo.
  final Future<void> Function()? onSignOut;

  /// Udostępnianie lokalizacji na wyjazdach; null = funkcja ukryta.
  final LocationRepository? location;
  final Locator locator;

  /// Ciekawostki o krajach; null = bez zakładki „Czy wiesz, że…”.
  final FactsRepository? facts;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  /// Zakładki można też przełączać, przesuwając palcem w lewo i w prawo.
  final _pages = PageController();

  /// Wysyła moją pozycję, gdy udostępniam ją na jakimś wyjeździe i aplikacja jest otwarta.
  LocationUploader? _uploader;

  @override
  void initState() {
    super.initState();
    final location = widget.location;
    if (location != null) {
      _uploader = LocationUploader(repository: location, locator: widget.locator)..start();
    }
  }

  @override
  void dispose() {
    _uploader?.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (i == _index) return;
    // Sąsiednią zakładkę przewijamy, dalszą pokazujemy od razu (bez budowania tych pomiędzy).
    if ((i - _index).abs() == 1) {
      _pages.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    } else {
      _pages.jumpToPage(i);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final screens = [
      PlannerScreen(repository: widget.planner),
      WorldMapScreen(repository: widget.visits),
      if (widget.facts case final facts?) FactsScreen(repository: facts, visits: widget.visits),
      ExpensesScreen(repository: widget.expenses, location: widget.location, locator: widget.locator),
      ProfileScreen(
        repository: widget.profiles,
        account: widget.account,
        onLanguage: setAppLanguage,
        onSignOut: widget.onSignOut,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        // Zakładka buduje się dopiero, gdy pojawi się na ekranie (np. mapa wczytuje granice krajów),
        // a potem zostaje w pamięci.
        child: PageView(
          key: const Key('home-pages'),
          controller: _pages,
          onPageChanged: (i) => setState(() => _index = i),
          children: [
            for (var i = 0; i < screens.length; i++)
              _KeepAlive(
                child: TickerMode(enabled: i == _index, child: screens[i]),
              ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.event_note_outlined),
            selectedIcon: const Icon(Icons.event_note),
            label: l.navPlan,
          ),
          NavigationDestination(
            icon: const Icon(Icons.public_outlined),
            selectedIcon: const Icon(Icons.public),
            label: l.navMap,
          ),
          if (widget.facts != null)
            NavigationDestination(
              icon: const Icon(Icons.lightbulb_outline),
              selectedIcon: const Icon(Icons.lightbulb),
              label: l.navFacts,
            ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: l.navExpenses,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l.navProfile,
          ),
        ],
      ),
    );
  }
}

/// Zachowuje stan zakładki (np. przewinięcie, wczytane dane), gdy przesuniemy się na inną.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
