# Podróżniczy

Aplikacja mobilna (iOS i Android) do planowania podróży: planer AI, mapa świata, rozliczenia wspólnych wydatków.

## Uruchomienie

```bash
flutter pub get
flutter run
```

## Gdzie zmieniać wygląd

Cały wygląd jest w jednym pliku: `lib/theme/app_tokens.dart` (kolory, czcionki, rozmiary tekstu, zaokrąglenia, odstępy).
`lib/theme/app_theme.dart` buduje z niego motyw i nie trzeba go ruszać.

## Struktura

- `lib/app.dart` – aplikacja i dolny pasek z czterema zakładkami
- `lib/features/planner` – planer (na razie przykładowy plan Lizbony)
- `lib/features/map` – mapa świata i % odwiedzonego świata
- `lib/features/expenses` – rozliczenia
- `lib/features/profile` – profil podróżnika
- `lib/theme` – wygląd
