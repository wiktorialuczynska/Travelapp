import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/links.dart';
import '../../data/expenses.dart';
import '../../data/location.dart';
import '../../data/locator.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar.dart';
import '../expenses/labels.dart';

/// „Gdzie jesteśmy”: mapa miasta z pinezkami osób z wyjazdu i moje ustawienia udostępniania.
class TripLocationScreen extends StatefulWidget {
  const TripLocationScreen({
    super.key,
    required this.repository,
    required this.locator,
    required this.ledger,
    this.showTiles = true,
    this.clock = DateTime.now,
  });

  final LocationRepository repository;
  final Locator locator;
  final TripLedger ledger;

  /// Kafelki mapy z sieci (w testach wyłączone).
  final bool showTiles;
  final DateTime Function() clock;

  @override
  State<TripLocationScreen> createState() => _TripLocationScreenState();
}

/// Na ile włączyć udostępnianie.
const shareDurations = [Duration(days: 1), Duration(days: 3), Duration(days: 7), Duration(days: 14)];

class _TripLocationScreenState extends State<TripLocationScreen> {
  StreamSubscription<List<SharedLocation>>? _sub;
  Timer? _tick;
  List<SharedLocation>? _shares;
  bool _busy = false;
  final _map = MapController();
  bool _mapReady = false;

  TripLedger get _ledger => widget.ledger;

  @override
  void initState() {
    super.initState();
    _sub = widget.repository.watch(_ledger.trip.id).listen((s) {
      if (mounted) setState(() => _shares = s);
    });
    // Odświeża „3 min temu”.
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    _tick?.cancel();
    super.dispose();
  }

  SharedLocation? _shareOf(String memberId) => _shares?.where((s) => s.memberId == memberId).firstOrNull;

