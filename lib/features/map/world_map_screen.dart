import 'package:flutter/material.dart';

import '../../data/countries.dart';
import '../../data/country_visits_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';

/// Mapa świata: kraje odwiedzone i planowane, licznik i % świata.
class WorldMapScreen extends StatefulWidget {
  const WorldMapScreen({super.key, required this.repository, this.countriesLoader = loadCountries});

  final CountryVisitsRepository repository;
  final Future<List<Country>> Function() countriesLoader;

  @override
  State<WorldMapScreen> createState() => _WorldMapScreenState();
}

class _WorldMapScreenState extends State<WorldMapScreen> {
  List<Country>? _countries;
  Map<String, VisitStatus> _visits = {};
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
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
        Card(
          clipBehavior: Clip.antiAlias,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: ColoredBox(
              color: Theme.of(context).brightness == Brightness.dark ? AppColors.darkSurface : AppColors.ocean,
              child: AspectRatio(
                aspectRatio: mapAspectRatio,
                child: LayoutBuilder(
                  builder: (context, box) => InteractiveViewer(
                    maxScale: 12,
                    child: GestureDetector(
                      key: const Key('world-map'),
                      onTapUp: (d) {
                        final (lon, lat) = mapToLonLat(d.localPosition, Size(box.maxWidth, box.maxHeight));
                        final c = countryAt(countries, lon, lat);
                        if (c != null) _openCountry(c);
                      },
                      child: CustomPaint(
                        size: Size(box.maxWidth, box.maxHeight),
                        painter: WorldMapPainter(
                          countries: countries,
                          visits: _visits,
                          border: Theme.of(context).scaffoldBackgroundColor,
                        ),
                      ),
                    ),
                  ),
                ),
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

/// Pokazujemy świat od 84° N do 58° S (bez Antarktydy), w odwzorowaniu walcowym.
const mapNorth = 84.0, mapSouth = -58.0;
const mapAspectRatio = 360 / (mapNorth - mapSouth);

/// Punkt na mapie → długość i szerokość geograficzna.
(double, double) mapToLonLat(Offset p, Size size) =>
    (p.dx / size.width * 360 - 180, mapNorth - p.dy / size.height * (mapNorth - mapSouth));

/// „Papierowa” mapa: siatka, cień pod lądem i kraje w kolorach statusu.
class WorldMapPainter extends CustomPainter {
  WorldMapPainter({required this.countries, required this.visits, required this.border});

  final List<Country> countries;
  final Map<String, VisitStatus> visits;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = AppColors.mapGrid
      ..strokeWidth = 1;
    for (var k = 1; k < 6; k++) {
      final y = size.height * k / 6;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (var k = 1; k < 10; k++) {
      final x = size.width * k / 10;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }

    final sx = size.width / 360, sy = size.height / (mapNorth - mapSouth);
    void toMap() {
      canvas.scale(sx, sy);
      canvas.translate(0, -(90 - mapNorth));
    }

    // Cień: te same kształty przesunięte w prawo i w dół.
    canvas.save();
    canvas.translate(size.width * 0.003, size.height * 0.01);
    toMap();
    final shadow = Paint()..color = AppColors.mapShadow;
    for (final c in countries) {
      if (c.iso != 'AQ') canvas.drawPath(c.path, shadow);
    }
    canvas.restore();

    canvas.save();
    toMap();
    final fill = Paint()..style = PaintingStyle.fill;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0 / sx
      ..strokeJoin = StrokeJoin.round
      ..color = border;
    for (final c in countries) {
      if (c.iso == 'AQ') continue;
      fill.color = switch (visits[c.iso]) {
        VisitStatus.visited => AppColors.primary,
        VisitStatus.planned => AppColors.accent,
        null => AppColors.unvisited,
      };
      canvas.drawPath(c.path, fill);
      canvas.drawPath(c.path, stroke);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WorldMapPainter old) => old.visits != visits || old.countries != countries || old.border != border;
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
