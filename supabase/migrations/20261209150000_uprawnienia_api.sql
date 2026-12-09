-- Uprawnienia dla Data API. W tym projekcie Supabase nowe tabele NIE dostają ich automatycznie,
-- więc bez tego aplikacja i funkcja plan-trip dostają błąd 42501 („permission denied”).
-- Najmniejsze potrzebne uprawnienia; które wiersze, nadal decyduje RLS.

grant select, update on public.profiles to authenticated;
grant select, insert, update on public.traveler_profiles to authenticated;
grant select, insert, update, delete on public.country_visits to authenticated;

-- Planer: aplikacja czyta i usuwa swoje plany, zapisuje tylko funkcja plan-trip (service_role).
grant select, delete on public.trip_plans to authenticated;
grant select on public.trip_plan_versions to authenticated;
grant select on public.traveler_profiles to service_role;
grant select, insert, delete on public.trip_plans to service_role;
grant select, insert on public.trip_plan_versions to service_role;
grant select, insert on public.planner_requests to service_role;
grant usage on sequence public.planner_requests_id_seq to service_role;

