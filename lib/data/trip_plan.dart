/// Plan podróży z planera AI. Kształt zgodny ze schematem w supabase/functions/plan-trip/planner.ts.
class TripPlan {
  const TripPlan({
    required this.title,
    required this.summary,
    required this.days,
    required this.totalCostPln,
    this.tips = const [],
  });

  final String title;
  final String summary;
  final List<PlanDay> days;
  final num totalCostPln;
  final List<String> tips;

  factory TripPlan.fromJson(Map<String, dynamic> j) => TripPlan(
    title: j['title'] as String? ?? '',
    summary: j['summary'] as String? ?? '',
    days: [for (final d in (j['days'] as List? ?? const [])) PlanDay.fromJson(d as Map<String, dynamic>)],
    totalCostPln: j['totalCostPln'] as num? ?? 0,
    tips: [...(j['tips'] as List? ?? const []).cast<String>()],
  );
}

class PlanDay {
  const PlanDay({required this.day, required this.theme, required this.stops});

  final int day;
  final String theme;
  final List<PlanStop> stops;

  factory PlanDay.fromJson(Map<String, dynamic> j) => PlanDay(
    day: (j['day'] as num?)?.toInt() ?? 0,
    theme: j['theme'] as String? ?? '',
    stops: [for (final s in (j['stops'] as List? ?? const [])) PlanStop.fromJson(s as Map<String, dynamic>)],
  );
}

/// Jeden punkt dnia: miejsce, godzina, koszt, dojazd.
class PlanStop {
  const PlanStop({
    required this.time,
    required this.name,
    this.description = '',
    this.category = 'sight',
    this.durationMinutes = 60,
    this.costPln = 0,
    this.openingHours = '',
    this.transport = '',
    this.hiddenGem = false,
    this.funFact = '',
  });

  final String time;
  final String name;
  final String description;
  final String category;
  final int durationMinutes;
  final num costPln;
  final String openingHours;
  final String transport;
  final bool hiddenGem;
  final String funFact;

  factory PlanStop.fromJson(Map<String, dynamic> j) => PlanStop(
    time: j['time'] as String? ?? '',
    name: j['name'] as String? ?? '',
    description: j['description'] as String? ?? '',
    category: j['category'] as String? ?? 'sight',
    durationMinutes: (j['durationMinutes'] as num?)?.toInt() ?? 60,
    costPln: j['costPln'] as num? ?? 0,
    openingHours: j['openingHours'] as String? ?? '',
    transport: j['transport'] as String? ?? '',
    hiddenGem: j['hiddenGem'] as bool? ?? false,
    funFact: j['funFact'] as String? ?? '',
  );
}

/// Plan razem z numerem wersji (każde „popraw plan” to nowa wersja).
class PlanVersion {
  const PlanVersion({required this.planId, required this.version, required this.plan});

  final String planId;
  final int version;
  final TripPlan plan;
}

/// O co prosi użytkownik przy nowym planie.
class TripRequest {
  const TripRequest({required this.destination, required this.days, this.startDate, this.notes, this.language = 'pl'});

  final String destination;
  final int days;
  final DateTime? startDate;
  final String? notes;

  /// Język planu: „pl” albo „en”.
  final String language;

  Map<String, dynamic> toJson() => {
    'destination': destination.trim(),
    'days': days,
    if (startDate != null) 'startDate': startDate!.toIso8601String().substring(0, 10),
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
    'language': language,
  };
}
