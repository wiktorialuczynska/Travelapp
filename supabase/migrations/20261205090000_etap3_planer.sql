-- Etap 3: planer AI. Plan podróży i jego kolejne wersje („popraw plan”).
-- Plany zapisuje tylko funkcja plan-trip na serwerze; aplikacja może je czytać i usuwać.

create table public.trip_plans (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  destination text not null check (char_length(destination) between 1 and 120),
  days int not null check (days between 1 and 14),
  start_date date,
  created_at timestamptz not null default now()
);

create table public.trip_plan_versions (
  plan_id uuid not null references public.trip_plans (id) on delete cascade,
  version int not null check (version > 0),
  -- Uwagi użytkownika, z którymi powstała ta wersja (null dla pierwszej).
  feedback text check (char_length(feedback) <= 1000),
  plan jsonb not null,
  model text not null,
  created_at timestamptz not null default now(),
  primary key (plan_id, version)
);

create index trip_plans_user_idx on public.trip_plans (user_id, created_at desc);

alter table public.trip_plans enable row level security;
alter table public.trip_plan_versions enable row level security;

create policy "Własne plany: odczyt" on public.trip_plans
  for select using ((select auth.uid()) = user_id);
create policy "Własne plany: usuwanie" on public.trip_plans
  for delete using ((select auth.uid()) = user_id);

create policy "Wersje własnych planów: odczyt" on public.trip_plan_versions
  for select using (
    exists (select 1 from public.trip_plans p where p.id = plan_id and p.user_id = (select auth.uid()))
  );

-- Dziennik wywołań AI: limit dzienny na osobę i kontrola kosztów.
-- Bez polityk RLS, więc aplikacja go nie widzi; pisze do niego tylko funkcja na serwerze.
-- Nie znika przy usunięciu planu, więc usuwanie planów nie obchodzi limitu.
create table public.planner_requests (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  model text not null,
  input_tokens int not null default 0,
  output_tokens int not null default 0,
  created_at timestamptz not null default now()
);

create index planner_requests_user_idx on public.planner_requests (user_id, created_at desc);

alter table public.planner_requests enable row level security;
