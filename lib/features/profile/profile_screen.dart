import 'package:flutter/material.dart';

import '../../data/account_repository.dart';
import '../../data/profile_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../data/traveler_profile.dart';
import '../../theme/app_tokens.dart';
import 'account_section.dart';

const travelInterests = ['Jedzenie', 'Widoki', 'Historia', 'Muzea', 'Natura', 'Nocne życie', 'Plaże', 'Sztuka uliczna'];
const tempoLabels = ['bardzo spokojne', 'spokojne', 'zrównoważone', 'intensywne', 'maraton'];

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
      if (mounted) setState(() => _error = 'Nie udało się wczytać profilu.');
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Zapisano preferencje')));
    } catch (_) {
      if (mounted) setState(() => _error = 'Nie udało się zapisać. Spróbuj ponownie.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final p = _profile;
    if (p == null) {
      return Center(child: _error == null ? const CircularProgressIndicator() : Text(_error!));
    }
    final age = p.birthYear == null ? null : DateTime.now().year - p.birthYear!;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        if (widget.account != null) ...[
          AccountSection(repository: widget.account!, onLanguage: widget.onLanguage ?? (_) {}),
          const Divider(height: AppSpacing.xl),
        ],
        Text('Profil podróżnika', style: t.bodySmall),
        Text('Jak lubisz podróżować?', style: t.headlineMedium),
        const SizedBox(height: AppSpacing.l),
        Text('Zainteresowania', style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          runSpacing: AppSpacing.s,
          children: [
            for (final i in travelInterests)
              FilterChip(
                label: Text(i),
                selected: p.interests.contains(i),
                onSelected: (on) =>
                    _edit((p) => p.copyWith(interests: on ? {...p.interests, i} : ({...p.interests}..remove(i)))),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        Text('Styl', style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          children: [
            for (final s in TravelStyle.values)
              ChoiceChip(
                label: Text(s.label),
                selected: p.style == s,
                onSelected: (_) => _edit((p) => p.copyWith(style: s)),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.l),
        Text('Tempo: ${tempoLabels[p.tempo - 1]}', style: t.titleSmall),
        Slider(
          value: p.tempo.toDouble(),
          min: 1,
          max: 5,
          divisions: 4,
          onChanged: (v) => _edit((p) => p.copyWith(tempo: v.round())),
        ),
        Text('Budżet na dzień: ${p.dailyBudget} zł', style: t.titleSmall),
        Slider(
          value: p.dailyBudget.toDouble().clamp(80, 800),
          min: 80,
          max: 800,
          divisions: 72,
          onChanged: (v) => _edit((p) => p.copyWith(dailyBudget: v.round())),
        ),
        Text(age == null ? 'Wiek: nie podano' : 'Wiek: $age', style: t.titleSmall),
        if (_error != null) ...[
          const SizedBox(height: AppSpacing.s),
          Text(_error!, style: t.bodySmall?.copyWith(color: AppColors.coral)),
        ],
        const SizedBox(height: AppSpacing.m),
        FilledButton(
          onPressed: _dirty && !_saving ? _save : null,
          child: Text(_saving ? 'Zapisuję…' : 'Zapisz preferencje'),
        ),
        if (widget.onSignOut != null)
          TextButton(onPressed: () => widget.onSignOut!(), child: Text(L.of(context).signOut)),
      ],
    );
  }
}
