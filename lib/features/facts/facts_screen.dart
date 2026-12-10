import 'package:flutter/material.dart';

import '../../data/countries.dart';
import '../../data/country_visits_repository.dart';
import '../../data/facts.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';

/// Kraje do losowania, gdy ktoś nie ma jeszcze nic na mapie.
const popularFactCountries = [
  'PT', 'JP', 'IT', 'ES', 'GR', 'FR', 'HR', 'IS', 'MA', 'TH', 'MX', 'PE', 'NO', 'VN', 'NZ', 'GE', 'TR', 'EG', //
  'IE', 'GB', 'CZ', 'AT', 'CH', 'NL', 'US', 'CA', 'AR', 'ZA', 'ID', 'KR', 'IN', 'AU', 'PL', 'DE',
];

/// Flaga z kodu ISO (znaki regionalne Unicode).
String flagEmoji(String iso) => String.fromCharCodes(iso.toUpperCase().codeUnits.map((c) => 0x1F1E6 + c - 65));

/// Numer dnia w roku (1-366), żeby „ciekawostka dnia” zmieniała się codziennie.
int dayOfYear(DateTime d) => d.difference(DateTime(d.year)).inDays + 1;

/// Zakładka „Czy wiesz, że…”: ciekawostki o krajach z mapy (najpierw planowane, potem odwiedzone).
class FactsScreen extends StatefulWidget {
  const FactsScreen({
    super.key,
    required this.repository,
    required this.visits,
    this.countriesLoader = loadCountries,
    this.clock = DateTime.now,
  });

  final FactsRepository repository;
  final CountryVisitsRepository visits;
  final Future<List<Country>> Function() countriesLoader;
  final DateTime Function() clock;

  @override
  State<FactsScreen> createState() => _FactsScreenState();
}

class _FactsScreenState extends State<FactsScreen> {
  List<Country>? _countries;
  Map<String, VisitStatus> _visits = const {};
  String? _iso;
  List<CountryFact>? _facts;
  FactsFailure? _failure;
  bool _loading = false;
  int _shuffles = 0;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final results = await Future.wait([widget.countriesLoader(), widget.visits.load()]);
      if (!mounted) return;
      setState(() {
        _countries = results[0] as List<Country>;
        _visits = results[1] as Map<String, VisitStatus>;
      });
      _show(_suggested().isEmpty ? null : _suggested()[dayOfYear(widget.clock()) % _suggested().length]);
    } catch (_) {
      if (mounted) setState(() => _failure = FactsFailure.other);
    }
  }

  /// Planowane, potem odwiedzone; gdy pusto, popularne kierunki.
  List<String> _suggested() {
    final known = {for (final c in _countries ?? const <Country>[]) c.iso};
    final planned = [
      for (final e in _visits.entries)
        if (e.value == VisitStatus.planned) e.key,
    ];
    final visited = [
      for (final e in _visits.entries)
        if (e.value == VisitStatus.visited) e.key,
    ];
    final list = [...planned, ...visited].where(known.contains).toList();
    return list.isNotEmpty ? list : popularFactCountries.where(known.contains).toList();
  }

  Country? _country(String? iso) => _countries?.where((c) => c.iso == iso).firstOrNull;

  String _lang() => Localizations.localeOf(context).languageCode;

  Future<void> _show(String? iso) async {
    if (iso == null) return;
    final country = _country(iso);
    if (country == null) return;
    setState(() {
      _iso = iso;
      _loading = true;
      _failure = null;
    });
    try {
      final facts = await widget.repository.facts(iso, countryName: country.nameIn(_lang()), language: _lang());
      if (!mounted || _iso != iso) return;
      setState(() => _facts = facts);
    } on FactsException catch (e) {
      if (mounted && _iso == iso) setState(() => _failure = e.failure);
    } catch (_) {
      if (mounted && _iso == iso) setState(() => _failure = FactsFailure.other);
    } finally {
      if (mounted && _iso == iso) setState(() => _loading = false);
    }
  }

  void _shuffle() {
    final pool = [
      ...{..._suggested(), ...popularFactCountries},
    ].where((c) => _country(c) != null && c != _iso).toList();
    if (pool.isEmpty) return;
    _shuffles++;
    _show(pool[(dayOfYear(widget.clock()) * 7 + _shuffles * 13) % pool.length]);
  }

  Future<void> _pick() async {
    final countries = _countries;
    if (countries == null) return;
    final iso = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CountryPickerSheet(countries: countries, language: _lang()),
    );
    if (iso != null) _show(iso);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final country = _country(_iso);
    final suggested = _countries == null ? const <String>[] : _suggested().take(8).toList();
    return ListView(
      key: const Key('facts-list'),
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.l, AppSpacing.m, AppSpacing.xl),
      children: [
        Text(l.factsTitle, style: t.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(l.factsSubtitle, style: t.bodyMedium),
        const SizedBox(height: AppSpacing.m),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                key: const Key('facts-country'),
                onPressed: _countries == null ? null : _pick,
                style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
                child: Row(
                  children: [
                    if (country != null) Text('${flagEmoji(country.iso)}  ', style: const TextStyle(fontSize: 20)),
                    Expanded(
                      child: Text(country?.nameIn(_lang()) ?? l.factsPickCountry, overflow: TextOverflow.ellipsis),
                    ),
                    const Icon(Icons.expand_more),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s),
            IconButton.filledTonal(
              key: const Key('facts-shuffle'),
              tooltip: l.factsShuffle,
              onPressed: _countries == null ? null : _shuffle,
              icon: const Icon(Icons.shuffle),
            ),
          ],
        ),
        if (suggested.length > 1) ...[
          const SizedBox(height: AppSpacing.s),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              for (final iso in suggested)
                ChoiceChip(
                  key: Key('facts-chip-$iso'),
                  label: Text('${flagEmoji(iso)} ${_country(iso)?.nameIn(_lang()) ?? iso}'),
                  selected: iso == _iso,
                  onSelected: (_) => _show(iso),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.m),
        ..._content(l, t),
      ],
    );
  }

  List<Widget> _content(L l, TextTheme t) {
    if (_loading || (_countries == null && _failure == null)) {
      return const [
        Padding(
          padding: EdgeInsets.all(AppSpacing.xl),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_failure case final f?) {
      final text = switch (f) {
        FactsFailure.dailyLimit => l.factsDailyLimit,
        FactsFailure.notConfigured => l.factsNotAvailable,
        FactsFailure.busy => l.factsBusy,
        FactsFailure.other => l.factsLoadError,
      };
      return [
        Text(text, style: t.bodyMedium, key: const Key('facts-error')),
        if (f == FactsFailure.busy || f == FactsFailure.other)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => _iso == null ? _init() : _show(_iso), child: Text(l.retry)),
          ),
      ];
    }
    final facts = _facts;
    if (facts == null || facts.isEmpty) return const [];
    // Ciekawostka dnia zmienia się codziennie, reszta pod spodem.
    final featured = facts[dayOfYear(widget.clock()) % facts.length];
    return [
      _FeaturedFact(fact: featured, label: l.factsOfTheDay),
      if (facts.length > 1) ...[
        const SizedBox(height: AppSpacing.l),
        Text(l.factsMore, style: t.titleMedium),
        const SizedBox(height: AppSpacing.s),
        for (final f in facts)
          if (!identical(f, featured)) _FactCard(fact: f),
      ],
      const SizedBox(height: AppSpacing.m),
      Text(l.factsAiNote, style: t.bodySmall),
    ];
  }
}

