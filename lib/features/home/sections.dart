import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/app_localizations.dart';

/// Części aplikacji, które mogą być na dolnym pasku albo w menu bocznym.
enum AppSection { plan, map, facts, expenses, weather, bestTime, location, travel, profile }

/// Domyślnie na dole: plan, mapa, wydatki, profil. Reszta w menu bocznym.
const defaultBarSections = [AppSection.plan, AppSection.map, AppSection.expenses, AppSection.profile];
const minBarSections = 2;
const maxBarSections = 5;

/// Klucz w shared_preferences: sekcje na dolnym pasku, po przecinku, w kolejności.
const barPrefsKey = 'bottom_tabs';

/// Sekcje z zapisu, tylko dostępne, bez powtórek; zły zapis → domyślne.
List<AppSection> parseBar(String? saved, Set<AppSection> available) {
  final fallback = [
    for (final s in defaultBarSections)
      if (available.contains(s)) s,
  ];
  if (saved == null || saved.isEmpty) return fallback;
  final out = <AppSection>[];
  for (final name in saved.split(',')) {
    final s = AppSection.values.where((v) => v.name == name).firstOrNull;
    if (s != null && available.contains(s) && !out.contains(s)) out.add(s);
  }
  return out.length >= minBarSections ? out.take(maxBarSections).toList() : fallback;
}

String encodeBar(List<AppSection> bar) => bar.map((s) => s.name).join(',');

Future<List<AppSection>?> loadBar(Set<AppSection> available) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(barPrefsKey);
    return saved == null ? null : parseBar(saved, available);
  } catch (_) {
    return null;
  }
}

Future<void> saveBar(List<AppSection> bar) async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(barPrefsKey, encodeBar(bar));
  } catch (_) {
    // Bez zapisu pasek wróci do domyślnego po ponownym uruchomieniu.
  }
}

String sectionLabel(L l, AppSection s) => switch (s) {
  AppSection.plan => l.navPlan,
  AppSection.map => l.navMap,
  AppSection.facts => l.navFacts,
  AppSection.expenses => l.navExpenses,
  AppSection.location => l.locTitle,
  AppSection.travel => l.navTravel,
  AppSection.weather => l.navWeather,
  AppSection.bestTime => l.navBestTime,
  AppSection.profile => l.navProfile,
};

IconData sectionIcon(AppSection s, {bool selected = false}) => switch (s) {
  AppSection.plan => selected ? Icons.event_note : Icons.event_note_outlined,
  AppSection.map => selected ? Icons.public : Icons.public_outlined,
  AppSection.facts => selected ? Icons.lightbulb : Icons.lightbulb_outline,
  AppSection.expenses => selected ? Icons.account_balance_wallet : Icons.account_balance_wallet_outlined,
  AppSection.location => selected ? Icons.near_me : Icons.near_me_outlined,
  AppSection.travel => selected ? Icons.flight_takeoff : Icons.flight_takeoff_outlined,
  AppSection.weather => selected ? Icons.wb_sunny : Icons.wb_sunny_outlined,
  AppSection.bestTime => selected ? Icons.event_available : Icons.event_available_outlined,
  AppSection.profile => selected ? Icons.person : Icons.person_outline,
};

/// Ustawienia dolnego paska: które sekcje są na dole (2–5) i w jakiej kolejności.
class BarSettingsScreen extends StatefulWidget {
  const BarSettingsScreen({super.key, required this.available, required this.bar, required this.onChanged});

  /// Wszystkie sekcje w tej wersji aplikacji, w domyślnej kolejności.
  final List<AppSection> available;
  final List<AppSection> bar;
  final ValueChanged<List<AppSection>> onChanged;

  @override
  State<BarSettingsScreen> createState() => _BarSettingsScreenState();
}

class _BarSettingsScreenState extends State<BarSettingsScreen> {
  /// Wszystkie sekcje: najpierw te z paska (w jego kolejności), potem pozostałe.
  late List<AppSection> _order;
  late Set<AppSection> _on;

  @override
  void initState() {
    super.initState();
    _reset(widget.bar);
  }

  void _reset(List<AppSection> bar) {
    _order = [...bar, ...widget.available.where((s) => !bar.contains(s))];
    _on = {...bar};
  }

  List<AppSection> get _bar => [
    for (final s in _order)
      if (_on.contains(s)) s,
  ];

  void _toast(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  void _toggle(AppSection s, bool on) {
    final l = L.of(context);
    if (!on && _on.length <= minBarSections) return _toast(l.barMin);
    if (on && _on.length >= maxBarSections) return _toast(l.barMax);
    setState(() => on ? _on.add(s) : _on.remove(s));
    widget.onChanged(_bar);
  }

  void _move(int from, int to) {
    setState(() {
      final s = _order.removeAt(from);
      _order.insert(to > from ? to - 1 : to, s);
    });
    widget.onChanged(_bar);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.barTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(l.barText, style: t.bodyMedium),
          const SizedBox(height: 14),
          // Podgląd paska.
          Container(
            key: const Key('bar-preview'),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(color: scheme.surfaceContainerLow, borderRadius: BorderRadius.circular(22)),
            child: Row(
              children: [
                for (final s in _bar)
                  Expanded(
                    child: Column(
                      children: [
                        Icon(sectionIcon(s), color: scheme.onSurfaceVariant),
                        const SizedBox(height: 2),
                        Text(
                          sectionLabel(l, s),
                          style: t.labelSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(l.barCount(_on.length, maxBarSections), style: t.labelLarge),
          ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorder: _move,
            children: [
              for (var i = 0; i < _order.length; i++)
                SwitchListTile(
                  key: ValueKey('bar-${_order[i].name}'),
                  contentPadding: EdgeInsets.zero,
                  secondary: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ReorderableDragStartListener(
                        index: i,
                        child: Tooltip(
                          message: l.barDrag,
                          child: const Padding(padding: EdgeInsets.all(10), child: Icon(Icons.drag_handle)),
                        ),
                      ),
                      Icon(sectionIcon(_order[i])),
                    ],
                  ),
                  title: Text(sectionLabel(l, _order[i])),
                  value: _on.contains(_order[i]),
                  onChanged: (v) => _toggle(_order[i], v),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(l.barSettingsNote, style: t.bodySmall),
          const SizedBox(height: 16),
          OutlinedButton(
            key: const Key('bar-reset'),
            onPressed: () {
              setState(
                () => _reset([
                  for (final s in defaultBarSections)
                    if (widget.available.contains(s)) s,
                ]),
              );
              widget.onChanged(_bar);
            },
            child: Text(l.barReset),
          ),
        ],
      ),
    );
  }
}
