-- Skan paragonów: dziennik skanów do dziennego limitu i kontroli kosztów AI.
-- Zdjęć nie zapisujemy. Tabela dostępna tylko dla funkcji scan-receipt (service_role).
create table public.receipt_scans (
  id bigint generated always as identity primary key,
  user_id uuid not null references public.profiles (id) on delete cascade,
  model text not null,
  input_tokens int not null default 0,
  output_tokens int not null default 0,
  created_at timestamptz not null default now()
);

create index receipt_scans_user_idx on public.receipt_scans (user_id, created_at desc);

alter table public.receipt_scans enable row level security;

grant select, insert on public.receipt_scans to service_role;
