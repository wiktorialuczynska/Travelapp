-- „Kiedy najlepiej jechać?”: oceny tłoku, cen i atrakcji miesiąc po miesiącu, wspólne dla wszystkich.
-- Pisze je funkcja best-time (modelem AI) przy pierwszym zapytaniu o miejsce (siatka 0,1°) w danym języku;
-- kolejne zapytania czytają z bazy. Do modelu idzie tylko nazwa miejsca i kraju. Tylko dla funkcji.

create table public.season_notes (
  cell text not null check (cell ~ '^-?\d{1,2}\.\d,-?\d{1,3}\.\d$'),
  language text not null check (language in ('pl', 'en', 'de', 'es', 'fr', 'it', 'uk')),
  place text not null,
  notes jsonb not null check (jsonb_typeof(notes) = 'object'),
  model text not null,
  created_at timestamptz not null default now(),
  primary key (cell, language)
);

alter table public.season_notes enable row level security;
grant all on public.season_notes to service_role;

-- Zużycie modelu: limit nowych miejsc na osobę i koszty.
create table public.season_requests (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  cell text not null,
  language text not null,
  model text not null,
  input_tokens integer not null default 0,
  output_tokens integer not null default 0,
  created_at timestamptz not null default now()
);

create index season_requests_user_time_idx on public.season_requests (user_id, created_at);

alter table public.season_requests enable row level security;
grant all on public.season_requests to service_role;
