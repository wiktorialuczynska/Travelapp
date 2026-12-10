-- Kiedy ostatnio wysłaliśmy maila z zaproszeniem (limit ponownych wysyłek; ustawia funkcja send-invite).
alter table public.trip_members add column invite_sent_at timestamptz;