  void _toast(String text, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text), action: action));

  Future<void> _guard(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _toast(L.of(context).locError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start() async {
    final l = L.of(context);
    final duration = await showModalBottomSheet<Duration>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ShareConsentSheet(ledger: _ledger),
    );
    if (duration == null || !mounted) return;
    final access = await widget.locator.request();
    if (!mounted) return;
    switch (access) {
      case LocatorAccess.granted:
        await _guard(() => widget.repository.start(_ledger.trip.id, duration));
      case LocatorAccess.serviceOff:
        _toast(l.locServiceOff);
      case LocatorAccess.denied || LocatorAccess.deniedForever:
        _toast(
          l.locPermDenied,
          action: access == LocatorAccess.deniedForever
              ? SnackBarAction(label: l.locOpenSettings, onPressed: widget.locator.openSettings)
              : null,
        );
    }
  }

  Future<void> _privacy({required bool ghost, DateTime? pausedUntil}) =>
      _guard(() => widget.repository.setPrivacy(_ledger.trip.id, ghost: ghost, pausedUntil: pausedUntil));

  Future<void> _stop() async {
    final l = L.of(context);
    await _guard(() async {
      await widget.repository.stop(_ledger.trip.id);
      if (mounted) _toast(l.locStopped);
    });
  }

  void _focus(GeoPoint p) {
    if (_mapReady) _map.move(LatLng(p.lat, p.lon), 16);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final now = widget.clock();
    final me = _ledger.me;
    final mine = me == null ? null : _shareOf(me.id);
    final others = [
      for (final m in _ledger.members)
        if (m.hasAccount && !m.isMe) m,
    ];
    final pins = [
      for (final m in _ledger.members)
        if (_shareOf(m.id) case final s? when s.status(now) == ShareStatus.live) (member: m, share: s),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l.locTitle)),
      body: _shares == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(
                  height: (MediaQuery.sizeOf(context).height * 0.42).clamp(220, 420),
                  child: pins.isEmpty ? _EmptyMap(text: l.locNobody) : _buildMap(l, pins, now),
                ),
                Expanded(
                  child: ListView(
                    key: const Key('location-list'),
                    padding: const EdgeInsets.all(AppSpacing.m),
                    children: [
                      if (me != null) _myCard(l, me, mine, others, now),
                      const SizedBox(height: AppSpacing.m),
                      for (final m in others) _memberTile(l, m, _shareOf(m.id), mine?.point, now),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMap(L l, List<({Member member, SharedLocation share})> pins, DateTime now) {
    final points = [for (final p in pins) LatLng(p.share.point!.lat, p.share.point!.lon)];
    return FlutterMap(
      key: const Key('location-map'),
      mapController: _map,
      options: MapOptions(
        initialCenter: points.first,
        initialZoom: 15,
        initialCameraFit: points.length > 1
            ? CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(56), maxZoom: 16)
            : null,
        onMapReady: () => _mapReady = true,
      ),
      children: [
        if (widget.showTiles)
          TileLayer(urlTemplate: mapTilesUrl, userAgentPackageName: 'pl.podrozniczy.podrozniczy', maxZoom: 19)
        else
          ColoredBox(color: Theme.of(context).colorScheme.surfaceContainerHighest),
        MarkerLayer(
          markers: [
            for (final p in pins)
              Marker(
                point: LatLng(p.share.point!.lat, p.share.point!.lon),
                width: 140,
                height: 92,
                child: _Pin(name: memberName(l, p.member), avatarUrl: p.member.avatarUrl, label: _ago(l, p.share, now)),
              ),
          ],
        ),
        const _Attribution(),
      ],
    );
  }

  Widget _myCard(L l, Member me, SharedLocation? mine, List<Member> others, DateTime now) {
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    if (mine == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FilledButton.icon(
                key: const Key('location-start'),
                onPressed: _busy ? null : _start,
                icon: const Icon(Icons.share_location),
                label: Text(l.locShareCta),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(l.locOnlyOpen, style: t.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }
    final paused = mine.isPaused(now);
    final status = mine.ghost
        ? l.locGhostOn
        : paused
        ? l.locPausedUntil(DateFormat.MMMd(locale).add_Hm().format(mine.pausedUntil!))
        : l.locSharingUntil(DateFormat.MMMd(locale).add_Hm().format(mine.expiresAt));
    final tomorrow = DateTime(now.year, now.month, now.day + 1, 8);
    return Card(
      key: const Key('location-mine'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  mine.ghost
                      ? Icons.visibility_off_outlined
                      : paused
                      ? Icons.pause_circle_outline
                      : Icons.my_location,
                  color: scheme.primary,
                ),
                const SizedBox(width: AppSpacing.s),
                Expanded(child: Text(status, style: t.titleSmall)),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              runSpacing: AppSpacing.s,
              children: [
                if (paused)
                  OutlinedButton(
                    key: const Key('location-resume'),
                    onPressed: _busy ? null : () => _privacy(ghost: mine.ghost),
                    child: Text(l.locResume),
                  )
                else ...[
                  OutlinedButton(
                    key: const Key('location-pause-1h'),
                    onPressed: _busy
                        ? null
                        : () => _privacy(ghost: mine.ghost, pausedUntil: now.add(const Duration(hours: 1))),
                    child: Text(l.locPause1h),
                  ),
                  OutlinedButton(
                    key: const Key('location-pause-tomorrow'),
                    onPressed: _busy ? null : () => _privacy(ghost: mine.ghost, pausedUntil: tomorrow),
                    child: Text(l.locPauseTomorrow),
                  ),
                ],
                FilterChip(
                  key: const Key('location-ghost'),
                  avatar: const Icon(Icons.visibility_off_outlined, size: 18),
                  label: Text(l.locGhost),
                  selected: mine.ghost,
                  onSelected: _busy ? null : (v) => _privacy(ghost: v, pausedUntil: mine.pausedUntil),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.m),
            Text(l.locWhoSeesMine, style: t.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(others.isEmpty ? l.locNoOneElse : others.map((m) => m.name).join(', '), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.s),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: const Key('location-stop'),
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                onPressed: _busy ? null : _stop,
                icon: const Icon(Icons.location_off_outlined),
                label: Text(l.locStop),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _memberTile(L l, Member m, SharedLocation? s, GeoPoint? myPoint, DateTime now) {
    final status = s?.status(now);
    final String text;
    switch (status) {
      case null:
        text = l.locStatusOff;
      case ShareStatus.hidden:
        text = l.locStatusHidden;
      case ShareStatus.paused:
        text = l.locStatusPaused;
      case ShareStatus.waiting:
        text = l.locStatusWaiting;
      case ShareStatus.live:
        final away = myPoint == null ? null : l.locAway(formatDistance(context, myPoint.distanceTo(s!.point!)));
        text = [_ago(l, s!, now), ?away].join(' · ');
    }
    return ListTile(
      key: Key('location-member-${m.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Avatar(url: m.avatarUrl, name: m.name, radius: 20),
      title: Text(m.name),
      subtitle: Text(text),
      trailing: status == ShareStatus.live ? const Icon(Icons.center_focus_strong_outlined) : null,
      onTap: status == ShareStatus.live ? () => _focus(s!.point!) : null,
    );
  }

  String _ago(L l, SharedLocation s, DateTime now) => timeAgo(l, s.updatedAt ?? now, now);
}

/// „przed chwilą”, „3 min temu”, „2 godz. temu”.
String timeAgo(L l, DateTime t, DateTime now) {
  final d = now.difference(t);
  if (d.inMinutes < 1) return l.locJustNow;
  if (d.inMinutes < 60) return l.locMinAgo(d.inMinutes);
  return l.locHoursAgo(d.inHours);
}

/// „350 m” albo „1,2 km”, z separatorem dziesiętnym języka aplikacji.
String formatDistance(BuildContext context, double meters) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  if (meters < 1000) return '${(meters / 10).round() * 10} m';
  final km = meters / 1000;
  return '${NumberFormat(km < 10 ? '0.0' : '0', locale).format(km)} km';
}

/// Zgoda: kto zobaczy, na jak długo, i przycisk „Udostępniaj”. Zwraca wybrany czas.
class ShareConsentSheet extends StatefulWidget {
  const ShareConsentSheet({super.key, required this.ledger});

  final TripLedger ledger;

  @override
  State<ShareConsentSheet> createState() => _ShareConsentSheetState();
}

class _ShareConsentSheetState extends State<ShareConsentSheet> {
  Duration _duration = shareDurations[1];

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final others = [
      for (final m in widget.ledger.members)
        if (m.hasAccount && !m.isMe) m.name,
    ];
    final labels = [l.locFor1Day, l.locFor3Days, l.locForWeek, l.locFor2Weeks];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.l, 0, AppSpacing.l, AppSpacing.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.locConsentTitle, style: t.headlineSmall),
            const SizedBox(height: AppSpacing.s),
            Text(l.locConsentBody(widget.ledger.trip.name), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.m),
            Text(l.locWhoSees, style: t.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(others.isEmpty ? l.locNoOneElse : others.join(', '), style: t.bodyMedium),
            const SizedBox(height: AppSpacing.m),
            Text(l.locHowLong, style: t.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.s,
              children: [
                for (var i = 0; i < shareDurations.length; i++)
                  ChoiceChip(
                    key: Key('share-for-${shareDurations[i].inDays}'),
                    label: Text(labels[i]),
                    selected: _duration == shareDurations[i],
                    onSelected: (_) => setState(() => _duration = shareDurations[i]),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s),
            Text(l.locOnlyOpen, style: t.bodySmall),
            const SizedBox(height: AppSpacing.l),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.pop(context), child: Text(l.dialogCancel)),
                const SizedBox(width: AppSpacing.s),
                FilledButton(
                  key: const Key('share-confirm'),
                  onPressed: () => Navigator.pop(context, _duration),
                  child: Text(l.locShareConfirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.name, required this.avatarUrl, required this.label});

  final String name;
  final String? avatarUrl;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Środek zdjęcia wypada dokładnie na pozycji osoby (środek znacznika).
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: scheme.primary,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(blurRadius: 6, color: Color(0x40000000), offset: Offset(0, 2))],
          ),
          child: Avatar(url: avatarUrl, name: name, radius: 18),
        ),
        Positioned(
          top: 92 / 2 + 24,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(99),
              boxShadow: const [BoxShadow(blurRadius: 4, color: Color(0x33000000))],
            ),
            child: Text(
              '$name · $label',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurface),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyMap extends StatelessWidget {
  const _EmptyMap({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.travel_explore, size: 48, color: scheme.primary),
              const SizedBox(height: AppSpacing.s),
              Text(text, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.bottomRight,
    child: GestureDetector(
      onTap: () => launchUrl(Uri.parse(mapAttributionUrl)),
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        color: const Color(0xCCFFFFFF),
        child: const Text(mapAttribution, style: TextStyle(fontSize: 11, color: Color(0xFF23142B))),
      ),
    ),
  );
}
