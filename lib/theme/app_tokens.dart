// ============================================================
//  WYGLĄD APLIKACJI — TEN PLIK JEST DLA CIEBIE, WIKA
//  Wszystkie kolory, czcionki, zaokrąglenia i odstępy są tutaj.
//  Zmień wartość, zapisz plik, a cała aplikacja się dostosuje.
//  Styl „D · Pocztówka” + mapa papierowa, wybrane przez Wikę 10.12.2026:
//  https://claude.ai/artifact/WHRSKZVrMVRhDJruoqcmU1
//  Kolory „A · Pocztówka czytelna” (10.12.2026): każdy tekst ma kontrast co najmniej 4,5:1
//  (norma WCAG AA). Porównanie wariantów: https://claude.ai/artifact/1Uj2srvz2yEhmR4scbBKNt
//  Zmieniając kolor tekstu, sprawdź kontrast, np. na https://webaim.org/resources/contrastchecker/
//  Kolory zapisujemy jako 0xFF + kod HEX, np. #1F3BFF -> 0xFF1F3BFF.
// ============================================================

import 'package:flutter/material.dart';

/// Kolory marki.
class AppColors {
  AppColors._();

  /// Główny kolor (przyciski, aktywna zakładka, odwiedzone kraje).
  static const primary = Color(0xFFCA201C);

  /// Akcent (mięta): hidden gems, kraje „planuję”, wyróżnienia.
  static const accent = Color(0xFF0C7363);

  /// Błędy i ostrzeżenia.
  static const coral = Color(0xFFB3261E);

  /// Tekst główny.
  static const ink = Color(0xFF23142B);

  /// Tekst pomocniczy (podpisy, godziny otwarcia).
  static const muted = Color(0xFF5F4D5A);

  /// Tło ekranów.
  static const background = Color(0xFFFFFFFF);

  /// Tło kart i pól.
  static const surface = Color(0xFFFFF0EA);

  /// Linie i obramowania.
  static const line = Color(0xFFF5E1DA);

  /// Kraje jeszcze nieodwiedzone na mapie.
  static const unvisited = Color(0xFFF2C4B6);

  /// Tekst na akcencie (etykieta hidden gem).
  static const onAccent = Color(0xFFFFFFFF);

  /// Morze pod mapą świata.
  static const ocean = Color(0xFFFFF5F1);

  /// Siatka południków i równoleżników na mapie.
  static const mapGrid = Color(0xFFF5E1DA);

  /// Cień pod krajami na mapie („papierowa” mapa).
  static const mapShadow = Color(0x2923142B);

  /// Morze na globusie i mapie: kolor u góry i u dołu (łagodne przejście).
  static const globeSeaTop = Color(0xFFFFFBF9);
  static const globeSeaBottom = Color(0xFFFFEEE8);

  /// Poświata wokół globusa.
  static const globeGlow = Color(0xFFE2302C);

  /// Złota folia zdrapki: pięć odcieni od lewego górnego do prawego dolnego rogu.
  static const scratchGold = [
    Color(0xFFE3B54F),
    Color(0xFFF9E7AE),
    Color(0xFFD49B2F),
    Color(0xFFF6DD92),
    Color(0xFFC88E25),
  ];

  /// Kolory odsłoniętych (odwiedzonych) krajów na zdrapce.
  static const scratchPalette = [
    Color(0xFFCA201C),
    Color(0xFF0C7363),
    Color(0xFFF28C38),
    Color(0xFF3E7CC4),
    Color(0xFFB4387A),
  ];

  // --- Tryb ciemny ---
  static const darkBackground = Color(0xFF1C1220);
  static const darkSurface = Color(0xFF2A1D2E);
  static const darkInk = Color(0xFFFFF3EE);

  /// Kolor główny na ciemnym tle (jaśniejszy, żeby był czytelny); tekst na nim w kolorze darkBackground.
  static const darkPrimary = Color(0xFFFF6B5E);

  /// Akcent na ciemnym tle.
  static const darkAccent = Color(0xFF4FD1B5);

  /// Tekst pomocniczy na ciemnym tle.
  static const darkMuted = Color(0xFFC9B6C3);

  /// Błędy na ciemnym tle.
  static const darkCoral = Color(0xFFFF8A80);
}

/// Czcionki (z Google Fonts: https://fonts.google.com).
class AppFonts {
  AppFonts._();

  /// Tytuły i duże liczby.
  static const display = 'Outfit';

  /// Zwykły tekst.
  static const body = 'Nunito Sans';
}

/// Rozmiary tekstu (w punktach).
class AppTextSizes {
  AppTextSizes._();
  static const title = 26.0;
  static const heading = 20.0;
  static const body = 15.0;
  static const small = 13.5;
  static const bigNumber = 40.0;
}

/// Zaokrąglenia rogów.
class AppRadius {
  AppRadius._();
  static const card = 22.0;
  static const button = 99.0;

  /// Pola tekstowe.
  static const field = 16.0;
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
