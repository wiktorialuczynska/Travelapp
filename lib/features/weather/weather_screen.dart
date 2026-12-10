import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/travel.dart';
import '../../data/weather.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../travel/travel_search_screen.dart';

IconData skyIcon(Sky s) => switch (s) {
  Sky.clear => Icons.wb_sunny_outlined,
  Sky.partly => Icons.filter_drama_outlined,
  Sky.cloudy => Icons.cloud_outlined,
  Sky.rain => Icons.water_drop_outlined,
  Sky.sleet => Icons.cloudy_snowing,
  Sky.snow => Icons.ac_unit,
  Sky.fog => Icons.foggy,
  Sky.storm => Icons.thunderstorm_outlined,
};

String skyLabel(L l, Sky s) => switch (s) {
  Sky.clear => l.wxSkyClear,
  Sky.partly => l.wxSkyPartly,
  Sky.cloudy => l.wxSkyCloudy,
  Sky.rain => l.wxSkyRain,
  Sky.sleet => l.wxSkySleet,
  Sky.snow => l.wxSkySnow,
  Sky.fog => l.wxSkyFog,
  Sky.storm => l.wxSkyStorm,
};

/// „Pogoda”: miejsca, w których będę, z prognozą na najbliższe dni albo średnimi dla miesiąca pobytu.
class WeatherScreen extends StatefulWidget {
  const WeatherScreen({
    super.key,
    required this.repository,
    required this.places,
    this.clock = DateTime.now,
    this.onBestTime,
  });

  final WeatherRepository repository;

  /// Wyszukiwarka miast (ta sama co w „Lotach i przejazdach”).
  final TravelRepository places;
  final DateTime Function() clock;

  /// „Kiedy najlepiej jechać?” dla miejsca; null = bez tego przycisku.
  final void Function(WeatherPlace place)? onBestTime;

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<List<WeatherPlace>> _places = widget.repository.places();

  void _reload() => setState(() {
    _places = widget.repository.places();
  });

  DateTime _today() {
    final n = widget.clock();
    return DateTime(n.year, n.month, n.day);
  }

  Future<DateTimeRange?> _pickDates(DateTimeRange? initial) {
    final today = _today();
    return showDateRangePicker(
      context: context,
      firstDate: today.subtract(const Duration(days: 30)),
      lastDate: today.add(const Duration(days: 730)),
      initialDateRange: initial,
      helpText: L.of(context).wxDatesHelp,
    );
  }

  Future<void> _add() async {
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
    final dates = await _pickDates(null);
    try {
      await widget.repository.addPlace(
        name: place.cityName,
        country: place.country,
        lat: lat,
        lon: lon,
        start: dates?.start,
        end: dates?.end,
      );
    } on WeatherException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.code == 'limit' ? l.wxLimit : l.wxError)));
      return;
    }
    _reload();
  }

  Future<void> _options(WeatherPlace p) async {
    final l = L.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('weather-dates'),
              leading: const Icon(Icons.date_range),
              title: Text(l.wxChangeDates),
              onTap: () => Navigator.pop(context, 'dates'),
            ),
            ListTile(
              key: const Key('weather-remove'),
              leading: const Icon(Icons.delete_outline),
              title: Text(l.wxRemove),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'dates':
        final start = p.start, end = p.end;
        final dates = await _pickDates(start != null && end != null ? DateTimeRange(start: start, end: end) : null);
        if (dates == null) return;
        await widget.repository.setDates(p.id, dates.start, dates.end);
        _reload();
      case 'remove':
        await widget.repository.removePlace(p.id);
        _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    return FutureBuilder<List<WeatherPlace>>(
      future: _places,
      builder: (context, snap) {
        final places = snap.data;
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.l, AppSpacing.m, AppSpacing.xl),
          children: [
            Text(l.navWeather, style: t.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(l.wxIntro, style: t.bodyMedium),
            const SizedBox(height: AppSpacing.m),
            if (snap.hasError)
              Column(
                children: [
                  Text(l.wxError),
                  TextButton(onPressed: _reload, child: Text(l.retry)),
                ],
              )
            else if (places == null)
              const Center(
                child: Padding(padding: EdgeInsets.all(AppSpacing.xl), child: CircularProgressIndicator()),
              )
            else ...[
              if (places.isEmpty) Text(l.wxEmpty, key: const Key('weather-empty')),
              for (final p in places)
                _PlaceCard(
                  key: ValueKey('weather-${p.id}'),
                  place: p,
                  repository: widget.repository,
                  today: _today(),
                  onOptions: () => _options(p),
                  onBestTime: widget.onBestTime == null ? null : () => widget.onBestTime!(p),
                ),
              const SizedBox(height: AppSpacing.s),
              OutlinedButton.icon(
                key: const Key('weather-add'),
                onPressed: _add,
                icon: const Icon(Icons.add_location_alt_outlined),
                label: Text(l.wxAdd),
              ),
              const SizedBox(height: AppSpacing.m),
              Text(l.wxSources, style: t.bodySmall),
            ],
          ],
        );
      },
    );
  }
}

class _PlaceCard extends StatefulWidget {
  const _PlaceCard({
    super.key,
    required this.place,
    required this.repository,
    required this.today,
    required this.onOptions,
    this.onBestTime,
  });

  final WeatherPlace place;
  final WeatherRepository repository;
  final DateTime today;
  final VoidCallback onOptions;
  final VoidCallback? onBestTime;

