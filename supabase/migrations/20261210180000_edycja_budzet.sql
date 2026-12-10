-- Poprawianie zapisanego wydatku i budżet wyjazdu.

-- Budżet całego wyjazdu w walucie wyjazdu (w groszach); null = bez budżetu.
alter table public.trips
  add column budget_minor bigint check (budget_minor is null or budget_minor > 0);

-- Budżet może ustawić każdy uczestnik (zwykła zmiana wyjazdu jest tylko dla właściciela).
create function public.set_trip_budget(p_trip uuid, p_budget_minor bigint)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if not private.is_trip_member(p_trip) then
    raise exception 'Nie jesteś uczestnikiem tego wyjazdu';
  end if;
  update public.trips set budget_minor = p_budget_minor where id = p_trip;
end;
$$;
revoke execute on function public.set_trip_budget(uuid, bigint) from public, anon;
grant execute on function public.set_trip_budget(uuid, bigint) to authenticated;

-- Nowa treść wydatku: kwota, kto płacił, kategoria, waluta oryginalna i podział (części zastępujemy w całości).
create function public.update_trip_expense(
  p_expense uuid,
  p_title text,
  p_paid_by uuid,
  p_amount_minor bigint,
  p_category text,
  p_shares jsonb,
  p_original_amount_minor bigint default null,
  p_original_currency text default null,
  p_fx_rate numeric default null
)
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_trip uuid;
  v_sum bigint;
begin
  select trip_id into v_trip from public.expenses where id = p_expense;
  if v_trip is null then
    raise exception 'Nie ma takiego wydatku';
  end if;
  select coalesce(sum((s ->> 'amount_minor')::bigint), 0) into v_sum from jsonb_array_elements(p_shares) s;
  if v_sum <> p_amount_minor then
    raise exception 'Suma części (%) różni się od kwoty (%)', v_sum, p_amount_minor;
  end if;
  if exists (
    select 1 from jsonb_array_elements(p_shares) s
    where not exists (
      select 1 from public.trip_members m where m.id = (s ->> 'member_id')::uuid and m.trip_id = v_trip
    )
  ) or not exists (select 1 from public.trip_members m where m.id = p_paid_by and m.trip_id = v_trip) then
    raise exception 'Uczestnik spoza wyjazdu';
  end if;

  update public.expenses set
    title = p_title,
    paid_by = p_paid_by,
    amount_minor = p_amount_minor,
    category = p_category,
    original_amount_minor = p_original_amount_minor,
    original_currency = upper(p_original_currency),
    fx_rate = p_fx_rate
  where id = p_expense;

  delete from public.expense_shares where expense_id = p_expense;
  insert into public.expense_shares (expense_id, member_id, amount_minor)
  select p_expense, (s ->> 'member_id')::uuid, (s ->> 'amount_minor')::bigint
  from jsonb_array_elements(p_shares) s;
end;
$$;
revoke execute on function public.update_trip_expense(uuid, text, uuid, bigint, text, jsonb, bigint, text, numeric)
  from public, anon;
grant execute on function public.update_trip_expense(uuid, text, uuid, bigint, text, jsonb, bigint, text, numeric)
  to authenticated;
