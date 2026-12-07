-- Funkcja wyzwalacza nie powinna być wywoływana przez API (zalecenie doradcy bezpieczeństwa Supabase).
revoke execute on function public.handle_new_user() from public, anon, authenticated;
