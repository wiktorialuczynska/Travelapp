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

## 5. Planer AI (funkcja `plan-trip`)

Plan układa AI przez funkcję na serwerze `supabase/functions/plan-trip`. Klucze do AI są tylko w sekretach Supabase, nigdy w aplikacji. Na czas testów działa darmowy Google Gemini; przed udostępnieniem aplikacji ludziom przełączamy się na płatny model.

### Teraz: darmowy Gemini (tylko do testów)

1. Wejdź na [aistudio.google.com](https://aistudio.google.com), zaloguj się kontem Google i kliknij **Get API key → Create API key**. Karta nie jest potrzebna.
2. W Supabase: **Edge Functions → Secrets** dodaj `GEMINI_API_KEY` z tym kluczem. Nie wklejaj go do repozytorium ani do czatu.

Ograniczenia darmowego Gemini:
- Google może czytać i wykorzystywać zapytania do ulepszania swoich modeli, dlatego nie wpisuj w uwagach do planu danych osobowych.
- Regulamin Gemini API zabrania udostępniania aplikacji z darmowym limitem użytkownikom w UE. Przed betą trzeba przejść na płatny plan (Gemini albo Claude).
- Limity dzienne są niskie; po ich przekroczeniu aplikacja pokaże „Planer jest teraz zajęty”.

### Później: Claude (płatny)

1. Załóż konto na [console.anthropic.com](https://console.anthropic.com), doładuj je (np. 5 USD) i ustaw miesięczny limit wydatków.
2. Utwórz klucz API i dodaj go w sekretach jako `ANTHROPIC_API_KEY`.
3. Dodaj sekret `PLANNER_PROVIDER` = `anthropic`.

### Pozostałe ustawienia (sekrety, opcjonalnie)

- `PLANNER_PROVIDER`: `gemini` (domyślnie) albo `anthropic`.
- `PLANNER_MODEL`: konkretny model; domyślnie `gemini-3.8-flash` albo `claude-haiku-5-5`.
- `PLANNER_DAILY_LIMIT`: ile planów i poprawek dziennie może zrobić jedna osoba (domyślnie 20).

Bez klucza aplikacja pokazuje komunikat „Planer AI nie jest jeszcze włączony na serwerze”.

Wdrożenie po zmianach w kodzie funkcji: `supabase functions deploy plan-trip`. Testy funkcji: `deno test --allow-env` w katalogu funkcji.

## 6. Wersja w przeglądarce (testy na iPhonie bez Maca)

1. Zbuduj: `flutter build web --release --no-web-resources-cdn --dart-define-from-file=config/dev.json`.
2. Wejdź na [app.netlify.com/drop](https://app.netlify.com/drop) i przeciągnij folder `build/web`. Załóż darmowe konto, żeby strona nie zniknęła.
3. W Supabase: **Authentication → URL Configuration → Redirect URLs** dodaj adres strony z Netlify z `/**` na końcu, np. `https://twoja-strona.netlify.app/**`.
4. Otwórz adres strony w Safari na iPhonie. Przez **Udostępnij → Do ekranu początkowego** dodasz ją jak aplikację.

Link logowania wraca na tę samą stronę, z której wysłano e-mail, więc maila otwórz w tym samym telefonie.
