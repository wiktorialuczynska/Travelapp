# Podłączenie Supabase (logowanie i baza danych)

Bez tych kroków aplikacja działa w trybie demo: bez logowania, z przykładowymi danymi.

## 1. Projekt

1. Załóż konto na https://supabase.com i utwórz projekt (region: Frankfurt, `eu-central-1`, najbliżej Polski i zgodnie z RODO).
2. W **Project Settings → API** skopiuj **Project URL** i klucz **anon public**. Klucz anon jest publiczny z założenia (chroni nas Row Level Security), ale nie wrzucaj do repozytorium klucza **service_role**.

## 2. Baza danych

W **SQL Editor** wklej i uruchom plik `supabase/migrations/20261204120000_etap1_profile.sql`.
Tworzy tabele `profiles`, `traveler_profiles`, `country_visits` z zasadami dostępu: każdy widzi tylko swoje dane.

## 3. Logowanie linkiem z e-maila

Na darmowej poczcie Supabase nie da się zmieniać szablonów e-maili, więc logujemy się domyślnym e-mailem z linkiem „Sign in”. Link otwiera aplikację (`pl.podrozniczy://login-callback`) i loguje automatycznie.

1. **Authentication → URL Configuration → Redirect URLs → Add URL**: `pl.podrozniczy://login-callback`.
2. Wbudowana poczta Supabase wysyła wiadomości tylko do członków zespołu projektu (Organization → Team) i ma niski limit na godzinę. Do testów wystarczy.
3. Przed betą: własna domena + darmowy SMTP (np. Resend) w **Authentication → Emails → SMTP Settings**. Wtedy można też dodać do szablonu **Magic Link** kod `{{ .Token }}`; aplikacja już obsługuje wpisanie kodu.

## 4. Uruchomienie

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://TWOJ-PROJEKT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=TWOJ_KLUCZ_ANON
```
