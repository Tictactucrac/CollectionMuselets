-- Muselets : schéma Supabase. À coller dans « SQL Editor » puis « Run ».

create table if not exists public.familles (
  id uuid primary key default gen_random_uuid(),
  type text not null default 'Marque' check (type in ('Générique','Marque','Série')),
  nom text not null,
  complete boolean not null default false,
  total_attendu int,
  notes text,
  created_at timestamptz not null default now(),
  unique (type, nom)
);

create table if not exists public.muselets (
  id uuid primary key default gen_random_uuid(),
  famille_id uuid not null references public.familles(id) on delete cascade,
  couleur text,
  numero text,
  prix numeric(8,2),
  quantite int not null default 1 check (quantite >= 1),
  classeur text,
  rangee boolean not null default false,
  cuvee text,
  date_acquisition date,
  lieu text,
  description text,
  notes text,
  photo_avant text,
  photo_arriere text,
  source_ref text unique,
  created_at timestamptz not null default now()
);
create index if not exists muselets_famille_idx on public.muselets (famille_id);

-- Accès réservé aux utilisateurs connectés (crée ton compte dans Authentication > Users).
alter table public.familles enable row level security;
alter table public.muselets enable row level security;
drop policy if exists familles_auth on public.familles;
drop policy if exists muselets_auth on public.muselets;
create policy familles_auth on public.familles for all to authenticated using (true) with check (true);
create policy muselets_auth on public.muselets for all to authenticated using (true) with check (true);

-- Photos : bucket public en lecture (les URL sont aléatoires), écriture réservée à toi.
insert into storage.buckets (id, name, public) values ('photos', 'photos', true) on conflict (id) do nothing;
drop policy if exists photos_insert on storage.objects;
drop policy if exists photos_update on storage.objects;
drop policy if exists photos_delete on storage.objects;
create policy photos_insert on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy photos_update on storage.objects for update to authenticated using (bucket_id = 'photos');
create policy photos_delete on storage.objects for delete to authenticated using (bucket_id = 'photos');
