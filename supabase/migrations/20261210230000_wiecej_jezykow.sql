-- Więcej języków aplikacji i planów: pl, en, de, es, fr, it, uk.
alter table public.profiles drop constraint profiles_language_check;
alter table public.profiles
  add constraint profiles_language_check check (language in ('pl', 'en', 'de', 'es', 'fr', 'it', 'uk'));

alter table public.trip_plans drop constraint trip_plans_language_check;
alter table public.trip_plans
  add constraint trip_plans_language_check check (language in ('pl', 'en', 'de', 'es', 'fr', 'it', 'uk'));
