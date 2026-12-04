# Podłączenie Supabase (logowanie i baza danych)

Bez tych kroków aplikacja działa w trybie demo: bez logowania, z przykładowymi danymi.

## Stan obecny

Projekt jest już założony (plan Free, region Irlandia `eu-west-1`) i ma wgrany schemat z `supabase/migrations`.
Adres i klucz publiczny są w `config/dev.json`, więc wystarczy:

```bash
flutter run --dart-define-from-file=config/dev.json
```

Klucz w `config/dev.json` to klucz **publishable**: jest publiczny z założenia. Klucza **secret / service_role** nigdy nie wrzucamy do repozytorium.

Do zrobienia ręcznie w panelu: szablon e-maila z kodem (krok 3 poniżej).

## 1. Projekt (gdyby trzeba było zakładać od nowa)

1. Załóż konto na https://supabase.com i utwórz projekt (region: Frankfurt, `eu-central-1`, najbliżej Polski i zgodnie z RODO).
2. W **Project Settings → API** skopiuj **Project URL** i klucz **anon public**. Klucz anon jest publiczny z założenia (chroni nas Row Level Security), ale nie wrzucaj do repozytorium klucza **service_role**.

## 2. Baza danych

W **SQL Editor** uruchom po kolei pliki z `supabase/migrations`.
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
