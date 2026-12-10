-- Planer: język planu (polski albo angielski), żeby poprawki zostawały w tym samym języku.
alter table public.trip_plans
  add column language text not null default 'pl' check (language in ('pl', 'en'));
