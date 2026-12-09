import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config/env.dart';
import 'data/auth_service.dart';
import 'data/country_visits_repository.dart';
import 'data/expenses_repository.dart';
import 'data/planner_repository.dart';
import 'data/profile_repository.dart';
import 'features/auth/login_screen.dart';
import 'features/expenses/expenses_screen.dart';
import 'features/map/world_map_screen.dart';
import 'features/planner/planner_screen.dart';
import 'features/profile/profile_screen.dart';
import 'theme/app_theme.dart';

class PodrozniczyApp extends StatelessWidget {
  const PodrozniczyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Podróżniczy',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: Env.hasSupabase
          ? const AuthGate()
          : HomeShell(
              profiles: InMemoryProfileRepository(),
              visits: InMemoryCountryVisitsRepository.demo(),
              planner: DemoPlannerRepository(),
              expenses: InMemoryExpensesRepository(demo: true),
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
        return HomeShell(
          key: ValueKey(client.auth.currentUser?.id),
          profiles: SupabaseProfileRepository(client),
          visits: SupabaseCountryVisitsRepository(client),
          planner: SupabasePlannerRepository(client),
          expenses: SupabaseExpensesRepository(client),
          onSignOut: auth.signOut,
        );
      },
    );
  }
}

/// Główny ekran z dolnym paskiem czterech zakładek.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.profiles,
    required this.visits,
    required this.planner,
    required this.expenses,
    this.onSignOut,
  });

  final ProfileRepository profiles;
  final CountryVisitsRepository visits;
  final PlannerRepository planner;
  final ExpensesRepository expenses;

  /// Wylogowanie; null w trybie demo.
  final Future<void> Function()? onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  /// Zakładki budujemy dopiero przy pierwszym otwarciu (np. mapa wczytuje granice krajów).
  final _opened = <int>{0};

  @override
  Widget build(BuildContext context) {
    final screens = [
      PlannerScreen(repository: widget.planner),
      WorldMapScreen(repository: widget.visits),
      ExpensesScreen(repository: widget.expenses),
      ProfileScreen(repository: widget.profiles, onSignOut: widget.onSignOut),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < screens.length; i++)
              TickerMode(enabled: i == _index, child: _opened.contains(i) ? screens[i] : const SizedBox.shrink()),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() {
          _index = i;
          _opened.add(i);
        }),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.event_note_outlined),
            selectedIcon: Icon(Icons.event_note),
            label: 'Plan',
          ),
          NavigationDestination(icon: Icon(Icons.public_outlined), selectedIcon: Icon(Icons.public), label: 'Mapa'),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Wydatki',
          ),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
