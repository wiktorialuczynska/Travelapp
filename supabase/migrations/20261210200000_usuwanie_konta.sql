-- Przygotowanie do usunięcia konta (woła je funkcja delete-account z kluczem serwera).
-- Wyjazdy, w których są inne osoby z kontem, przechodzą na pierwszą z nich, żeby nie zniknęły innym.
-- Wiersz uczestnika zostaje (z nickiem), żeby salda innych się zgadzały, ale bez adresu e-mail.
-- Resztę (profil, mapa, plany, wyjazdy tylko z gośćmi) usuwa kaskada po usunięciu użytkownika.
create function public.prepare_account_deletion(p_uid uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  update public.trips t
  set owner_id = (
    select m.user_id from public.trip_members m
    where m.trip_id = t.id and m.user_id is not null and m.user_id <> p_uid
    order by m.created_at
    limit 1
  )
  where t.owner_id = p_uid
    and exists (
      select 1 from public.trip_members m
      where m.trip_id = t.id and m.user_id is not null and m.user_id <> p_uid
    );

  update public.trip_members set invite_email = null where user_id = p_uid;
end;
$$;
revoke execute on function public.prepare_account_deletion(uuid) from public, anon, authenticated;
grant execute on function public.prepare_account_deletion(uuid) to service_role;
