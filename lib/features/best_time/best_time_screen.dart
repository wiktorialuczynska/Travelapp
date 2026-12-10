import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/best_time.dart';
import '../../data/travel.dart';
import '../../data/weather.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../travel/travel_search_screen.dart';

/// Miejsce do oceny (z wyszukiwarki albo z listy pogody).
class BestTimePlace {
  const BestTimePlace({required this.name, required this.lat, required this.lon, this.country = ''});

  final String name;
  final String country;
  final double lat;
  final double lon;
}

class _Data {
  const _Data(this.climate, this.notes, this.aiError);

  final List<ClimateMonth> climate;
  final SeasonNotes? notes;

  /// Kod błędu ocen AI (limit, off, busy, other); wtedy liczymy tylko pogodę.
  final String? aiError;
}

/// „Kiedy najlepiej jechać?”: pogoda z wieloletnich średnich + tłumy, ceny i atrakcje (szacunki AI),
/// miesiąc po miesiącu, z podpowiedzią najlepszych miesięcy.
class BestTimeScreen extends StatefulWidget {
  const BestTimeScreen({
    super.key,
    required this.repository,
    required this.weather,
    required this.places,
    this.initial,
  });

  final BestTimeRepository repository;
  final WeatherRepository weather;

  /// Wyszukiwarka miast (ta sama co w „Lotach i przejazdach”).
  final TravelRepository places;
  final BestTimePlace? initial;

  @override
  State<BestTimeScreen> createState() => _BestTimeScreenState();
}

class _BestTimeScreenState extends State<BestTimeScreen> {
  late BestTimePlace? _place = widget.initial;
  BestTimePrefs _prefs = const BestTimePrefs();
  Future<_Data>? _data;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language != _language) {
      _language = language;
      _load();
    }
  }

  void _load() {
    final p = _place;
    _data = p == null ? null : (_fetch(p, _language ?? 'pl')..ignore());
  }

  Future<_Data> _fetch(BestTimePlace p, String language) async {
    final notes = widget.repository
        .season(place: p.name, country: p.country, lat: p.lat, lon: p.lon, language: language)
        .then<(SeasonNotes?, String?)>(
          (n) => (n, null),
          onError: (Object e) => (null, e is BestTimeException ? e.code : 'other'),
        );
    final climate = await widget.weather.climate(p.lat, p.lon);
    final (season, error) = await notes;
    return _Data(climate, season, error);
  }

  Future<void> _pick() async {
    final l = L.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final place = await showModalBottomSheet<TravelPlace>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PlacePickerSheet(repository: widget.places),
    );
    if (place == null || !mounted) return;
    final lat = place.lat, lon = place.lon;
    if (lat == null || lon == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.wxNoCoords)));
      return;
    }
    setState(() {
      _place = BestTimePlace(name: place.cityName, country: place.country, lat: lat, lon: lon);
      _load();
    });
  }

  void _retry() => setState(_load);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final place = _place;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.l, AppSpacing.m, AppSpacing.xl),
      children: [
        Text(l.bestTitle, style: t.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        if (place == null) ...[
          Text(l.bestIntro, style: t.bodyMedium),
          const SizedBox(height: AppSpacing.m),
          FilledButton.icon(
            key: const Key('best-pick'),
            onPressed: _pick,
            icon: const Icon(Icons.search),
            label: Text(l.bestPick),
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, key: const Key('best-place'), style: t.titleLarge),
                    if (place.country.isNotEmpty) Text(place.country, style: t.bodySmall),
                  ],
                ),
              ),
              TextButton.icon(
                key: const Key('best-pick'),
                onPressed: _pick,
                icon: const Icon(Icons.edit_location_alt_outlined),
                label: Text(l.bestChange),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              FilterChip(
                key: const Key('best-warm'),
                label: Text(l.bestPrefWarm),
                selected: _prefs.warm,
                onSelected: (v) => setState(() => _prefs = _prefs.copyWith(warm: v)),
              ),
              FilterChip(
                key: const Key('best-crowds'),
                label: Text(l.bestPrefCrowds),
                selected: _prefs.avoidCrowds,
                onSelected: (v) => setState(() => _prefs = _prefs.copyWith(avoidCrowds: v)),
              ),
              FilterChip(
                key: const Key('best-budget'),
                label: Text(l.bestPrefBudget),
                selected: _prefs.budget,
                onSelected: (v) => setState(() => _prefs = _prefs.copyWith(budget: v)),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          FutureBuilder<_Data>(
            key: ValueKey(_data),
            future: _data,
            builder: (context, snap) {
              if (snap.hasError) {
                return Row(
                  children: [
                    Expanded(child: Text(l.wxError)),
                    TextButton(onPressed: _retry, child: Text(l.retry)),
                  ],
                );
              }
              final data = snap.data;
              if (data == null) {
                return const Padding(
                  padding: EdgeInsets.all(AppSpacing.xl),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return _Results(data: data, prefs: _prefs);
            },
          ),
        ],
        const SizedBox(height: AppSpacing.m),
        Text(l.bestSources, style: t.bodySmall),
      ],
    );
  }
}

