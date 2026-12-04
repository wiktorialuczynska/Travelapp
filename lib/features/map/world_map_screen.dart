import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';

/// Liczba państw, od której liczymy % świata (193 członków ONZ + Watykan + Palestyna).
const worldCountryCount = 195;

class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    const visited = 23;
    const share = visited / worldCountryCount;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text('Moja mapa', style: t.bodySmall),
        Text('Byłam w $visited krajach', style: t.headlineMedium),
        const SizedBox(height: AppSpacing.m),
        // Miejsce na interaktywną mapę (etap 2: flutter_map + granice krajów).
        AspectRatio(
          aspectRatio: 2,
          child: Card(
            child: Center(child: Icon(Icons.public, size: 64, color: AppColors.primary.withValues(alpha: 0.4))),
          ),
        ),
        const SizedBox(height: AppSpacing.m),
        Text('${(share * 100).toStringAsFixed(1).replaceAll('.', ',')}%', style: t.displaySmall),
        Text('świata · $visited z $worldCountryCount krajów', style: t.bodySmall),
        const SizedBox(height: AppSpacing.s),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.chip),
          child: const LinearProgressIndicator(
            value: share,
            minHeight: 8,
            color: AppColors.primary,
            backgroundColor: AppColors.line,
          ),
        ),
      ],
    );
  }
}
