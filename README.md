# Podróżniczy

Aplikacja mobilna (iOS i Android) do planowania podróży: planer AI, mapa świata, rozliczenia wspólnych wydatków.

## Uruchomienie

```bash
flutter pub get
flutter run          # tryb demo, bez logowania
```

Z logowaniem i bazą danych:

```bash
flutter run --dart-define-from-file=config/dev.json
```

Szczegóły: [docs/SUPABASE.md](docs/SUPABASE.md).

## Gdzie zmieniać wygląd

Cały wygląd jest w jednym pliku: `lib/theme/app_tokens.dart` (kolory, czcionki, rozmiary tekstu, zaokrąglenia, odstępy).
`lib/theme/app_theme.dart` buduje z niego motyw i nie trzeba go ruszać.

## Struktura

- `lib/app.dart` – aplikacja i dolny pasek z czterema zakładkami
- `lib/features/planner` – planer (na razie przykładowy plan Lizbony)
- `lib/features/map` – mapa świata i % odwiedzonego świata
- `lib/features/expenses` – rozliczenia
- `lib/features/profile` – profil podróżnika
- `lib/features/auth` – logowanie kodem z e-maila
- `lib/data` – połączenie z bazą (profil, logowanie)
- `lib/theme` – wygląd
- `supabase/migrations` – schemat bazy danych (SQL)

## Dane

- Granice krajów: [Natural Earth](https://www.naturalearthdata.com/) 1:50m (domena publiczna), przetworzone do `assets/geo/countries.json` (kod ISO, polska nazwa, obrysy zaokrąglone do 0,01°).
