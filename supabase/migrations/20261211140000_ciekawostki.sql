-- Zakładka „Czy wiesz, że…”: ciekawostki o krajach, wspólne dla wszystkich.
-- Pisze je funkcja country-facts (modelem AI) przy pierwszym zapytaniu o kraj w danym języku;
-- potem aplikacja czyta je prosto z tabeli. Do modelu idzie tylko kod i nazwa kraju.

create table public.country_facts (
  country char(2) not null check (country ~ '^[A-Z]{2}$'),
  language text not null check (language in ('pl', 'en', 'de', 'es', 'fr', 'it', 'uk')),
  facts jsonb not null check (jsonb_typeof(facts) = 'array'),
  model text not null,
  created_at timestamptz not null default now(),
  primary key (country, language)
);

alter table public.country_facts enable row level security;

create policy country_facts_select on public.country_facts
  for select to authenticated
  using (true);

grant select on public.country_facts to authenticated;
grant all on public.country_facts to service_role;

-- Zużycie modelu: limit nowych krajów na osobę i koszty. Tylko dla funkcji (service_role).
create table public.fact_requests (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  country char(2) not null,
  language text not null,
  model text not null,
  input_tokens integer not null default 0,
  output_tokens integer not null default 0,
  created_at timestamptz not null default now()
);

create index fact_requests_user_time_idx on public.fact_requests (user_id, created_at);

alter table public.fact_requests enable row level security;
grant all on public.fact_requests to service_role;