  @override
  State<_PlaceCard> createState() => _PlaceCardState();
}

enum _Show { forecast, climate, over }

class _PlaceCardState extends State<_PlaceCard> {
  late _Show _show;
  Future<List<ForecastDay>>? _forecast;
  Future<List<ClimateMonth>>? _climate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_PlaceCard old) {
    super.didUpdateWidget(old);
    if (old.place.start != widget.place.start || old.place.end != widget.place.end) _load();
  }

  void _load() {
    final p = widget.place;
    final lastForecastDay = widget.today.add(const Duration(days: forecastDays - 1));
    if (p.end != null && p.end!.isBefore(widget.today)) {
      _show = _Show.over;
    } else if (p.start == null || !p.start!.isAfter(lastForecastDay)) {
      _show = _Show.forecast;
      _forecast = widget.repository.forecast(p.lat, p.lon)..ignore();
    } else {
      _show = _Show.climate;
      _climate = widget.repository.climate(p.lat, p.lon)..ignore();
    }
  }

  void _retry() => setState(_load);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final p = widget.place;
    final locale = Localizations.localeOf(context).toString();
    final range = DateFormat.MMMd(locale);
    final dates = p.start == null
        ? l.wxNoDates
        : (p.end == null || p.end == p.start)
        ? range.format(p.start!)
        : '${range.format(p.start!)} – ${range.format(p.end!)}';
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.s, AppSpacing.xs, AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.name, style: t.titleMedium),
                      Text([if (p.country.isNotEmpty) p.country, dates].join(' · '), style: t.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  key: Key('weather-options-${p.id}'),
                  tooltip: l.wxOptions,
                  onPressed: widget.onOptions,
                  icon: const Icon(Icons.more_vert),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.s),
              child: switch (_show) {
                _Show.over => Text(l.wxTripOver, style: t.bodyMedium),
                _Show.forecast => FutureBuilder<List<ForecastDay>>(
                  future: _forecast,
                  builder: (context, snap) =>
                      _loaded(snap, (days) => _ForecastStrip(days: days, place: p, today: widget.today)),
                ),
                _Show.climate => FutureBuilder<List<ClimateMonth>>(
                  future: _climate,
                  builder: (context, snap) => _loaded(snap, (months) => _ClimateNote(months: months, place: p)),
                ),
              },
            ),
            if (widget.onBestTime case final onBestTime?)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: Key('weather-best-${p.id}'),
                  onPressed: onBestTime,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(l.bestTitle),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _loaded<T>(AsyncSnapshot<T> snap, Widget Function(T data) build) {
    if (snap.hasError) {
      return Row(
        children: [
          Expanded(child: Text(L.of(context).wxError)),
          TextButton(onPressed: _retry, child: Text(L.of(context).retry)),
        ],
      );
    }
    if (!snap.hasData) {
      return const SizedBox(height: 72, child: Center(child: CircularProgressIndicator()));
    }
    return build(snap.data as T);
  }
}

class _ForecastStrip extends StatelessWidget {
  const _ForecastStrip({required this.days, required this.place, required this.today});

  final List<ForecastDay> days;
  final WeatherPlace place;
  final DateTime today;

  bool _during(DateTime d) {
    final s = place.start, e = place.end ?? place.start;
    if (s == null || e == null) return false;
    return !d.isBefore(s) && !d.isAfter(e);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final weekday = DateFormat.E(Localizations.localeOf(context).toString());
    return SizedBox(
      height: 128,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, i) {
          final d = days[i];
          final during = _during(d.date);
          return Semantics(
            label: '${weekday.format(d.date)}, ${skyLabel(l, d.sky)}, ${d.tmax}° / ${d.tmin}°',
            excludeSemantics: true,
            child: Container(
              key: Key('day-${d.date.day}'),
              width: 60,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              decoration: BoxDecoration(
                color: during ? scheme.primaryContainer : null,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  Text(d.date == today ? l.wxToday : weekday.format(d.date), style: t.labelMedium),
                  const SizedBox(height: 2),
                  Icon(skyIcon(d.sky), color: scheme.onSurface),
                  const SizedBox(height: 2),
                  Text('${d.tmax}°', style: t.titleSmall),
                  Text('${d.tmin}°', style: t.bodySmall),
                  if (d.precip >= 0.5)
                    Text('${d.precip.round()} mm', style: t.labelSmall?.copyWith(color: scheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ClimateNote extends StatelessWidget {
  const _ClimateNote({required this.months, required this.place});

  final List<ClimateMonth> months;
  final WeatherPlace place;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toString();
    final start = place.start!;
    final m = months.where((c) => c.month == start.month).firstOrNull;
    final appears = start.subtract(const Duration(days: forecastDays - 1));
    final monthName = DateFormat.LLLL(locale).format(start);
    final cap = monthName.isEmpty ? monthName : monthName[0].toUpperCase() + monthName.substring(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (m != null && m.tmax != null && m.tmin != null)
          Text(
            l.wxClimate(cap, m.tmax!.round(), m.tmin!.round(), m.precip ?? 0),
            key: const Key('weather-climate'),
            style: t.bodyMedium,
          ),
        const SizedBox(height: 2),
        Text(l.wxForecastFrom(DateFormat.MMMd(locale).format(appears)), style: t.bodySmall),
      ],
    );
  }
}
