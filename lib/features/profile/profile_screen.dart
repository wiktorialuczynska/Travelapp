import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const _interests = ['Jedzenie', 'Widoki', 'Historia', 'Muzea', 'Natura', 'Nocne życie', 'Plaże', 'Sztuka uliczna'];
  static const _styles = ['Backpacker', 'Komfort', 'Luksus'];
  final _selected = <String>{'Jedzenie', 'Widoki', 'Historia'};
  String _style = 'Komfort';
  double _budget = 250;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text('Profil podróżnika', style: t.bodySmall),
        Text('Jak lubisz podróżować?', style: t.headlineMedium),
        const SizedBox(height: AppSpacing.l),
        Text('Zainteresowania', style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(spacing: AppSpacing.s, runSpacing: AppSpacing.s, children: [
          for (final i in _interests)
            FilterChip(
              label: Text(i),
              selected: _selected.contains(i),
              onSelected: (on) => setState(() => on ? _selected.add(i) : _selected.remove(i)),
            ),
        ]),
        const SizedBox(height: AppSpacing.l),
        Text('Styl', style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Wrap(spacing: AppSpacing.s, children: [
          for (final s in _styles)
            ChoiceChip(label: Text(s), selected: _style == s, onSelected: (_) => setState(() => _style = s)),
        ]),
        const SizedBox(height: AppSpacing.l),
        Text('Budżet na dzień: ${_budget.round()} zł', style: t.titleSmall),
        Slider(value: _budget, min: 80, max: 800, divisions: 72, onChanged: (v) => setState(() => _budget = v)),
      ],
    );
  }
}
