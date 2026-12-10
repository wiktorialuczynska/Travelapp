import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/travel.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';

typedef UrlOpener = Future<void> Function(Uri url);

Future<void> _openExternal(Uri url) async {
  await launchUrl(url, mode: LaunchMode.externalApplication);
}

/// „Loty i przejazdy”: ceny lotów z ostatnich dni (Aviasales) i linki do rozkładów pociągów i autobusów.
class TravelSearchScreen extends StatefulWidget {
  const TravelSearchScreen({super.key, required this.repository, this.open = _openExternal, this.clock = DateTime.now});

  final TravelRepository repository;
  final UrlOpener open;
  final DateTime Function() clock;

  @override
  State<TravelSearchScreen> createState() => _TravelSearchScreenState();
}

enum _Mode { flights, ground }

class _TravelSearchScreenState extends State<TravelSearchScreen> {
  _Mode _mode = _Mode.flights;
  TravelPlace? _from;
  TravelPlace? _to;
  late DateTime _depart = _today().add(const Duration(days: 14));
  DateTime? _back;
  int _adults = 1;
  bool _direct = false;

  Future<List<FlightOffer>>? _results;
  FlightQuery? _query;

  final _groundFrom = TextEditingController();
  final _groundTo = TextEditingController();

  DateTime _today() {
    final n = widget.clock();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void dispose() {
    _groundFrom.dispose();
    _groundTo.dispose();
    super.dispose();
  }

  Future<void> _pickPlace({required bool from}) async {
    final place = await showModalBottomSheet<TravelPlace>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PlacePickerSheet(repository: widget.repository),
    );
    if (place == null) return;
    setState(() {
      if (from) {
        _from = place;
        if (_groundFrom.text.isEmpty) _groundFrom.text = place.cityName;
      } else {
        _to = place;
        if (_groundTo.text.isEmpty) _groundTo.text = place.cityName;
      }
    });
  }

  void _swap() => setState(() {
    final from = _from;
    _from = _to;
    _to = from;
    final text = _groundFrom.text;
    _groundFrom.text = _groundTo.text;
    _groundTo.text = text;
  });

  Future<void> _pickDate({required bool back}) async {
    final first = back ? _depart : _today();
    final picked = await showDatePicker(
      context: context,
      initialDate: back ? (_back ?? _depart.add(const Duration(days: 7))) : _depart,
      firstDate: first,
      lastDate: _today().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() {
      if (back) {
        _back = picked;
      } else {
        _depart = picked;
        if (_back != null && _back!.isBefore(picked)) _back = picked;
      }
    });
  }

  FlightQuery? _currentQuery(String language) {
    final from = _from, to = _to;
    if (from == null || to == null) return null;
    return FlightQuery(
      from: from,
      to: to,
      depart: _depart,
      back: _back,
      adults: _adults,
      direct: _direct,
      currency: currencyFor(language),
    );
  }

