import 'package:flutter/material.dart';

import '../../data/account_repository.dart';
import '../../data/profile_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../data/traveler_profile.dart';
import '../../theme/app_tokens.dart';
import 'account_section.dart';

const travelInterests = ['Jedzenie', 'Widoki', 'Historia', 'Muzea', 'Natura', 'Nocne życie', 'Plaże', 'Sztuka uliczna'];

/// Zainteresowania zapisujemy w bazie po polsku (klucz), a pokazujemy w języku aplikacji.
String interestLabel(L l, String key) => switch (key) {
  'Jedzenie' => l.intFood,
  'Widoki' => l.intViews,
  'Historia' => l.intHistory,
  'Muzea' => l.intMuseums,
  'Natura' => l.intNature,
  'Nocne życie' => l.intNightlife,
  'Plaże' => l.intBeaches,
  'Sztuka uliczna' => l.intStreetArt,
  _ => key,
};

String tempoLabel(L l, int tempo) => [l.tempo1, l.tempo2, l.tempo3, l.tempo4, l.tempo5][(tempo - 1).clamp(0, 4)];

String styleLabel(L l, TravelStyle s) => switch (s) {
  TravelStyle.backpacker => l.styleBackpacker,
  TravelStyle.comfort => l.styleComfort,
  TravelStyle.luxury => l.styleLuxury,
};

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.repository, this.account, this.onLanguage, this.onSignOut});

  final ProfileRepository repository;

  /// Konto (nick, zdjęcie, język, hasło); null ukrywa tę część.
  final AccountRepository? account;
  final ValueChanged<String>? onLanguage;
  final Future<void> Function()? onSignOut;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  TravelerProfile? _profile;
  bool _dirty = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final p = await widget.repository.load();
      if (mounted) setState(() => _profile = p);
    } catch (_) {
      if (mounted) setState(() => _error = L.of(context).prLoadError);
    }
  }

  /// Zmienia aktualny profil (zawsze najnowszą wersję, nawet przy szybkich kliknięciach).
  void _edit(TravelerProfile Function(TravelerProfile p) change) => setState(() {
    _profile = change(_profile!);
    _dirty = true;
  });

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.repository.save(_profile!);
      if (!mounted) return;
      setState(() => _dirty = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).prSaved)));
    } catch (_) {
      if (mounted) setState(() => _error = L.of(context).errSave);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = L.of(context);
    final p = _profile;
    if (p == null) {
      return Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!));
    }
    final age = p.birthYear == null ? null : DateTime.now().year - p.birthYear!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        if (widget.account != null) ...[
          AccountSection(
            repository: widget.account!,
            onLanguage: widget.onLanguage ?? (_) {},
            onDeleted: widget.onSignOut,
          ),
          const Divider(height: AppSpacing.xl),
        ],
        Text(l.prTitleSmall, style: t.bodySmall),
        Text(l.prTitle, style: t.headlineMedium),
        const SizedBox(height: AppSpacing.l),
        Text(l.prInterests, style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final i in travelInterests)
              FilterChip(
                label: Text(interestLabel(l, i)),
                selected: p.interests.contains(i),
                onSelected: (on) =>
                    _edit((p) => p.copyWith(interests: on ? {...p.interests, i} : ({...p.interests}..remove(i)))),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        Text(l.prStyle, style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          children: [
            for (final s in TravelStyle.values)
              ChoiceChip(
                label: Text(styleLabel(l, s)),
                selected: p.style == s,
                onSelected: (_) => _edit((p) => p.copyWith(style: s)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        Text(l.prTempo(tempoLabel(l, p.tempo)), style: t.titleSmall),
        Slider(
          value: p.tempo.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          onChanged: (v) => _edit((p) => p.copyWith(tempo: v.round())),
        ),
        Text(l.prBudget(p.dailyBudget), style: t.titleSmall),
        Slider(
          value: p.dailyBudget.toDouble().clamp(80, 800),
          min: 80,
          max: 800,
          divisions: 72,
          onChanged: (v) => _edit((p) => p.copyWith(dailyBudget: v.round())),
        ),
        Text(age == null ? l.prAgeUnknown : l.prAge(age), style: t.titleSmall),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.s),
          Text(_error!, style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
        ],
        const SizedBox(height: AppSpacing.m),
        FilledButton(onPressed: _dirty && !_saving ? _save : null, child: Text(_saving ? l.saving : l.prSave)),
        if (widget.onSignOut != null)
          TextButton(onPressed: () => widget.onSignOut!(), child: Text(L.of(context).signOut)),
      ],
    );
  }
}
