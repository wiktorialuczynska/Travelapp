// ============================================================
//  WYGLĄD APLIKACJI — TEN PLIK JEST DLA CIEBIE, WIKA
//  Wszystkie kolory, czcionki, zaokrąglenia i odstępy są tutaj.
//  Zmień wartość, zapisz plik, a cała aplikacja się dostosuje.
//  Wartości są zgodne ze stroną „System wyglądu Podróżniczy”:
//  https://claude.ai/artifact/AFgEyM5B7GNQhMgTqXFZEF
//  Kolory zapisujemy jako 0xFF + kod HEX, np. #1F3BFF -> 0xFF1F3BFF.
// ============================================================

import 'package:flutter/material.dart';

/// Kolory marki.
class AppColors {
  AppColors._();

  /// Główny kolor (przyciski, aktywna zakładka, odwiedzone kraje).
  static const primary = Color(0xFF1F3BFF);

  /// Akcent: hidden gems, kraje „planuję”, wyróżnienia.
  static const accent = Color(0xFFFFC83D);

  /// Drugi akcent: przypisania na paragonie, ostrzeżenia.
  static const coral = Color(0xFFFF5A3C);

  /// Tekst główny.
  static const ink = Color(0xFF11142B);

  /// Tekst pomocniczy (podpisy, godziny otwarcia).
  static const muted = Color(0xFF585D7A);

  /// Tło ekranów.
  static const background = Color(0xFFFFFFFF);

  /// Tło kart i pól.
  static const surface = Color(0xFFF3F4FC);

  /// Linie i obramowania.
  static const line = Color(0xFFE3E5F2);

  /// Kraje jeszcze nieodwiedzone na mapie.
  static const unvisited = Color(0xFFC9CDE6);

  /// Tekst na żółtym akcencie (etykieta hidden gem).
  static const onAccent = Color(0xFF5A3B00);

  // --- Tryb ciemny ---
  static const darkBackground = Color(0xFF0B0F2A);
  static const darkSurface = Color(0xFF141943);
  static const darkInk = Color(0xFFEEF0FF);
}

/// Czcionki (z Google Fonts: https://fonts.google.com).
class AppFonts {
  AppFonts._();

  /// Tytuły i duże liczby.
  static const display = 'Archivo';

  /// Zwykły tekst.
  static const body = 'Inter';
}

/// Rozmiary tekstu (w punktach).
class AppTextSizes {
  AppTextSizes._();
  static const title = 26.0;
  static const heading = 20.0;
  static const body = 15.0;
  static const small = 12.5;
  static const bigNumber = 40.0;
}

/// Zaokrąglenia rogów.
class AppRadius {
  AppRadius._();
  static const card = 16.0;
  static const button = 12.0;
  static const chip = 99.0;
}

/// Odstępy.
class AppSpacing {
  AppSpacing._();
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 16.0;
  static const l = 24.0;
  static const xl = 32.0;
}
