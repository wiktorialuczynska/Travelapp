-- Zaproszenia na wyjazd po e-mailu: uczestnik z nickiem i adresem, bez konta (user_id = null),
-- dopóki ta osoba nie zaloguje się tym adresem i nie przyjmie zaproszenia (answer_trip_invite).

alter table public.trip_members
  add column invite_email text check (invite_email is null or invite_email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$');

create unique index trip_members_invite_idx on public.trip_members (trip_id, lower(invite_email))
  where invite_email is not null;

alter table public.trip_members
  add column invited_by uuid references auth.users (id) on delete set null default auth.uid();

-- Potwierdzony adres e-mail zalogowanej osoby (małymi literami) albo null.
create function private.my_confirmed_email()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select lower(u.email) from auth.users u
  where u.id = (select auth.uid()) and u.email_confirmed_at is not null;
$$;

revoke execute on function private.my_confirmed_email() from public, anon;
grant execute on function private.my_confirmed_email() to authenticated;

-- Zaproszenia czekające na zalogowaną osobę: nazwa wyjazdu i kto zaprosił.
create function public.my_trip_invites()
returns table (member_id uuid, trip_id uuid, trip_name text, nickname text, invited_by_name text)
language sql
stable
security definer
set search_path = ''
as $$
  select m.id, t.id, t.name, m.display_name, p.display_name
  from public.trip_members m
  join public.trips t on t.id = m.trip_id
  left join public.profiles p on p.id = m.invited_by
  where m.user_id is null
    and m.invite_email is not null
    and lower(m.invite_email) = private.my_confirmed_email()
    and not exists (
      select 1 from public.trip_members x where x.trip_id = m.trip_id and x.user_id = (select auth.uid())
    )
  order by m.created_at desc;
$$;

-- Przyjęcie (p_accept = true) albo odrzucenie zaproszenia.
-- Przyjęcie podpina konto pod uczestnika; odrzucenie zostawia gościa z nickiem, ale bez adresu.
create function public.answer_trip_invite(p_member uuid, p_accept boolean)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := (select auth.uid());
  v_email text := private.my_confirmed_email();
  v_trip uuid;
begin
  select m.trip_id into v_trip
  from public.trip_members m
  where m.id = p_member and m.user_id is null and lower(m.invite_email) = v_email;
  if v_trip is null then
    raise exception 'invite_not_found' using errcode = 'P0002';
  end if;
  if p_accept then
    if exists (select 1 from public.trip_members x where x.trip_id = v_trip and x.user_id = v_uid) then
      raise exception 'already_member' using errcode = 'P0001';
    end if;
    update public.trip_members set user_id = v_uid, invite_email = null where id = p_member;
  else
    update public.trip_members set invite_email = null where id = p_member;
  end if;
end;
$$;

revoke execute on function public.my_trip_invites() from public, anon;
revoke execute on function public.answer_trip_invite(uuid, boolean) from public, anon;
grant execute on function public.my_trip_invites() to authenticated;
grant execute on function public.answer_trip_invite(uuid, boolean) to authenticated;
