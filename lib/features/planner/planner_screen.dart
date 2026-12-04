import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';
import '../../widgets/tag.dart';

/// Punkt planu dnia. Docelowo przychodzi z planera AI (etap 3).
class PlanStop {
  const PlanStop(this.time, this.name, this.details, {this.hiddenGem = false});
  final String time;
  final String name;
  final String details;
  final bool hiddenGem;
}

/// Przykładowy plan, dopóki nie podłączymy AI.
const samplePlan = [
  [
    PlanStop('9:00', 'Pastéis de Belém', 'Śniadanie, pastel de nata · 1,50 € · tramwaj 15E, 25 min'),
    PlanStop('10:00', 'Klasztor Hieronimitów', 'Otwarte 9:30–18:00 · 18 € · 5 min pieszo'),
    PlanStop('13:00', 'LX Factory', 'Obiad i targ designu · ok. 15 € · bus 732, 12 min'),
    PlanStop('16:30', 'Miradouro da Senhora do Monte', 'Widok na zachód słońca · 0 € · tramwaj 28', hiddenGem: true),
  ],
  [
    PlanStop('9:30', 'Alfama na piechotę', 'Zaułki, azulejos · 0 €'),
    PlanStop('12:00', 'Mercado de Campo de Ourique', 'Lokalny targ · ok. 14 €', hiddenGem: true),
    PlanStop('15:00', 'Oceanário', 'Otwarte 10:00–19:00 · 25 € · metro, 30 min'),
  ],
];

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  int _day = 0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final stops = samplePlan[_day];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text('Plan · wersja 1', style: t.bodySmall),
        Text('Lizbona, ${samplePlan.length} dni', style: t.headlineMedium),
        const SizedBox(height: AppSpacing.s),
        const Wrap(
          spacing: AppSpacing.s,
          children: [
            Tag('2 osoby'),
            Tag('szac. 1 180 zł / os.', color: AppColors.accent),
          ],
        ),
        const SizedBox(height: AppSpacing.m),
        SegmentedButton<int>(
          segments: [
            for (var i = 0; i < samplePlan.length; i++) ButtonSegment(value: i, label: Text('Dzień ${i + 1}')),
          ],
          selected: {_day},
          showSelectedIcon: false,
          onSelectionChanged: (s) => setState(() => _day = s.first),
        ),
        const SizedBox(height: AppSpacing.s),
        for (final s in stops)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 52,
                  child: Text(
                    s.time,
                    style: t.titleSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(s.name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                          if (s.hiddenGem) const Tag('hidden gem', color: AppColors.accent),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(s.details, style: t.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.m),
        const TextField(decoration: InputDecoration(hintText: 'Co zmienić w planie?')),
        const SizedBox(height: AppSpacing.s),
        FilledButton(onPressed: () {}, child: const Text('Popraw plan')),
      ],
    );
  }
}
