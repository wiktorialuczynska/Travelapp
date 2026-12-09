-- Etap 4: rozliczenia wspólnych wyjazdów (jak Splitwise).
-- Kwoty w groszach (bigint), żeby nie gubić groszy przy podziale. Na razie jedna waluta na wyjazd.

create table public.trips (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  currency char(3) not null default 'PLN' check (currency ~ '^[A-Z]{3}$'),
  created_at timestamptz not null default now()
);

-- Uczestnik: osoba z kontem (user_id) albo gość bez konta (tylko imię).
create table public.trip_members (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips (id) on delete cascade,
  user_id uuid references public.profiles (id) on delete set null,
  display_name text not null check (char_length(display_name) between 1 and 40),
  created_at timestamptz not null default now(),
  unique (trip_id, user_id)
);

create table public.expenses (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips (id) on delete cascade,
  title text not null check (char_length(title) between 1 and 80),
  paid_by uuid not null references public.trip_members (id) on delete restrict,
  amount_minor bigint not null check (amount_minor > 0),
  currency char(3) not null check (currency ~ '^[A-Z]{3}$'),
  category text not null default 'other'
    check (category in ('food', 'lodging', 'transport', 'tickets', 'shopping', 'other')),
  spent_on date not null default current_date,
  created_by uuid references public.profiles (id) on delete set null default auth.uid(),
  created_at timestamptz not null default now()
);

-- Kto ile jest winien z danego wydatku. Suma części = kwota wydatku (pilnuje add_expense).
create table public.expense_shares (
  expense_id uuid not null references public.expenses (id) on delete cascade,
  member_id uuid not null references public.trip_members (id) on delete restrict,
  amount_minor bigint not null check (amount_minor >= 0),
  primary key (expense_id, member_id)
);

-- Spłata: from_member oddał to_member pieniądze.
create table public.settlements (
  id uuid primary key default gen_random_uuid(),
  trip_id uuid not null references public.trips (id) on delete cascade,
  from_member uuid not null references public.trip_members (id) on delete restrict,
  to_member uuid not null references public.trip_members (id) on delete restrict,
  amount_minor bigint not null check (amount_minor > 0),
  created_at timestamptz not null default now(),
  check (from_member <> to_member)
);

create index trip_members_trip_idx on public.trip_members (trip_id);
create index trip_members_user_idx on public.trip_members (user_id);
create index expenses_trip_idx on public.expenses (trip_id, spent_on desc);
create index expenses_paid_by_idx on public.expenses (paid_by);
create index expense_shares_member_idx on public.expense_shares (member_id);
create index settlements_trip_idx on public.settlements (trip_id);
create index settlements_from_idx on public.settlements (from_member);
create index settlements_to_idx on public.settlements (to_member);
create index trips_owner_idx on public.trips (owner_id);

-- Czy zalogowana osoba należy do wyjazdu. security definer, żeby polityki nie zapętlały się na trip_members.
-- Schemat private nie jest wystawiony w API, więc funkcji nie da się wołać z aplikacji.
create schema if not exists private;
grant usage on schema private to authenticated;

create function private.is_trip_member(p_trip uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.trip_members m where m.trip_id = p_trip and m.user_id = (select auth.uid())
  );
$$;
revoke execute on function private.is_trip_member(uuid) from public, anon;
grant execute on function private.is_trip_member(uuid) to authenticated;

-- Właściciel automatycznie zostaje pierwszym uczestnikiem.
create function public.add_trip_owner()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.trip_members (trip_id, user_id, display_name)
  values (new.id, new.owner_id, coalesce((select display_name from public.profiles where id = new.owner_id), 'Ja'));
  return new;
end;
$$;
revoke execute on function public.add_trip_owner() from public, anon, authenticated;

create trigger trips_add_owner after insert on public.trips
  for each row execute function public.add_trip_owner();

-- Ten projekt nie nadaje uprawnień automatycznie; które wiersze, decyduje RLS poniżej.
grant select, insert, update, delete on public.trips, public.trip_members, public.expenses,
  public.expense_shares, public.settlements to authenticated;

alter table public.trips enable row level security;
alter table public.trip_members enable row level security;
alter table public.expenses enable row level security;
alter table public.expense_shares enable row level security;
alter table public.settlements enable row level security;

create policy "Wyjazd: odczyt dla uczestników" on public.trips
  for select using (owner_id = (select auth.uid()) or private.is_trip_member(id));
create policy "Wyjazd: tworzy właściciel" on public.trips
  for insert with check (owner_id = (select auth.uid()));
create policy "Wyjazd: zmienia właściciel" on public.trips
  for update using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));
create policy "Wyjazd: usuwa właściciel" on public.trips
  for delete using (owner_id = (select auth.uid()));

-- Uczestnicy mogą dopisywać gości; konta dołączą później przez zaproszenie.
create policy "Uczestnicy: dostęp uczestników" on public.trip_members
  for all using (private.is_trip_member(trip_id))
  with check (private.is_trip_member(trip_id) and user_id is null);

create policy "Wydatki: dostęp uczestników" on public.expenses
  for all using (private.is_trip_member(trip_id)) with check (private.is_trip_member(trip_id));

create policy "Części: dostęp uczestników" on public.expense_shares
  for all using (
    exists (select 1 from public.expenses e where e.id = expense_id and private.is_trip_member(e.trip_id))
  ) with check (
    exists (select 1 from public.expenses e where e.id = expense_id and private.is_trip_member(e.trip_id))
  );

create policy "Spłaty: dostęp uczestników" on public.settlements
  for all using (private.is_trip_member(trip_id)) with check (private.is_trip_member(trip_id));

-- Wydatek z podziałem w jednej transakcji. Działa z uprawnieniami wołającego, więc RLS obowiązuje.
-- p_shares: [{"member_id": "...", "amount_minor": 1234}, ...]
create function public.add_expense(
  p_trip uuid,
  p_title text,
  p_paid_by uuid,
  p_amount_minor bigint,
  p_category text,
  p_spent_on date,
  p_shares jsonb
)
returns uuid
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_id uuid;
  v_sum bigint;
  v_currency char(3);
begin
  select coalesce(sum((s ->> 'amount_minor')::bigint), 0) into v_sum from jsonb_array_elements(p_shares) s;
  if v_sum <> p_amount_minor then
    raise exception 'Suma części (%) różni się od kwoty (%)', v_sum, p_amount_minor;
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_shares) s
    where not exists (
      select 1 from public.trip_members m where m.id = (s ->> 'member_id')::uuid and m.trip_id = p_trip
    )
  ) or not exists (select 1 from public.trip_members m where m.id = p_paid_by and m.trip_id = p_trip) then
    raise exception 'Uczestnik spoza wyjazdu';
  end if;

  select currency into v_currency from public.trips where id = p_trip;
  insert into public.expenses (trip_id, title, paid_by, amount_minor, currency, category, spent_on)
  values (p_trip, p_title, p_paid_by, p_amount_minor, v_currency, p_category, coalesce(p_spent_on, current_date))
  returning id into v_id;

  insert into public.expense_shares (expense_id, member_id, amount_minor)
  select v_id, (s ->> 'member_id')::uuid, (s ->> 'amount_minor')::bigint
  from jsonb_array_elements(p_shares) s;

  return v_id;
end;
$$;
revoke execute on function public.add_expense(uuid, text, uuid, bigint, text, date, jsonb) from public, anon;
grant execute on function public.add_expense(uuid, text, uuid, bigint, text, date, jsonb) to authenticated;
