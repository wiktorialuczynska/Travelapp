-- Pogoda w miejscach, w których będę: moja lista miejsc (z datami) i pamięć podręczna danych pogodowych.
-- Prognozę (MET Norway, do 9 dni) i średnie klimatyczne (NASA POWER) pobiera funkcja weather;
-- obie licencje to CC BY 4.0 (wolno komercyjnie, z podaniem źródła).

create table public.weather_places (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references public.profiles (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  country text not null default '' check (char_length(country) <= 80),
  lat double precision not null check (lat between -90 and 90),
  lon double precision not null check (lon between -180 and 180),
  start_date date,
  end_date date,
  created_at timestamptz not null default now(),
  check (end_date is null or start_date is null or end_date >= start_date)
);

create index weather_places_user_idx on public.weather_places (user_id, created_at);

alter table public.weather_places enable row level security;

create policy weather_places_own on public.weather_places
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

grant select, insert, update, delete on public.weather_places to authenticated;
grant all on public.weather_places to service_role;

-- Najwyżej 30 miejsc na osobę.
create or replace function private.weather_places_limit() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
  if (select count(*) from public.weather_places where user_id = new.user_id) >= 30 then
    raise exception 'weather_places_limit' using errcode = 'P0001';
  end if;
  return new;
end;
$$;

revoke execute on function private.weather_places_limit() from public, anon, authenticated;

create trigger weather_places_limit before insert on public.weather_places
  for each row execute function private.weather_places_limit();

-- Prognozy: klucz = współrzędne zaokrąglone do 0,01°; MET Norway każe nie pytać przed czasem z nagłówka Expires.
create table public.weather_cache (
  key text primary key,
  payload jsonb not null,
  expires_at timestamptz not null,
  last_modified text,
  updated_at timestamptz not null default now()
);

alter table public.weather_cache enable row level security;
grant all on public.weather_cache to service_role;

-- Średnie klimatyczne z wielu lat się nie zmieniają: siatka 0,5°, trzymamy na stałe.
create table public.climate_cache (
  lat numeric(5, 1) not null,
  lon numeric(5, 1) not null,
  payload jsonb not null,
  created_at timestamptz not null default now(),
  primary key (lat, lon)
);

alter table public.climate_cache enable row level security;
grant all on public.climate_cache to service_role;

-- Stare prognozy sprzątamy raz na dobę.
create or replace function private.cleanup_weather_cache() returns void
language sql security definer set search_path = '' as $$
  delete from public.weather_cache where expires_at < now() - interval '2 days';
$$;

revoke execute on function private.cleanup_weather_cache() from public, anon, authenticated;

select cron.schedule('weather-cache-cleanup', '43 3 * * *', 'select private.cleanup_weather_cache()');
