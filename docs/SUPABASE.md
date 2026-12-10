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

Aplikacja wysyła e-mail z kodem, a użytkownik wpisuje go na ekranie logowania. Link z wiadomości działa jako zapas (`pl.podrozniczy://login-callback` w aplikacji, adres strony na webie).

1. **Własny SMTP** (bez niego Supabase nie pozwala zmieniać szablonów, a limit to kilka maili na godzinę): **Authentication → Emails → SMTP Settings → Enable custom SMTP**. Do testów wystarczy Gmail: host `smtp.gmail.com`, port `587`, login = adres Gmail, hasło = [hasło do aplikacji Google](https://myaccount.google.com/apppasswords). Przed betą: własna domena + Resend.
2. **Szablony**: w **Authentication → Emails → Templates** podmień treść szablonów **Confirm signup** (pierwsze logowanie i potwierdzenie konta z hasłem), **Magic Link** (kolejne logowania) i **Reset Password** („Nie pamiętam hasła”):

   Temat: `Twój kod do Podróżniczego`

   ```html
   <h2>Twój kod do logowania</h2>
   <p style="font-size:32px;font-weight:bold;letter-spacing:6px">{{ .Token }}</p>
   <p>Wpisz go w aplikacji Podróżniczy. Kod jest ważny przez godzinę.</p>
   <p>Jeśli to nie Ty, zignoruj tę wiadomość.</p>
   ```
3. **Authentication → URL Configuration → Redirect URLs**: `pl.podrozniczy://login-callback` i adres wersji web z `/**`.
4. **Konto z hasłem**: działa od razu (Authentication → Sign In / Providers → Email). Hasło ma min. 8 znaków; nowe konto potwierdza się kodem z szablonu **Confirm signup**.
5. **Zdjęcia profilowe**: schowek `avatars` (publiczny odczyt, zapis tylko do folderu `{id użytkownika}/`, do 2 MB, JPG/PNG/WebP) zakłada migracja `20261210090000_konto_profil.sql`.

## 3a. Logowanie przez Apple i Google

Przyciski „Kontynuuj z Apple” i „Kontynuuj z Google” pokazują się same, gdy dane logowanie jest włączone
w **Authentication → Sign In / Providers**. Wyłączone logowania są w aplikacji niewidoczne. Powrót z logowania
działa przez te same adresy co link z e-maila (punkt 3.3), więc nic więcej nie trzeba dodawać.

Adres powrotu do Supabase (potrzebny przy obu): `https://ovnbxazegjwsderchrmz.supabase.co/auth/v1/callback`.

**Google (za darmo):**

1. [Google Cloud Console](https://console.cloud.google.com/) → nowy projekt, np. „Podróżniczy”.
2. **Google Auth Platform → Branding**: nazwa aplikacji, e-mail kontaktowy, logo (opcjonalnie). Odbiorcy:
   **External**. Do czasu weryfikacji przez Google zalogować się mogą tylko osoby dodane jako testerzy
   (**Audience → Test users**).
3. **Clients → Create client** → typ **Web application**. W **Authorized redirect URIs** wklej adres powrotu
   z góry. Skopiuj **Client ID** i **Client secret**.
4. Supabase: **Authentication → Sign In / Providers → Google** → włącz, wklej Client ID i Client secret, zapisz.

**Apple (wymaga konta Apple Developer, 99 USD rocznie):**

1. [Apple Developer → Identifiers](https://developer.apple.com/account/resources/identifiers/list):
   App ID `pl.podrozniczy` z włączonym **Sign in with Apple**.
2. Tamże **Services ID** (np. `pl.podrozniczy.web`), włącz **Sign in with Apple** → **Configure**: domena
   `ovnbxazegjwsderchrmz.supabase.co`, Return URL = adres powrotu z góry.
3. **Keys** → nowy klucz z **Sign in with Apple** → pobierz plik `AuthKey_….p8` i schowaj go bezpiecznie
   (nie do repozytorium).
4. Sekret wygeneruj narzędziem na stronie [Supabase: Sign in with Apple](https://supabase.com/docs/guides/auth/social-sign-in/auth-apple)
   (działa w Chrome/Firefox, nie w Safari; klucz nie opuszcza przeglądarki).
5. Supabase: **Authentication → Sign In / Providers → Apple** → włącz, wpisz Services ID i sekret.
6. **Co 6 miesięcy** trzeba wygenerować nowy sekret z tego samego pliku `.p8`, inaczej logowanie Apple przestanie
   działać. Najlepiej ustawić przypomnienie w kalendarzu.

Apple podaje imię tylko przy pierwszym logowaniu, dlatego nick i tak ustawia się na ekranie powitania.
W App Store logowanie Apple jest wymagane, jeśli aplikacja ma logowanie Google.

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

## 5a. Kursy walut (funkcja `fx-rate`)

Wydatki można wpisać w innej walucie niż waluta wyjazdu. Aplikacja pyta funkcję `supabase/functions/fx-rate` o kurs Europejskiego Banku Centralnego (przez darmowe frankfurter.dev, bez klucza i bez sekretów). Kursy z poprzednich dni zapisujemy w tabeli `fx_rates`, żeby nie pytać drugi raz. Przy wydatku zapisujemy kwotę oryginalną, walutę i kurs (`expenses.original_amount_minor`, `original_currency`, `fx_rate`), a salda liczymy w walucie wyjazdu. Kurs można poprawić ręcznie, np. na kurs z wyciągu karty.

Wydatek zapisuje RPC `add_trip_expense`. Stara `add_expense` zostaje na razie dla wcześniejszej wersji aplikacji; usuniemy ją, gdy wszyscy będą na nowej.

Wdrożenie: `supabase functions deploy fx-rate`.

Zapisany wydatek poprawia RPC `update_trip_expense` (zastępuje też podział). Budżet wyjazdu to `trips.budget_minor` w walucie wyjazdu; ustawia go każdy uczestnik przez RPC `set_trip_budget` (zwykła zmiana wyjazdu jest tylko dla właściciela).

## 5b. Usuwanie konta i polityka prywatności

Przycisk „Usuń konto” w Profilu woła funkcję `supabase/functions/delete-account`. Ona przekazuje wspólne wyjazdy innej osobie z kontem (RPC `prepare_account_deletion`, tylko dla klucza serwera), czyści adres e-mail w wierszach uczestnika, usuwa zdjęcia z `avatars/{uid}/` i usuwa użytkownika; resztę usuwa kaskada. Wiersz uczestnika zostaje z nickiem, żeby salda innych się zgadzały.

„Pobierz moje dane” kopiuje do schowka JSON z profilem, mapą, planami i wyjazdami.

Polityka prywatności to `web/privacy.html` w 7 językach aplikacji, wdrażana razem z wersją web i budowana z `tool/privacy/content.json` (patrz `tool/privacy/README.md`). Aplikacja otwiera sekcję w swoim języku. **Przed publikacją uzupełnij dane administratora, adres kontaktowy i datę** (pole `owner` w `content.json`, potem `python3 tool/privacy/build_privacy.py`) i daj ją do sprawdzenia prawnikowi. Adres strony jest w `lib/config/links.dart`; po zakupie domeny zmień go tam.

## 5c. Mail z zaproszeniem (funkcja `send-invite`)

Po dodaniu osoby z adresem e-mail aplikacja woła `supabase/functions/send-invite`, która wysyła maila z nazwą wyjazdu, nickiem i linkiem do aplikacji (po polsku albo angielsku, w języku zapraszającego). Wysyła tylko uczestnik tego wyjazdu, tylko na adres z zaproszenia, najwyżej raz na 10 minut do jednej osoby i 30 maili na dobę od jednej osoby (`trip_members.invite_sent_at`). Osobę, która jeszcze nie dołączyła, można stuknąć na liście uczestników, żeby wysłać maila ponownie albo skopiować zaproszenie.

Poczta idzie przez SMTP na porcie 465 (porty 25 i 587 są zablokowane w funkcjach Supabase). Ustaw w panelu: **Edge Functions → Secrets** (nie wklejaj tych wartości do czatu ani do repo):

- `SMTP_USER`: adres Gmail, z którego wysyłasz,
- `SMTP_PASS`: hasło aplikacji Google (to samo, co w ustawieniach SMTP logowania),
- opcjonalnie `SMTP_HOST` (domyślnie `smtp.gmail.com`), `MAIL_FROM` (np. `Podróżniczy <adres@gmail.com>`) i `APP_URL` (adres aplikacji w linku).

Bez tych sekretów funkcja odpowiada `not_configured`, a aplikacja pokazuje zaproszenie do skopiowania i wysłania samemu. Przed betą przejdziemy na domenę i Resend.

## 5d. Skan paragonów (funkcja `scan-receipt`)

Przycisk „Skanuj paragon” w nowym wydatku robi zdjęcie (albo bierze je z galerii), a funkcja `scan-receipt`
odczytuje tytuł, kwotę, walutę i kategorię. Człowiek sprawdza dane przed zapisem.

- Działa na tych samych sekretach co planer: `PLANNER_PROVIDER`, `GEMINI_API_KEY` albo `ANTHROPIC_API_KEY`.
  Nic nie trzeba dodawać. Model można zmienić sekretem `RECEIPT_MODEL`.
- Zdjęcie trafia tylko do modelu AI i nie jest nigdzie zapisywane. Tabela `receipt_scans` liczy skany
  (limit `SCAN_DAILY_LIMIT`, domyślnie 30 na dobę na osobę) i zużycie tokenów.
- Darmowy Gemini tylko do testów: Google może czytać zdjęcia, a regulamin nie pozwala używać darmowego limitu
  dla użytkowników z UE. Przed betą przełączyć na płatny model, jak w planerze.

## 5e. Lokalizacja współtowarzyszy (ekran „Gdzie jesteśmy”)

Migracja `20261211120000_lokalizacja.sql` (wgrana) tworzy tabelę `location_shares` i funkcje `start_location_sharing`, `set_location_privacy`, `stop_location_sharing` i `report_location`. Zasady:

- zgoda osobno na każdy wyjazd, na 1, 3, 7 albo 14 dni (baza pozwala najwyżej na 31), potem wygasa sama,
- tylko ostatnia pozycja, bez historii; pauza i tryb ducha od razu ją kasują, a wyłączenie usuwa cały wiersz,
- widzą ją tylko uczestnicy wyjazdu (RLS), a zmiany przychodzą na żywo przez Realtime,
- pozycja idzie tylko przy otwartej aplikacji (bez lokalizacji w tle), po przejściu ok. 75 m albo co 5 minut,
- zadanie pg_cron `location-shares-cleanup` co godzinę kasuje wygasłe zgody.

Mapa miasta korzysta z kafelków OpenStreetMap (`mapTilesUrl` w `lib/config/links.dart`). Do testów wystarczą, ale **przed betą trzeba przejść na dostawcę z darmowym limitem** (np. MapTiler albo Stadia Maps), bo zasady OpenStreetMap nie pozwalają na duży ruch z aplikacji. Opisy zgody na lokalizację, aparat i zdjęcia są w `ios/Runner/Info.plist`.

## 5f. Ciekawostki (funkcja `country-facts`, zakładka „Czy wiesz, że…”)

Migracja `20261211140000_ciekawostki.sql` (wgrana) tworzy tabelę `country_facts` ze wspólnymi ciekawostkami (kraj + język) i tabelę `fact_requests` z zużyciem modelu. Pierwsze zapytanie o kraj w danym języku pisze 6–8 ciekawostek modelem planera (te same sekrety: `PLANNER_PROVIDER`, `GEMINI_API_KEY` albo `ANTHROPIC_API_KEY`) i zapisuje je w bazie; potem aplikacja czyta je prosto z tabeli, bez kosztu. Do modelu idzie tylko kod i nazwa kraju. Opcjonalne sekrety: `FACTS_MODEL` (inny model) i `FACTS_DAILY_LIMIT` (nowe kraje na osobę na dobę, domyślnie 20).

Złą ciekawostkę poprawisz w panelu Supabase: Table Editor → `country_facts`, kolumna `facts`.

## 5g. Loty i przejazdy (funkcja `travel-search`, Travelpayouts)

Funkcja (wdrożona) podpowiada miasta i lotniska, pokazuje ceny lotów z ostatnich dni (Aviasales Data API, `prices_for_dates`) i zamienia linki do Aviasales i Omio na linki partnerskie, od których aplikacja dostaje prowizję. Pociągi i autobusy: rozkład w Mapach Google i bilety w Omio (Omio nie ma darmowego API z cenami). Do Travelpayouts idzie tylko trasa, daty i waluta.

Bez sekretów wyszukiwarka działa, ale bez cen: pokazuje przycisk „Wszystkie loty na Aviasales”, a linki są zwykłe (bez prowizji).

Żeby włączyć ceny i prowizję:

1. Załóż darmowe konto na https://www.travelpayouts.com i dodaj projekt (typ: aplikacja mobilna, opis: aplikacja do planowania podróży).
2. W **Brands** (programach) dołącz do **Aviasales** i **Omio**. Omio może wymagać akceptacji.
3. Odczytaj:
   - **API token**: Profile → API token,
   - **marker** (Twój numer partnera): Profile, pole Partner ID / marker,
   - **trs** (numer projektu): Projects, kolumna ID.
4. W Supabase: **Edge Functions → Secrets** dodaj `TRAVELPAYOUTS_TOKEN`, `TRAVELPAYOUTS_MARKER`, `TRAVELPAYOUTS_TRS`. Nie wklejaj ich do czatu ani do repo.
5. Opcjonalnie `TRAVELPAYOUTS_MARKET` (rynek danych Aviasales, np. `pl`), jeśli ceny dla tras z Polski będą ubogie.

Pełne wyszukiwanie na żywo (Aviasales Search API) Travelpayouts udostępnia dopiero od 50 tys. aktywnych użytkowników miesięcznie; do tego czasu ceny to najtańsze bilety znalezione przez innych w ostatnich 48 godzinach, a aktualną cenę widać na stronie sprzedawcy.

## 5h. Pogoda (funkcja `weather`, sekcja „Pogoda”)

Migracja `20261211160000_pogoda.sql` (wgrana) tworzy tabelę `weather_places` (moje miejsca z datami pobytu, widoczne tylko dla właściciela, najwyżej 30) oraz pamięć podręczną `weather_cache` (prognozy) i `climate_cache` (średnie miesięczne). Codziennie o 3:43 pg_cron czyści stare prognozy.

Funkcja `weather` (wdrożona) pobiera:
- prognozę na 9 dni z MET Norway (Locationforecast 2.0), z pamięcią według nagłówka `Expires`,
- średnie z wielu lat (temperatura, opady, wilgotność) z NASA POWER, zapamiętane na stałe w siatce 0,5°.

Obie usługi są darmowe i wolno ich używać komercyjnie (licencja CC BY 4.0, źródła są podane w aplikacji). Open-Meteo odpadło, bo za darmo pozwala tylko na użycie niekomercyjne.

MET Norway wymaga, żeby zapytania podpisywać nazwą aplikacji i kontaktem. Ustaw sekret `WEATHER_CONTACT` (np. adres strony aplikacji albo e-mail do spraw technicznych); bez niego funkcja wysyła samą nazwę „Podrozniczy/1.0”, co działa, ale MET może takie zapytania ograniczyć.

## 5i. Kiedy najlepiej jechać? (funkcja `best-time`)

Migracja `20261211180000_najlepszy_termin.sql` (wgrana) tworzy tabelę `season_notes` (oceny miesięcy, wspólne dla wszystkich, siatka ok. 10 km i język) oraz `season_requests` (zużycie modelu, limit nowych miejsc). Obie czyta tylko funkcja.

Funkcja `best-time` (wdrożona) przy pierwszym zapytaniu o miejsce prosi model AI o ocenę każdego miesiąca: tłok turystów, poziom cen i atrakcje (festiwale, sezonowa przyroda), plus krótką notkę. Do modelu idzie tylko nazwa miejsca i kraju. Używa tych samych sekretów co planer (`PLANNER_PROVIDER`, `GEMINI_API_KEY` albo `ANTHROPIC_API_KEY`); inny model można ustawić sekretem `BEST_TIME_MODEL`, limit nowych miejsc na osobę na dobę sekretem `BEST_TIME_DAILY_LIMIT` (domyślnie 20).

Pogodę aplikacja bierze ze średnich NASA POWER (funkcja `weather`) i sama liczy wynik miesiąca (0–10) z pogody, tłoku, cen i atrakcji; przełączniki „Lubię upał”, „Bez tłumów” i „Taniej” zmieniają wagi. Bez klucza AI ekran działa dalej i liczy tylko pogodę.

Złą ocenę poprawisz w **Table Editor → season_notes** (kolumna `notes`) albo usuniesz wiersz, wtedy funkcja napisze ją od nowa.

## 6. Wersja w przeglądarce (testy na iPhonie bez Maca)

Strona stoi na GitHub Pages w osobnym repo `podrozniczy-web` (tylko zbudowane pliki): https://wiktorialuczynska.github.io/podrozniczy-web/

1. Zbuduj: `flutter build web --release --no-web-resources-cdn --base-href /podrozniczy-web/ --dart-define-from-file=config/dev.json`.
2. Skopiuj zawartość `build/web` do repo `podrozniczy-web` (zostaw `README.md` i `.nojekyll`) i wypchnij na `main`. Pages publikuje ją w ok. 2 minuty.
3. W Supabase: **Authentication → URL Configuration**: Site URL i Redirect URLs (z `/**`) ustawione na adres strony.
4. Otwórz adres strony w Safari na iPhonie. Przez **Udostępnij → Do ekranu początkowego** dodasz ją jak aplikację.
