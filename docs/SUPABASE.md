# Podłączenie Supabase (logowanie i baza danych)

Bez tych kroków aplikacja działa w trybie demo: bez logowania, z przykładowymi danymi.

## 1. Projekt

1. Załóż konto na https://supabase.com i utwórz projekt (region: Frankfurt, `eu-central-1`, najbliżej Polski i zgodnie z RODO).
2. W **Project Settings → API** skopiuj **Project URL** i klucz **anon public**. Klucz anon jest publiczny z założenia (chroni nas Row Level Security), ale nie wrzucaj do repozytorium klucza **service_role**.

## 2. Baza danych

W **SQL Editor** wklej i uruchom plik `supabase/migrations/20261204120000_etap1_profile.sql`.
Tworzy tabele `profiles`, `traveler_profiles`, `country_visits` z zasadami dostępu: każdy widzi tylko swoje dane.

## 3. Logowanie kodem z e-maila

1. **Authentication → Sign In / Providers → Email**: włączone.
2. **Authentication → Emails → Magic Link**: w treści wiadomości użyj `{{ .Token }}`, żeby przyszedł 6-cyfrowy kod, np.:

   ```html
   <h2>Twój kod do Podróżniczego</h2>
   <p>Wpisz w aplikacji: <strong>{{ .Token }}</strong></p>
   <p>Kod jest ważny przez godzinę.</p>
   ```
3. Darmowy wbudowany serwer e-maili ma niskie limity wysyłki. Przed betą podłączymy własny SMTP (np. Resend) w **Authentication → Emails → SMTP Settings**.

## 4. Uruchomienie

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://TWOJ-PROJEKT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=TWOJ_KLUCZ_ANON
```

## 5. Planer AI (funkcja `plan-trip`)

Plan układa Claude przez funkcję na serwerze `supabase/functions/plan-trip`. Klucz do AI jest tylko w sekretach Supabase, nigdy w aplikacji.

1. Załóż konto na [console.anthropic.com](https://console.anthropic.com), doładuj je (np. 5 USD) i w **Settings → Limits** ustaw miesięczny limit wydatków.
2. W **API Keys** utwórz klucz.
3. W Supabase: **Edge Functions → Secrets** dodaj `ANTHROPIC_API_KEY` z tym kluczem. Nie wklejaj go do repozytorium ani do czatu.
4. Opcjonalnie w tych samych sekretach:
   - `PLANNER_MODEL`: który model układa plany (domyślnie `claude-haiku-5-5`),
   - `PLANNER_DAILY_LIMIT`: ile planów i poprawek dziennie może zrobić jedna osoba (domyślnie 20).

Bez klucza aplikacja pokazuje komunikat „Planer AI nie jest jeszcze włączony na serwerze”.

Wdrożenie po zmianach w kodzie funkcji: `supabase functions deploy plan-trip`. Testy funkcji: `deno test` w katalogu funkcji.
