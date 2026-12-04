import 'package:flutter/material.dart';

import '../../theme/app_tokens.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  static const _items = [
    ('Airbnb Alfama', 'Płaciła Wika · po równo', '1 512,00 zł'),
    ('Kolacja w Mourarii', 'Płacił Kuba · z paragonu', '264,30 zł'),
    ('Bilety Viva Viagem', 'Płaciła Ola · po równo', '76,80 zł'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text('Wydatki', style: t.bodySmall),
        Text('Lizbona · 3 osoby', style: t.headlineMedium),
        const SizedBox(height: AppSpacing.m),
        Container(
          padding: const EdgeInsets.all(AppSpacing.m),
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Ola jest Ci winna', style: TextStyle(color: Colors.white70)),
              Text('84,20 zł', style: t.headlineMedium?.copyWith(color: Colors.white)),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s),
        for (final e in _items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(e.$1, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text(e.$2, style: t.bodySmall),
            trailing: Text(e.$3, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
        const SizedBox(height: AppSpacing.m),
        FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.document_scanner_outlined),
          label: const Text('Skanuj paragon'),
        ),
      ],
    );
  }
}