IconData factIcon(FactCategory c) => switch (c) {
  FactCategory.history => Icons.account_balance_outlined,
  FactCategory.food => Icons.restaurant_outlined,
  FactCategory.nature => Icons.park_outlined,
  FactCategory.culture => Icons.theater_comedy_outlined,
  FactCategory.curious => Icons.lightbulb_outline,
};

class _FeaturedFact extends StatelessWidget {
  const _FeaturedFact({required this.fact, required this.label});

  final CountryFact fact;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Container(
      key: const Key('facts-featured'),
      padding: const EdgeInsets.all(AppSpacing.l),
      decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(factIcon(fact.category), color: scheme.onPrimary, size: 20),
              const SizedBox(width: AppSpacing.s),
              Text(label, style: t.labelLarge?.copyWith(color: scheme.onPrimary)),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          Text(fact.title, style: t.headlineSmall?.copyWith(color: scheme.onPrimary)),
          const SizedBox(height: AppSpacing.s),
          Text(fact.text, style: t.bodyLarge?.copyWith(color: scheme.onPrimary)),
        ],
      ),
    );
  }
}

class _FactCard extends StatelessWidget {
  const _FactCard({required this.fact});

  final CountryFact fact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(factIcon(fact.category), color: scheme.secondary),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(fact.title, style: t.titleSmall),
                  const SizedBox(height: AppSpacing.xs),
                  Text(fact.text, style: t.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lista krajów z wyszukiwarką; zwraca kod ISO wybranego.
class CountryPickerSheet extends StatefulWidget {
  const CountryPickerSheet({super.key, required this.countries, required this.language});

  final List<Country> countries;
  final String language;

  @override
  State<CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final q = _query.trim().toLowerCase();
    final list = [
      for (final c in widget.countries)
        if (q.isEmpty || c.nameIn(widget.language).toLowerCase().contains(q) || c.iso.toLowerCase() == q) c,
    ]..sort((a, b) => a.nameIn(widget.language).compareTo(b.nameIn(widget.language)));
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
            child: TextField(
              key: const Key('facts-search'),
              autofocus: false,
              decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l.factsSearch),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          const SizedBox(height: AppSpacing.s),
          Expanded(
            child: ListView.builder(
              itemCount: list.length,
              itemBuilder: (_, i) => ListTile(
                leading: Text(flagEmoji(list[i].iso), style: const TextStyle(fontSize: 24)),
                title: Text(list[i].nameIn(widget.language)),
                onTap: () => Navigator.pop(context, list[i].iso),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
