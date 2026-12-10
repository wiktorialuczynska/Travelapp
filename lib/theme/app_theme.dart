import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

/// Buduje motyw aplikacji z wartości w app_tokens.dart.
/// Wygląd zmieniamy w app_tokens.dart, nie tutaj.
class AppTheme {
  AppTheme._();

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final bg = isDark ? AppColors.darkBackground : AppColors.background;
    final surface = isDark ? AppColors.darkSurface : AppColors.surface;
    final ink = isDark ? AppColors.darkInk : AppColors.ink;

    final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: b).copyWith(
      primary: AppColors.primary,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      onSecondary: AppColors.onAccent,
      tertiary: AppColors.coral,
      surface: bg,
      onSurface: ink,
      surfaceContainerHighest: surface,
      outlineVariant: AppColors.line,
    );

    final base = ThemeData(brightness: b).textTheme
        .apply(fontFamily: GoogleFonts.getFont(AppFonts.body).fontFamily, bodyColor: ink, displayColor: ink);
    TextStyle display(double size) => GoogleFonts.getFont(
      AppFonts.display,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.1,
      letterSpacing: -0.4,
      color: ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      textTheme: base.copyWith(
        headlineMedium: display(AppTextSizes.title),
        titleLarge: display(AppTextSizes.heading),
        displaySmall: display(AppTextSizes.bigNumber).copyWith(color: AppColors.primary),
        bodyMedium: base.bodyMedium?.copyWith(fontSize: AppTextSizes.body, color: ink),
        bodySmall: base.bodySmall?.copyWith(fontSize: AppTextSizes.small, color: AppColors.muted),
      ),
      appBarTheme: AppBarTheme(backgroundColor: bg, foregroundColor: ink, elevation: 0, scrolledUnderElevation: 0),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(44, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? ink : AppColors.primary,
          minimumSize: const Size(44, 48),
          side: BorderSide(color: isDark ? ink.withValues(alpha: 0.4) : AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.button)),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.chip)),
        side: const BorderSide(color: AppColors.line),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.field), borderSide: BorderSide.none),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: bg,
        indicatorColor: AppColors.primary.withValues(alpha: 0.12),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? AppColors.primary : AppColors.muted),
        ),
      ),
    );
  }
}
