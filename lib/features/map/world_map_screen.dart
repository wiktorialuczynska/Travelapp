import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/countries.dart';
import '../../data/country_visits_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import 'globe_map.dart';

/// Mapa świata: kraje odwiedzone i planowane, licznik i % świata.
class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({
    super.key,
    required this.repository,
    this.countriesLoader = loadCountries,
    this.autoRotate = true,
  });

  final CountryVisitsRepository repository;
  final Future<List<Country>> Function() countriesLoader;

  /// Powolny obrót globusa po otwarciu (w testach wyłączony).
  final bool autoRotate;

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  List<Country>? _countries;
  Map<String, VisitStatus> _visits = {};
  String? _error;
  MapMode _mode = MapMode.globe;
  MapLook _look = MapLook.classic;

  static const _modeKey = 'map_mode', _lookKey = 'map_look';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    _loadPrefs();
    try {
      final results = await Future.wait([widget.countriesLoader(), widget.repository.load()]);
      if (!mounted) return;
      setState(() {
        _countries = results[0] as List<Country>;
        _visits = results[1] as Map<String, VisitStatus>;
      });
    } catch (_) {
      if (mounted) setState(() => _error = L.of(context).mapLoadError);
    }
  }

  /// Zapamiętany widok (globus/mapa) i wygląd (zwykły/zdrapka) na tym urządzeniu.
  Future<void> _loadPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _mode = prefs.getString(_modeKey) == MapMode.flat.name ? MapMode.flat : MapMode.globe;
        _look = prefs.getString(_lookKey) == MapLook.scratch.name ? MapLook.scratch : MapLook.classic;
      });
    } catch (_) {
      // Bez zapisanych ustawień zostaje globus w zwykłym wyglądzie.
    }
  }

  Future<void> _savePref(String key, String value) async {
    try {
      await (await SharedPreferences.getInstance()).setString(key, value);
    } catch (_) {}
  }

  Future<void> _setStatus(Country c, VisitStatus? status) async {
    final before = _visits[c.iso];
    setState(() => status == null ? _visits.remove(c.iso) : _visits[c.iso] = status);
    try {
      await widget.repository.set(c.iso, status);
    } catch (_) {
      if (!mounted) return;
      setState(() => before == null ? _visits.remove(c.iso) : _visits[c.iso] = before);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).errSave)));
    }
  }

  Future<void> _openCountry(Country c) async {
    final choice = await showModalBottomSheet<_Choice>(
      context: context,
      builder: (_) => _CountrySheet(country: c, status: _visits[c.iso]),
    );
    if (choice != null) await _setStatus(c, choice.status);
  }

  Future<void> _search() async {
    final c = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CountrySearch(countries: _countries!, visits: _visits),
    );
    if (c != null) await _openCountry(c);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final countries = _countries;
    if (countries == null) {
      return Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!));
    }
    final byIso = {for (final c in countries) c.iso: c};
    final visited = [
      for (final c in countries)
        if (_visits[c.iso] == VisitStatus.visited) c,
    ];
    final planned = [
      for (final c in countries)
        if (_visits[c.iso] == VisitStatus.planned) c,
    ];
    final unVisited = visited.where((c) => c.isUnMember).length;
    final share = (unVisited / worldCountryCount).clamp(0.0, 1.0);
    final unknown = _visits.keys.where((k) => !byIso.containsKey(k)).length;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text(L.of(context).mapMyMap, style: t.bodySmall),
        Text(L.of(context).mapVisitedTitle(visited.length + unknown), style: t.headlineMedium),
        const SizedBox(height: AppSpacing.m),
        Row(
          children: [
            Expanded(
              child: SegmentedButton<MapMode>(
                key: const Key('map-mode'),
                segments: [
                  ButtonSegment(value: MapMode.globe, label: Text(L.of(context).mapGlobe)),
                  ButtonSegment(value: MapMode.flat, label: Text(L.of(context).mapFlat)),
                ],
                selected: {_mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) {
                  setState(() => _mode = s.first);
                  _savePref(_modeKey, s.first.name);
                },
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            FilterChip(
              key: const Key('map-scratch'),
              label: Text(L.of(context).mapScratch),
              selected: _look == MapLook.scratch,
              onSelected: (on) {
                final look = on ? MapLook.scratch : MapLook.classic;
                setState(() => _look = look);
                _savePref(_lookKey, look.name);
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        Card(
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, box) => SizedBox(
              height: (box.maxWidth * 0.95).clamp(280.0, 520.0),
              child: GlobeMap(
                countries: countries,
                visits: _visits,
                mode: _mode,
                look: _look,
                autoRotate: widget.autoRotate,
                onCountryTap: _openCountry,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        Text(L.of(context).mapHint, style: t.bodySmall),
        const SizedBox(height: AppSpacing.m),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(formatPercent(share, L.of(context).localeName), style: t.displaySmall),
            const SizedBox(width: AppSpacing.s),
            Expanded(child: Text(L.of(context).mapWorldShare(unVisited, worldCountryCount), style: t.bodySmall)),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: LinearProgressIndicator(
            value: share,
            minHeight: 8,
            color: AppColors.primary,
            backgroundColor: AppColors.line,
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        Wrap(
          spacing: AppSpacing.m,
          children: [
            _Legend(color: AppColors.primary, label: L.of(context).mapVisited),
            _Legend(color: AppColors.accent, label: L.of(context).mapPlanned),
            _Legend(color: AppColors.unvisited, label: L.of(context).mapNotYet),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        OutlinedButton.icon(onPressed: _search, icon: const Icon(Icons.search), label: Text(L.of(context).mapFind)),
        if (planned.isNotEmpty) ..._group(t, L.of(context).mapPlannedCount(planned.length), planned),
        if (visited.isNotEmpty) ..._group(t, L.of(context).mapVisitedCount(visited.length), visited),
      ],
    );
  }

  List<Widget> _group(TextTheme t, String title, List<Country> list) => [
    const SizedBox(height: AppSpacing.l),
    Text(title, style: t.titleSmall),
    const SizedBox(height: AppSpacing.s),
    Wrap(
      spacing: AppSpacing.s,
      runSpacing: AppSpacing.s,
      children: [
        for (final c in list)
          ActionChip(label: Text(c.nameIn(L.of(context).localeName)), onPressed: () => _openCountry(c)),
      ],
    ),
  ];
}

/// 0.1179 → „11,8%”.
String formatPercent(double v, [String locale = 'pl']) {
  final s = (v * 100).toStringAsFixed(1);
  return '${locale.startsWith('en') ? s : s.replaceAll('.', ',')}%';
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: AppSpacing.xs),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class _Choice {
  const _Choice(this.status);
  final VisitStatus? status;
}

class _CountrySheet extends StatelessWidget {
  const _CountrySheet({required this.country, required this.status});
  final Country country;
  final VisitStatus? status;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(country.nameIn(L.of(context).localeName), style: t.titleLarge),
            const SizedBox(height: AppSpacing.m),
            FilledButton(
              onPressed: status == VisitStatus.visited
                  ? null
                  : () => Navigator.pop(context, const _Choice(VisitStatus.visited)),
              child: Text(L.of(context).mapBeenHere),
            ),
            const SizedBox(height: AppSpacing.s),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.accent, foregroundColor: AppColors.onAccent),
              onPressed: status == VisitStatus.planned
                  ? null
                  : () => Navigator.pop(context, const _Choice(VisitStatus.planned)),
              child: Text(L.of(context).mapPlanned),
            ),
            if (status != null)
              TextButton(
                onPressed: () => Navigator.pop(context, const _Choice(null)),
                child: Text(L.of(context).mapRemove),
              ),
          ],
        ),
      ),
    );
  }
}

class _CountrySearch extends StatefulWidget {
  const _CountrySearch({required this.countries, required this.visits});
  final List<Country> countries;
  final Map<String, VisitStatus> visits;

  @override
  State<_CountrySearch> createState() => _CountrySearchState();
}

class _CountrySearchState extends State<_CountrySearch> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final q = _q.trim().toLowerCase();
    final lang = L.of(context).localeName;
    final list = widget.countries.where((c) => q.isEmpty || c.nameIn(lang).toLowerCase().contains(q)).toList()
      ..sort((a, b) => a.nameIn(lang).compareTo(b.nameIn(lang)));
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.m),
              child: TextField(
                key: const Key('country-search'),
                autofocus: true,
                decoration: InputDecoration(hintText: L.of(context).mapSearch, prefixIcon: const Icon(Icons.search)),
                onChanged: (v) => setState(() => _q = v),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) {
                  final c = list[i];
                  final s = widget.visits[c.iso];
                  return ListTile(
                    title: Text(c.nameIn(lang)),
                    trailing: s == null
                        ? null
                        : Text(
                            s == VisitStatus.visited ? L.of(context).mapVisitedShort : L.of(context).mapPlannedShort,
                          ),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
