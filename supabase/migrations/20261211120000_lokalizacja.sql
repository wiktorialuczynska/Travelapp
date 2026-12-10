-- Lokalizacja współtowarzyszy na mapie (V2), za zgodą.
-- Zasady ze specyfikacji:
--   * zgoda osobno na każdy wyjazd, na wybrany czas (maks. 31 dni); potem udostępnianie samo wygasa,
--   * tylko ostatnia pozycja, bez historii tras,
--   * pauza (np. 1 h albo do jutra) i tryb ducha: wtedy pozycja jest kasowana, inni widzą tylko status,
--   * wycofanie zgody usuwa wiersz razem z pozycją,
--   * widzą ją tylko uczestnicy tego wyjazdu (RLS).
-- Zapis wyłącznie przez funkcje poniżej, żeby nikt nie wpisał pozycji za kogoś innego.

create table public.location_shares (
  trip_id uuid not null references public.trips (id) on delete cascade,
  member_id uuid not null references public.trip_members (id) on delete cascade,
  user_id uuid not null references public.profiles (id) on delete cascade,
  consented_at timestamptz not null default now(),
  expires_at timestamptz not null,
  ghost boolean not null default false,
  paused_until timestamptz,
  lat double precision check (lat between -90 and 90),
  lon double precision check (lon between -180 and 180),
  accuracy_m real check (accuracy_m >= 0),
  updated_at timestamptz,
  primary key (trip_id, member_id),
  check (expires_at > consented_at and expires_at <= consented_at + interval '31 days'),
  check ((lat is null) = (lon is null))
);

create index location_shares_user_idx on public.location_shares (user_id);

alter table public.location_shares enable row level security;

-- Odczyt: uczestnicy wyjazdu, tylko zgody, które jeszcze nie wygasły.
create policy location_shares_select on public.location_shares
  for select to authenticated
  using (private.is_trip_member(trip_id) and expires_at > now());

grant select on public.location_shares to authenticated;
grant all on public.location_shares to service_role;

-- W pauzie i w trybie ducha pozycji nie przechowujemy.
create function private.location_shares_hide()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.ghost or (new.paused_until is not null and new.paused_until > now()) then
    new.lat := null;
    new.lon := null;
    new.accuracy_m := null;
    new.updated_at := null;
  end if;
  return new;
end;
$$;

create trigger location_shares_hide
  before insert or update on public.location_shares
  for each row execute function private.location_shares_hide();

-- Włącza udostępnianie na p_hours godzin (1-744). Ponowne wywołanie odnawia zgodę i zdejmuje pauzę.
create function public.start_location_sharing(p_trip uuid, p_hours integer)
returns timestamptz
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_member uuid;
  v_expires timestamptz;
begin
  if p_hours is null or p_hours < 1 or p_hours > 744 then
    raise exception 'bad_duration';
  end if;
  select m.id into v_member
  from public.trip_members m
  where m.trip_id = p_trip and m.user_id = (select auth.uid());
  if v_member is null then
    raise exception 'not_member';
  end if;
  v_expires := now() + make_interval(hours => p_hours);
  insert into public.location_shares (trip_id, member_id, user_id, consented_at, expires_at)
  values (p_trip, v_member, (select auth.uid()), now(), v_expires)
  on conflict (trip_id, member_id) do update
    set consented_at = excluded.consented_at,
        expires_at = excluded.expires_at,
        ghost = false,
        paused_until = null;
  return v_expires;
end;
$$;

-- Pauza do p_paused_until (null = bez pauzy) i tryb ducha dla własnej zgody.
create function public.set_location_privacy(p_trip uuid, p_ghost boolean, p_paused_until timestamptz)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.location_shares s
  set ghost = coalesce(p_ghost, false),
      paused_until = case when p_paused_until > now() then p_paused_until end
  where s.trip_id = p_trip and s.user_id = (select auth.uid()) and s.expires_at > now();
  if not found then
    raise exception 'not_sharing';
  end if;
end;
$$;

-- Wycofanie zgody: usuwa wiersz razem z ostatnią pozycją.
create function public.stop_location_sharing(p_trip uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  delete from public.location_shares s
  where s.trip_id = p_trip and s.user_id = (select auth.uid());
$$;

-- Nowa pozycja telefonu: trafia do wszystkich aktywnych zgód tej osoby (bez pauzy i trybu ducha).
-- Przy okazji kasuje jej wygasłe zgody. Zwraca liczbę wyjazdów, które dostały pozycję.
create function public.report_location(p_lat double precision, p_lon double precision, p_accuracy real)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_count integer;
begin
  delete from public.location_shares s
  where s.user_id = (select auth.uid()) and s.expires_at <= now();

  update public.location_shares s
  set lat = p_lat, lon = p_lon, accuracy_m = p_accuracy, updated_at = now()
  where s.user_id = (select auth.uid())
    and not s.ghost
    and (s.paused_until is null or s.paused_until <= now());
  get diagnostics v_count = row_count;
  return v_count;
end;
$$;

revoke execute on function public.start_location_sharing(uuid, integer) from public, anon;
revoke execute on function public.set_location_privacy(uuid, boolean, timestamptz) from public, anon;
revoke execute on function public.stop_location_sharing(uuid) from public, anon;
revoke execute on function public.report_location(double precision, double precision, real) from public, anon;
grant execute on function public.start_location_sharing(uuid, integer) to authenticated;
grant execute on function public.set_location_privacy(uuid, boolean, timestamptz) to authenticated;
grant execute on function public.stop_location_sharing(uuid) to authenticated;
grant execute on function public.report_location(double precision, double precision, real) to authenticated;
revoke execute on function private.location_shares_hide() from public, anon, authenticated;

-- Zmiany na żywo (Supabase Realtime, z zasadami RLS).
alter publication supabase_realtime add table public.location_shares;

-- Co godzinę kasujemy wygasłe zgody wszystkich osób (pg_cron jest w darmowym planie).
create extension if not exists pg_cron with schema pg_catalog;

create function private.cleanup_location_shares()
returns void
language sql
security definer
set search_path = ''
as $$
  delete from public.location_shares where expires_at <= now();
$$;
revoke execute on function private.cleanup_location_shares() from public, anon, authenticated;

select cron.schedule('location-shares-cleanup', '17 * * * *', 'select private.cleanup_location_shares()');
