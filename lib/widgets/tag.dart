import 'package:flutter/material.dart';

import '../theme/app_tokens.dart';

/// Mała etykieta, np. „hidden gem” albo „2 osoby”.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.color = AppColors.primary});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: Color.lerp(color, Colors.black, 0.35)),
      ),
    );
  }
}
