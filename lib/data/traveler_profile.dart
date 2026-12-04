/// Styl podróżowania. Wartości zgodne z bazą (kolumna traveler_profiles.style).
enum TravelStyle {
  backpacker('backpacker', 'Backpacker'),
  comfort('comfort', 'Komfort'),
  luxury('luxury', 'Luksus');

  const TravelStyle(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static TravelStyle fromDb(String? v) =>
      TravelStyle.values.firstWhere((s) => s.dbValue == v, orElse: () => TravelStyle.comfort);
}

/// Preferencje podróżnika, z których korzysta planer.
class TravelerProfile {
  const TravelerProfile({
    this.interests = const {},
    this.birthYear,
    this.style = TravelStyle.comfort,
    this.tempo = 3,
    this.dailyBudget = 250,
  });

  final Set<String> interests;
  final int? birthYear;
  final TravelStyle style;

  /// 1 = bardzo spokojne … 5 = maraton.
  final int tempo;

  /// Budżet na dzień w złotych.
  final int dailyBudget;

  TravelerProfile copyWith({
    Set<String>? interests,
    int? birthYear,
    TravelStyle? style,
    int? tempo,
    int? dailyBudget,
  }) => TravelerProfile(
    interests: interests ?? this.interests,
    birthYear: birthYear ?? this.birthYear,
    style: style ?? this.style,
    tempo: tempo ?? this.tempo,
    dailyBudget: dailyBudget ?? this.dailyBudget,
  );

  factory TravelerProfile.fromRow(Map<String, dynamic> r) => TravelerProfile(
    interests: {...((r['interests'] as List?) ?? const []).cast<String>()},
    birthYear: r['birth_year'] as int?,
    style: TravelStyle.fromDb(r['style'] as String?),
    tempo: (r['tempo'] as int?) ?? 3,
    dailyBudget: (r['daily_budget'] as int?) ?? 250,
  );

  Map<String, dynamic> toRow() => {
    'interests': interests.toList()..sort(),
    'birth_year': birthYear,
    'style': style.dbValue,
    'tempo': tempo,
    'daily_budget': dailyBudget,
  };
}
