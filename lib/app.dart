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
import 'data/travel.dart';
import 'data/best_time.dart';
import 'data/weather.dart';
import 'features/auth/login_screen.dart';
import 'features/expenses/expenses_screen.dart';
import 'features/facts/facts_screen.dart';
import 'features/home/sections.dart';
import 'features/location/location_trips_screen.dart';
import 'features/location/location_uploader.dart';
import 'features/map/world_map_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/planner/planner_screen.dart';
import 'features/travel/travel_search_screen.dart';
import 'features/best_time/best_time_screen.dart';
import 'features/weather/weather_screen.dart';
import 'features/profile/profile_screen.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';
import 'theme/app_tokens.dart';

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
                travel: DemoTravelRepository(),
                weather: InMemoryWeatherRepository(demo: true),
                bestTime: const DemoBestTimeRepository(),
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
            travel: SupabaseTravelRepository(client),
            weather: SupabaseWeatherRepository(client),
            bestTime: SupabaseBestTimeRepository(client),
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
    this.travel,
    this.weather,
    this.bestTime,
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

  /// Wyszukiwarka lotów i przejazdów; null = bez tej sekcji.
  final TravelRepository? travel;

  /// Pogoda w miejscach, w których będę; null = bez tej sekcji.
  final WeatherRepository? weather;

  /// „Kiedy najlepiej jechać?” (potrzebuje też pogody i wyszukiwarki miejsc); null = bez tej sekcji.
  final BestTimeRepository? bestTime;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  /// Sekcje na dolnym pasku, w kolejności; reszta jest w menu bocznym.
  late List<AppSection> _bar = parseBar(null, _available.toSet());
  int _index = 0;

  final _scaffold = GlobalKey<ScaffoldState>();

  /// Zakładki można też przełączać, przesuwając palcem w lewo i w prawo.
  final _pages = PageController();

  /// Wysyła moją pozycję, gdy udostępniam ją na jakimś wyjeździe i aplikacja jest otwarta.
  LocationUploader? _uploader;

  bool get _hasBestTime => widget.bestTime != null && widget.weather != null && widget.travel != null;

  /// „Kiedy najlepiej jechać?” dla miejsca z listy pogody.
  void _openBestTime(WeatherPlace p) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          key: const Key('best-time-page'),
          appBar: AppBar(),
          body: SafeArea(
            top: false,
            child: BestTimeScreen(
              repository: widget.bestTime!,
              weather: widget.weather!,
              places: widget.travel!,
              initial: BestTimePlace(name: p.name, country: p.country, lat: p.lat, lon: p.lon),
            ),
          ),
        ),
      ),
    );
  }

  /// Sekcje dostępne w tej wersji (lokalizacja i ciekawostki mogą być wyłączone).
  List<AppSection> get _available => [
    AppSection.plan,
    AppSection.map,
    if (widget.facts != null) AppSection.facts,
    AppSection.expenses,
    if (widget.weather != null && widget.travel != null) AppSection.weather,
    if (_hasBestTime) AppSection.bestTime,
    if (widget.location != null) AppSection.location,
    if (widget.travel != null) AppSection.travel,
    AppSection.profile,
  ];

  @override
  void initState() {
    super.initState();
    final location = widget.location;
    if (location != null) {
      _uploader = LocationUploader(repository: location, locator: widget.locator)..start();
    }
    _restoreBar();
  }

  Future<void> _restoreBar() async {
    final saved = await loadBar(_available.toSet());
    // Zapisany pasek wczytuje się tuż po starcie: zaczynamy od jego pierwszej zakładki.
    if (saved != null && mounted) _setBar(saved, save: false, keepSection: false);
  }

  @override
  void dispose() {
    _uploader?.dispose();
    _pages.dispose();
    super.dispose();
  }

  /// Nowy układ paska; zostajemy na tej samej sekcji, jeśli nadal jest na dole.
  void _setBar(List<AppSection> bar, {bool save = true, bool keepSection = true}) {
    final index = keepSection ? bar.indexOf(_bar[_index]) : 0;
    setState(() {
      _bar = List.unmodifiable(bar);
      _index = index < 0 ? 0 : index;
    });
    if (_pages.hasClients && _pages.page?.round() != _index) _pages.jumpToPage(_index);
    if (save) saveBar(bar);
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

  Widget _screen(AppSection s) => switch (s) {
    AppSection.plan => PlannerScreen(repository: widget.planner),
    AppSection.map => WorldMapScreen(repository: widget.visits),
    AppSection.facts => FactsScreen(repository: widget.facts!, visits: widget.visits),
    AppSection.expenses => ExpensesScreen(
      repository: widget.expenses,
      location: widget.location,
      locator: widget.locator,
    ),
    AppSection.location => LocationTripsScreen(
      expenses: widget.expenses,
      repository: widget.location!,
      locator: widget.locator,
    ),
    AppSection.travel => TravelSearchScreen(repository: widget.travel!),
    AppSection.weather => WeatherScreen(
      repository: widget.weather!,
      places: widget.travel!,
      onBestTime: _hasBestTime ? _openBestTime : null,
    ),
    AppSection.bestTime => BestTimeScreen(
      repository: widget.bestTime!,
      weather: widget.weather!,
      places: widget.travel!,
    ),
    AppSection.profile => ProfileScreen(
      repository: widget.profiles,
      account: widget.account,
      onLanguage: setAppLanguage,
      onSignOut: widget.onSignOut,
    ),
  };

  /// Wybór w menu bocznym: sekcja z paska to skok do zakładki, inna otwiera się jako osobny ekran.
  void _pick(AppSection s) {
    Navigator.of(context).pop();
    final i = _bar.indexOf(s);
    if (i >= 0) return _go(i);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          key: Key('section-${s.name}'),
          appBar: AppBar(),
          body: SafeArea(top: false, child: _screen(s)),
        ),
      ),
    );
  }

  void _openBarSettings() {
    Navigator.of(context).pop();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BarSettingsScreen(available: _available, bar: _bar, onChanged: _setBar),
      ),
    );
  }

  Widget _drawer(L l) {
    final more = _available.where((s) => !_bar.contains(s)).toList();
    final t = Theme.of(context).textTheme;
    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(28, 16, 16, 8),
      child: Text(text, style: t.titleSmall),
    );
    Widget item(AppSection s, {bool selected = false}) => ListTile(
      key: Key('menu-${s.name}'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 28),
      leading: Icon(sectionIcon(s, selected: selected)),
      title: Text(sectionLabel(l, s)),
      selected: selected,
      onTap: () => _pick(s),
    );
    return Drawer(
      key: const Key('side-menu'),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.m),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 20, 16, 4),
              child: Text('Podróżniczy', style: t.titleLarge),
            ),
            header(l.menuOnBar),
            for (var i = 0; i < _bar.length; i++) item(_bar[i], selected: i == _index),
            if (more.isNotEmpty) ...[
              const Divider(indent: 28, endIndent: 28),
              header(l.menuMore),
              for (final s in more) item(s),
            ],
            const Divider(indent: 28, endIndent: 28),
            ListTile(
              key: const Key('menu-settings'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 28),
              leading: const Icon(Icons.tune),
              title: Text(l.menuSettings),
              subtitle: Text(l.menuChangeBar),
              onTap: _openBarSettings,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return Scaffold(
      key: _scaffold,
      drawer: _drawer(l),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpacing.xs),
                child: IconButton(
                  key: const Key('menu-open'),
                  tooltip: l.menuOpen,
                  icon: const Icon(Icons.menu),
                  onPressed: () => _scaffold.currentState?.openDrawer(),
                ),
              ),
            ),
            Expanded(
              // Zakładka buduje się dopiero, gdy pojawi się na ekranie (np. mapa wczytuje granice krajów),
              // a potem zostaje w pamięci, także po zmianie kolejności na pasku.
              child: PageView.custom(
                key: const Key('home-pages'),
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                childrenDelegate: SliverChildBuilderDelegate(
                  (context, i) => _KeepAlive(
                    key: ValueKey(_bar[i]),
                    child: TickerMode(enabled: i == _index, child: _screen(_bar[i])),
                  ),
                  childCount: _bar.length,
                  findChildIndexCallback: (key) {
                    final i = _bar.indexOf((key as ValueKey<AppSection>).value);
                    return i < 0 ? null : i;
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('bottom-bar'),
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: [
          for (final s in _bar)
            NavigationDestination(
              icon: Icon(sectionIcon(s)),
              selectedIcon: Icon(sectionIcon(s, selected: true)),
              label: sectionLabel(l, s),
            ),
        ],
      ),
    );
  }
}

/// Zachowuje stan zakładki (np. przewinięcie, wczytane dane), gdy przesuniemy się na inną.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({super.key, required this.child});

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
