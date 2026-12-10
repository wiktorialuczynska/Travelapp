-- Wydatki w obcej walucie: kwota oryginalna + kurs; amount_minor zostaje w walucie wyjazdu (z niej liczymy salda).

alter table public.expenses
  add column original_amount_minor bigint check (original_amount_minor is null or original_amount_minor > 0),
  add column original_currency char(3) check (original_currency is null or original_currency ~ '^[A-Z]{3}$'),
  add column fx_rate numeric(18, 8) check (fx_rate is null or fx_rate > 0),
  add constraint expenses_original_complete check (
    (original_amount_minor is null) = (original_currency is null) and (original_currency is null) = (fx_rate is null)
  );

-- Kursy EBC (przez frankfurter.dev) zapisane przez funkcję fx-rate; tylko serwer czyta i pisze.
create table public.fx_rates (
  day date not null,
  base char(3) not null,
  quote char(3) not null,
  rate numeric(18, 8) not null check (rate > 0),
  rate_date date not null,
  fetched_at timestamptz not null default now(),
  primary key (day, base, quote)
);
alter table public.fx_rates enable row level security;
grant select, insert, update on public.fx_rates to service_role;

-- Zapis wydatku z opcjonalną walutą oryginalną. Stara add_expense zostaje, żeby wcześniejsza wersja
-- aplikacji dalej działała; usuniemy ją osobną migracją, gdy nikt już jej nie używa.
create function public.add_trip_expense(
  p_trip uuid,
  p_title text,
  p_paid_by uuid,
  p_amount_minor bigint,
  p_category text,
  p_spent_on date,
  p_shares jsonb,
  p_original_amount_minor bigint default null,
  p_original_currency text default null,
  p_fx_rate numeric default null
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
  insert into public.expenses (
    trip_id, title, paid_by, amount_minor, currency, category, spent_on,
    original_amount_minor, original_currency, fx_rate
  )
  values (
    p_trip, p_title, p_paid_by, p_amount_minor, v_currency, p_category, coalesce(p_spent_on, current_date),
    p_original_amount_minor, upper(p_original_currency), p_fx_rate
  )
  returning id into v_id;

  insert into public.expense_shares (expense_id, member_id, amount_minor)
  select v_id, (s ->> 'member_id')::uuid, (s ->> 'amount_minor')::bigint
  from jsonb_array_elements(p_shares) s;

  return v_id;
end;
$$;
revoke execute on function public.add_trip_expense(uuid, text, uuid, bigint, text, date, jsonb, bigint, text, numeric)
  from public, anon;
grant execute on function public.add_trip_expense(uuid, text, uuid, bigint, text, date, jsonb, bigint, text, numeric)
  to authenticated;
