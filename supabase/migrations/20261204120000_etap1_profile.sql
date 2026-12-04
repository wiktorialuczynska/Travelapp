-- Etap 1: profil użytkownika, profil podróżnika i mapa odwiedzonych krajów.
-- Każdy użytkownik widzi i zmienia tylko swoje dane (Row Level Security).

-- Profil konta: tworzony automatycznie przy rejestracji.
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  currency char(3) not null default 'PLN',
  language text not null default 'pl',
  created_at timestamptz not null default now()
);

-- Preferencje podróżnika, z których korzysta planer AI.
create table public.traveler_profiles (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  interests text[] not null default '{}',
  birth_year int check (birth_year between 1900 and 2100),
  style text not null default 'comfort' check (style in ('backpacker', 'comfort', 'luxury')),
  tempo int not null default 3 check (tempo between 1 and 5),
  daily_budget int not null default 250 check (daily_budget > 0),
  updated_at timestamptz not null default now()
);

-- Mapa świata: kraje odwiedzone i planowane (kod ISO 3166-1 alfa-2).
create table public.country_visits (
  user_id uuid not null references public.profiles (id) on delete cascade,
  country_code char(2) not null check (country_code ~ '^[A-Z]{2}$'),
  status text not null check (status in ('visited', 'planned')),
  year int check (year between 1900 and 2100),
  created_at timestamptz not null default now(),
  primary key (user_id, country_code)
);

alter table public.profiles enable row level security;
alter table public.traveler_profiles enable row level security;
alter table public.country_visits enable row level security;

create policy "Własny profil: odczyt" on public.profiles
  for select using ((select auth.uid()) = id);
create policy "Własny profil: zmiana" on public.profiles
  for update using ((select auth.uid()) = id);

create policy "Własne preferencje" on public.traveler_profiles
  for all using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

create policy "Własna mapa" on public.country_visits
  for all using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Przy rejestracji zakładamy profil i domyślne preferencje.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id);
  insert into public.traveler_profiles (user_id) values (new.id);
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