  void _search() {
    final l = L.of(context);
    final q = _currentQuery(Localizations.localeOf(context).languageCode);
    if (q == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.trvPickFirst)));
      return;
    }
    setState(() {
      _query = q;
      // Błąd pokaże FutureBuilder; ignore(), żeby nie był „nieobsłużony” przed pierwszą klatką.
      _results = widget.repository.flights(q)..ignore();
    });
  }

  Future<void> _openPartner(String url) async {
    final link = await widget.repository.partnerLink(url);
    await widget.open(Uri.parse(link));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    return ListView(
      key: const Key('travel-list'),
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.l, AppSpacing.m, AppSpacing.xl),
      children: [
        Text(l.navTravel, style: t.headlineMedium),
        const SizedBox(height: AppSpacing.m),
        SegmentedButton<_Mode>(
          segments: [
            ButtonSegment(value: _Mode.flights, icon: const Icon(Icons.flight), label: Text(l.trvFlights)),
            ButtonSegment(value: _Mode.ground, icon: const Icon(Icons.train), label: Text(l.trvGround)),
          ],
          selected: {_mode},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _mode = s.first),
        ),
        const SizedBox(height: AppSpacing.m),
        if (_mode == _Mode.flights) ..._flights(l, t) else ..._ground(l, t),
      ],
    );
  }

  List<Widget> _flights(L l, TextTheme t) {
    final language = Localizations.localeOf(context).toString();
    final date = DateFormat.MMMEd(language);
    return [
      _Route(
        from: _from == null ? null : _placeLabel(l, _from!),
        to: _to == null ? null : _placeLabel(l, _to!),
        onFrom: () => _pickPlace(from: true),
        onTo: () => _pickPlace(from: false),
        onSwap: _swap,
      ),
      const SizedBox(height: AppSpacing.s),
      Row(
        children: [
          Expanded(
            child: _DateTile(
              key: const Key('travel-depart'),
              label: l.trvDepart,
              value: date.format(_depart),
              onTap: () => _pickDate(back: false),
            ),
          ),
          const SizedBox(width: AppSpacing.s),
          Expanded(
            child: _DateTile(
              key: const Key('travel-return'),
              label: l.trvReturn,
              value: _back == null ? l.trvAddReturn : date.format(_back!),
              onTap: () => _pickDate(back: true),
              onClear: _back == null ? null : () => setState(() => _back = null),
              clearTooltip: l.trvNoReturn,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.s),
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.s,
        runSpacing: AppSpacing.xs,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: l.trvLess,
                onPressed: _adults > 1 ? () => setState(() => _adults--) : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              Text(l.trvPeople(_adults), key: const Key('travel-people')),
              IconButton(
                key: const Key('travel-more'),
                tooltip: l.trvMore,
                onPressed: _adults < 9 ? () => setState(() => _adults++) : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
          FilterChip(
            key: const Key('travel-direct'),
            label: Text(l.trvDirect),
            selected: _direct,
            onSelected: (v) => setState(() => _direct = v),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.m),
      FilledButton.icon(
        key: const Key('travel-search'),
        onPressed: _search,
        icon: const Icon(Icons.search),
        label: Text(l.trvSearch),
      ),
      if (_results case final results?) ...[
        const SizedBox(height: AppSpacing.l),
        FutureBuilder<List<FlightOffer>>(
          future: results,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(
                child: Padding(padding: EdgeInsets.all(AppSpacing.l), child: CircularProgressIndicator()),
              );
            }
            return _Results(offers: snap.data, error: snap.error, query: _query!, onOpen: _openPartner);
          },
        ),
      ],
    ];
  }

  String _placeLabel(L l, TravelPlace p) => '${p.name} (${p.code})';

  List<Widget> _ground(L l, TextTheme t) {
    final language = Localizations.localeOf(context).languageCode;
    return [
      Text(l.trvGroundText, style: t.bodyMedium),
      const SizedBox(height: AppSpacing.m),
      TextField(
        key: const Key('ground-from'),
        controller: _groundFrom,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(
          labelText: l.trvFrom,
          hintText: l.trvCity,
          prefixIcon: const Icon(Icons.trip_origin),
        ),
      ),
      const SizedBox(height: AppSpacing.s),
      TextField(
        key: const Key('ground-to'),
        controller: _groundTo,
        decoration: InputDecoration(
          labelText: l.trvTo,
          hintText: l.trvCity,
          prefixIcon: const Icon(Icons.place_outlined),
        ),
      ),
      const SizedBox(height: AppSpacing.m),
      FilledButton.icon(
        key: const Key('ground-maps'),
        onPressed: () {
          final from = _groundFrom.text.trim(), to = _groundTo.text.trim();
          if (from.isEmpty || to.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.trvPickCities)));
            return;
          }
          widget.open(Uri.parse(transitMapsUrl(from, to)));
        },
        icon: const Icon(Icons.map_outlined),
        label: Text(l.trvMaps),
      ),
      const SizedBox(height: AppSpacing.s),
      OutlinedButton.icon(
        key: const Key('ground-omio'),
        onPressed: () => _openPartner(omioUrl(language)),
        icon: const Icon(Icons.confirmation_number_outlined),
        label: Text(l.trvOmio),
      ),
      const SizedBox(height: AppSpacing.m),
      Text(l.trvPartnerNote, style: t.bodySmall),
    ];
  }
}

class _Route extends StatelessWidget {
  const _Route({required this.from, required this.to, required this.onFrom, required this.onTo, required this.onSwap});