String _monthName(String locale, int month) {
  final name = DateFormat.LLLL(locale).format(DateTime(2026, month));
  return name.isEmpty ? name : name[0].toUpperCase() + name.substring(1);
}

class _Results extends StatelessWidget {
  const _Results({required this.data, required this.prefs});

  final _Data data;
  final BestTimePrefs prefs;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final scores = scoreMonths(data.climate, data.notes, prefs);
    final best = bestMonths(scores);
    final notes = data.notes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          key: const Key('best-top'),
          color: scheme.primaryContainer,
          margin: const EdgeInsets.only(bottom: AppSpacing.s),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.event_available, color: scheme.onPrimaryContainer),
                    const SizedBox(width: AppSpacing.s),
                    Expanded(
                      child: Text(
                        l.bestTop(best.map((m) => _monthName(locale, m).toLowerCase()).join(', ')),
                        style: t.titleMedium?.copyWith(color: scheme.onPrimaryContainer),
                      ),
                    ),
                  ],
                ),
                if (notes != null && notes.summary.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(notes.summary, style: t.bodyMedium?.copyWith(color: scheme.onPrimaryContainer)),
                ],
              ],
            ),
          ),
        ),
        if (data.aiError != null)
          Padding(
            key: const Key('best-no-ai'),
            padding: const EdgeInsets.only(bottom: AppSpacing.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.s),
                Expanded(child: Text(data.aiError == 'limit' ? l.bestLimit : l.bestNoAi, style: t.bodySmall)),
              ],
            ),
          ),
        for (final s in scores)
          _MonthTile(key: Key('best-month-${s.month}'), score: s, rank: best.indexOf(s.month), locale: locale),
      ],
    );
  }
}

class _MonthTile extends StatelessWidget {
  const _MonthTile({super.key, required this.score, required this.rank, required this.locale});

  final MonthScore score;

  /// Miejsce wśród najlepszych (0–2) albo -1.
  final int rank;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final top = rank >= 0;
    final c = score.climate;
    final s = score.season;
    final number = NumberFormat('0.0', locale).format(score.total);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: top ? BorderSide(color: scheme.secondary, width: 2) : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.s, AppSpacing.m, AppSpacing.s + 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(width: 108, child: Text(_monthName(locale, score.month), style: t.titleSmall)),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    child: LinearProgressIndicator(
                      value: score.total / 10,
                      minHeight: 8,
                      color: top ? scheme.secondary : scheme.primary,
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.1),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s),
                SizedBox(
                  width: 34,
                  child: Text(number, textAlign: TextAlign.end, style: t.titleSmall),
                ),
                const SizedBox(width: AppSpacing.xs),
                // Miejsce na gwiazdkę zawsze, żeby paski miały tę samą długość.
                Icon(Icons.star, size: 18, color: top ? scheme.secondary : Colors.transparent),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.m,
              runSpacing: 2,
              children: [
                if (c != null && c.tmax != null && c.tmin != null)
                  _Fact(icon: Icons.thermostat, text: l.bestWeather(c.tmax!.round(), c.tmin!.round(), c.precip ?? 0)),
                if (s != null) ...[
                  _Fact(icon: Icons.groups_outlined, text: [l.bestCrowds1, l.bestCrowds2, l.bestCrowds3][s.crowds - 1]),
                  _Fact(
                    icon: Icons.payments_outlined,
                    text: [l.bestPrices1, l.bestPrices2, l.bestPrices3][s.prices - 1],
                  ),
                  _Fact(
                    icon: Icons.celebration_outlined,
                    text: [l.bestAttr1, l.bestAttr2, l.bestAttr3][s.attractions - 1],
                  ),
                ],
              ],
            ),
            if (s != null && s.note.isNotEmpty) ...[const SizedBox(height: 2), Text(s.note, style: t.bodySmall)],
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(text, style: t.bodySmall),
      ],
    );
  }
}
