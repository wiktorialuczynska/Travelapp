-- Konto: język aplikacji, nick, zdjęcie profilowe i znak, że użytkownik przeszedł powitanie.

alter table public.profiles
  add column avatar_path text,
  add column onboarded_at timestamptz,
  add constraint profiles_language_check check (language in ('pl', 'en')),
  add constraint profiles_display_name_check check (display_name is null or char_length(display_name) between 1 and 40);

-- Czy zalogowana osoba jest na jakimś wyjeździe razem z daną osobą (żeby widzieć jej nick i zdjęcie).
create function private.shares_trip_with(p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.trip_members me
    join public.trip_members other on other.trip_id = me.trip_id
    where me.user_id = (select auth.uid()) and other.user_id = p_user
  );
$$;

revoke execute on function private.shares_trip_with(uuid) from public, anon;
grant execute on function private.shares_trip_with(uuid) to authenticated;

create policy "Profil współtowarzyszy: odczyt" on public.profiles
  for select using (private.shares_trip_with(id));

-- Zdjęcia profilowe: publiczny odczyt (po adresie), zapis tylko do własnego folderu {user_id}/.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('avatars', 'avatars', true, 2097152, array['image/jpeg', 'image/png', 'image/webp']);

create policy "Zdjęcie profilowe: dodaje właściciel" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Zdjęcie profilowe: zmienia właściciel" on storage.objects
  for update to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Zdjęcie profilowe: usuwa właściciel" on storage.objects
  for delete to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Zdjęcie profilowe: właściciel widzi swoje pliki" on storage.objects
  for select to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);
