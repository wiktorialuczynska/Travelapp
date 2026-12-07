import 'package:supabase_flutter/supabase_flutter.dart';

import 'trip_plan.dart';

/// Błąd planera z komunikatem do pokazania użytkownikowi.
class PlannerException implements Exception {
  const PlannerException(this.code);

  final String code;

  String get message => switch (code) {
    'daily_limit' => 'Na dziś wykorzystano limit planów. Spróbuj jutro.',
    'not_configured' => 'Planer AI nie jest jeszcze włączony na serwerze.',
    'busy' => 'Planer jest teraz zajęty. Spróbuj za chwilę.',
    'refused' => 'Nie udało się ułożyć takiego planu. Zmień prośbę.',
    'unauthorized' => 'Zaloguj się ponownie.',
    'bad_request' => 'Sprawdź cel podróży i liczbę dni (1–14).',
    'offline' => 'Brak połączenia z internetem.',
    _ => 'Coś poszło nie tak. Spróbuj jeszcze raz.',
  };

  @override
  String toString() => 'PlannerException($code)';
}

abstract class PlannerRepository {
  /// Ostatni plan użytkownika albo null.
  Future<PlanVersion?> latest();

  /// Nowy plan (wersja 1).
  Future<PlanVersion> create(TripRequest request);

  /// Poprawiony plan (kolejna wersja).
  Future<PlanVersion> refine(String planId, String feedback);
}

/// Tryb demo: zawsze przykładowa Lizbona, bez AI.
class DemoPlannerRepository implements PlannerRepository {
  DemoPlannerRepository({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;
  PlanVersion? _current = PlanVersion(planId: 'demo', version: 1, plan: demoPlan);

  @override
  Future<PlanVersion?> latest() async => _current;

  @override
  Future<PlanVersion> create(TripRequest request) async {
    await Future<void>.delayed(delay);
    return _current = PlanVersion(planId: 'demo', version: 1, plan: demoPlan);
  }

  @override
  Future<PlanVersion> refine(String planId, String feedback) async {
    await Future<void>.delayed(delay);
    final v = _current?.version ?? 0;
    return _current = PlanVersion(planId: planId, version: v + 1, plan: demoPlan);
  }
}

/// Plany z funkcji plan-trip w Supabase.
class SupabasePlannerRepository implements PlannerRepository {
  SupabasePlannerRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<PlanVersion?> latest() async {
    final plan = await _client
        .from('trip_plans')
        .select('id, trip_plan_versions(version, plan)')
        .order('created_at', ascending: false)
        .order('version', referencedTable: 'trip_plan_versions', ascending: false)
        .limit(1, referencedTable: 'trip_plan_versions')
        .limit(1)
        .maybeSingle();
    final versions = plan?['trip_plan_versions'] as List?;
    if (plan == null || versions == null || versions.isEmpty) return null;
    final v = versions.first as Map<String, dynamic>;
    return PlanVersion(
      planId: plan['id'] as String,
      version: v['version'] as int,
      plan: TripPlan.fromJson(v['plan'] as Map<String, dynamic>),
    );
  }

  @override
  Future<PlanVersion> create(TripRequest request) => _invoke(request.toJson());

  @override
  Future<PlanVersion> refine(String planId, String feedback) =>
      _invoke({'planId': planId, 'feedback': feedback.trim()});

  Future<PlanVersion> _invoke(Map<String, dynamic> body) async {
    try {
      final res = await _client.functions.invoke('plan-trip', body: body);
      final data = res.data as Map<String, dynamic>;
      return PlanVersion(
        planId: data['planId'] as String,
        version: data['version'] as int,
        plan: TripPlan.fromJson(data['plan'] as Map<String, dynamic>),
      );
    } on FunctionException catch (e) {
      final details = e.details;
      final code = details is Map ? details['error'] as String? : null;
      throw PlannerException(code ?? (e.status == 401 ? 'unauthorized' : 'unknown'));
    } on PlannerException {
      rethrow;
    } catch (_) {
      throw const PlannerException('offline');
    }
  }
}

/// Przykładowy plan do trybu demo i podglądu wyglądu.
const demoPlan = TripPlan(
  title: 'Lizbona',
  summary: 'Dwa dni między Belém, Alfamą i punktami widokowymi, z lokalnym jedzeniem po drodze.',
  totalCostPln: 260,
  tips: ['Kup kartę Viva Viagem na metro i tramwaje.', 'Wygodne buty: Lizbona stoi na siedmiu wzgórzach.'],
  days: [
    PlanDay(
      day: 1,
      theme: 'Belém i zachód słońca',
      stops: [
        PlanStop(
          time: '09:00',
          name: 'Pastéis de Belém',
          description: 'Śniadanie: oryginalne pastel de nata.',
          category: 'food',
          durationMinutes: 45,
          costPln: 8,
          openingHours: '8:00–23:00',
          transport: 'Tramwaj 15E, 25 min',
          funFact: 'Przepis powstał w pobliskim klasztorze i do dziś jest tajemnicą.',
        ),
        PlanStop(
          time: '10:00',
          name: 'Klasztor Hieronimitów',
          description: 'Arcydzieło stylu manuelińskiego.',
          category: 'sight',
          durationMinutes: 90,
          costPln: 78,
          openingHours: '9:30–18:00',
          transport: '5 min pieszo',
        ),
        PlanStop(
          time: '13:00',
          name: 'LX Factory',
          description: 'Obiad i targ designu w dawnej fabryce.',
          category: 'food',
          durationMinutes: 120,
          costPln: 65,
          transport: 'Bus 732, 12 min',
        ),
        PlanStop(
          time: '16:30',
          name: 'Miradouro da Senhora do Monte',
          description: 'Najwyższy punkt widokowy, mniej tłoczny niż inne.',
          category: 'nature',
          durationMinutes: 60,
          transport: 'Tramwaj 28',
          hiddenGem: true,
        ),
      ],
    ),
    PlanDay(
      day: 2,
      theme: 'Alfama i ocean',
      stops: [
        PlanStop(
          time: '09:30',
          name: 'Alfama na piechotę',
          description: 'Zaułki, azulejos i fado w tle.',
          category: 'sight',
          durationMinutes: 120,
        ),
        PlanStop(
          time: '12:00',
          name: 'Mercado de Campo de Ourique',
          description: 'Lokalny targ z jedzeniem.',
          category: 'food',
          durationMinutes: 75,
          costPln: 60,
          transport: 'Tramwaj 28, 25 min',
          hiddenGem: true,
        ),
        PlanStop(
          time: '15:00',
          name: 'Oceanário',
          description: 'Jedno z największych oceanariów w Europie.',
          category: 'museum',
          durationMinutes: 120,
          costPln: 108,
          openingHours: '10:00–19:00',
          transport: 'Metro, 30 min',
        ),
      ],
    ),
  ],
);