  final String? from;
  final String? to;
  final VoidCallback onFrom;
  final VoidCallback onTo;
  final VoidCallback onSwap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final scheme = Theme.of(context).colorScheme;
    Widget row(Key key, IconData icon, String label, String? value, VoidCallback onTap) => ListTile(
      key: key,
      // Miejsce na przycisk zamiany kierunku po prawej.
      contentPadding: const EdgeInsets.only(left: AppSpacing.m, right: 64),
      leading: Icon(icon),
      title: Text(label, style: Theme.of(context).textTheme.labelMedium),
      subtitle: Text(
        value ?? l.trvPlaceHint,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: value == null ? scheme.onSurfaceVariant : scheme.onSurface, fontSize: 16),
      ),
      onTap: onTap,
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Stack(
        alignment: Alignment.centerRight,
        children: [
          Column(
            children: [
              row(const Key('travel-from'), Icons.flight_takeoff, l.trvFrom, from, onFrom),
              const Divider(height: 1, indent: 56, endIndent: 56),
              row(const Key('travel-to'), Icons.flight_land, l.trvTo, to, onTo),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.xs),
            child: IconButton.filledTonal(
              key: const Key('travel-swap'),
              tooltip: l.trvSwap,
              onPressed: onSwap,
              icon: const Icon(Icons.swap_vert),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTile extends StatelessWidget {
  const _DateTile({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
    this.clearTooltip,
  });

  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final String? clearTooltip;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.s, AppSpacing.xs, AppSpacing.s),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: t.labelMedium),
                    Text(value, style: t.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: clearTooltip,
                  onPressed: onClear,
                  icon: const Icon(Icons.close, size: 18),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.offers, required this.error, required this.query, required this.onOpen});

  final List<FlightOffer>? offers;
  final Object? error;
  final FlightQuery query;
  final Future<void> Function(String url) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final failure = error is TravelException ? (error as TravelException).failure : null;
    final list = offers ?? const <FlightOffer>[];
    final message = switch ((error, failure)) {
      (null, _) when list.isEmpty => l.trvNoOffers,
      (_, TravelFailure.notConfigured) => l.trvNotConfigured,
      (Object(), _) => l.trvError,
      _ => null,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (message != null)
          Text(message, key: const Key('travel-message'), style: t.bodyMedium)
        else ...[
          Text(l.trvPricesNote, style: t.bodySmall),
          const SizedBox(height: AppSpacing.s),
          for (final o in list) _OfferCard(offer: o, onOpen: () => onOpen(o.url)),
        ],
        const SizedBox(height: AppSpacing.s),
        OutlinedButton.icon(
          key: const Key('travel-aviasales'),
          onPressed: () => onOpen(aviasalesSearchUrl(query)),
          icon: const Icon(Icons.open_in_new),
          label: Text(l.trvOpenAviasales),
        ),
        const SizedBox(height: AppSpacing.s),
        Text(l.trvPartnerNote, style: t.bodySmall),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer, required this.onOpen});

  final FlightOffer offer;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final language = Localizations.localeOf(context).toString();
    final price = NumberFormat.simpleCurrency(locale: language, name: offer.currency, decimalDigits: 0);
    final day = DateFormat.MMMEd(language);
    final time = DateFormat.Hm(language);
    String stops(int n) => n == 0 ? l.trvNonStop : l.trvStops(n);
    String leg(DateTime at, int transfers, int? minutes) {
      final local = at.toLocal();
      final parts = [
        '${day.format(local)}, ${time.format(local)}',
        stops(transfers),
        if (minutes != null) l.trvDuration(minutes ~/ 60, minutes % 60),
      ];
      return parts.join(' · ');
    }

    return Card(
      key: Key('offer-${offer.airline}${offer.flightNumber}'),
      margin: const EdgeInsets.only(bottom: AppSpacing.s),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${airlineName(offer.airline)} ${offer.airline}${offer.flightNumber}', style: t.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      '${offer.origin} → ${offer.destination}: ${leg(offer.departureAt, offer.transfers, offer.durationTo)}',
                      style: t.bodySmall,
                    ),
                    if (offer.returnAt case final back?)
                      Text(
                        '${l.trvReturn}: ${leg(back, offer.returnTransfers ?? 0, offer.durationBack)}',
                        style: t.bodySmall,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(price.format(offer.price), style: t.titleLarge?.copyWith(color: scheme.primary)),
                  Text(l.trvCheck, style: t.labelMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Wybór miasta albo lotniska: wpisujesz kilka liter, lista podpowiedzi.
class PlacePickerSheet extends StatefulWidget {
  const PlacePickerSheet({super.key, required this.repository});

  final TravelRepository repository;

  @override
  State<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<PlacePickerSheet> {
  Timer? _debounce;
  String _term = '';
  Future<List<TravelPlace>>? _places;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _changed(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      final term = text.trim();
      if (term == _term) return;
      setState(() {
        _term = term;
        _places = term.length < 2
            ? null
            : (widget.repository.places(term, language: Localizations.localeOf(context).languageCode)..ignore());
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
              child: TextField(
                key: const Key('place-search'),
                autofocus: true,
                decoration: InputDecoration(hintText: l.trvPlaceHint, prefixIcon: const Icon(Icons.search)),
                onChanged: _changed,
              ),
            ),
            const SizedBox(height: AppSpacing.s),
            Expanded(
              child: _places == null
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.m),
                      child: Text(l.trvTypeMore, style: t.bodySmall),
                    )
                  : FutureBuilder<List<TravelPlace>>(
                      future: _places,
                      builder: (context, snap) {
                        if (snap.connectionState != ConnectionState.done) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        final places = snap.data ?? const <TravelPlace>[];
                        if (snap.hasError || places.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.all(AppSpacing.m),
                            child: Text(snap.hasError ? l.trvError : l.trvNoPlaces),
                          );
                        }
                        return ListView(
                          children: [
                            for (final p in places)
                              ListTile(
                                key: Key('place-${p.code}-${p.airport ? 'a' : 'c'}'),
                                leading: Icon(p.airport ? Icons.local_airport : Icons.location_city),
                                title: Text(p.name),
                                subtitle: Text(
                                  [
                                    if (p.airport && p.city != null) p.city!,
                                    p.country,
                                  ].where((s) => s.isNotEmpty).join(', '),
                                ),
                                trailing: Text(p.code, style: t.labelLarge),
                                onTap: () => Navigator.of(context).pop(p),
                              ),
                          ],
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
