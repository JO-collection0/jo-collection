-- JO COLLECTION — première couche de sécurité Supabase
-- Projet : ohomrjxkqtkgvrgidusy
-- À exécuter dans Supabase Dashboard > SQL Editor.
-- Cette migration NE supprime aucune politique existante sur products/storage :
-- il faut d'abord auditer ces politiques pour ne pas casser la boutique publique.

-- 1) Espace privé pour les modules JO CONTROL CENTER.
-- Une ligne = une fiche (commande, finance, étudiant, ambassadeur ou marketing).
create table if not exists public.jo_private_records (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  module text not null check (module in ('orders','finance','students','campus','marketing')),
  data jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.jo_private_records enable row level security;
alter table public.jo_private_records force row level security;

-- Supprime uniquement les politiques JO nommées par cette migration, si elle est relancée.
drop policy if exists "jo_private_owner_select" on public.jo_private_records;
drop policy if exists "jo_private_owner_insert" on public.jo_private_records;
drop policy if exists "jo_private_owner_update" on public.jo_private_records;
drop policy if exists "jo_private_owner_delete" on public.jo_private_records;

create policy "jo_private_owner_select"
on public.jo_private_records for select to authenticated
using (owner_id = auth.uid());

create policy "jo_private_owner_insert"
on public.jo_private_records for insert to authenticated
with check (owner_id = auth.uid());

create policy "jo_private_owner_update"
on public.jo_private_records for update to authenticated
using (owner_id = auth.uid())
with check (owner_id = auth.uid());

create policy "jo_private_owner_delete"
on public.jo_private_records for delete to authenticated
using (owner_id = auth.uid());

revoke all on public.jo_private_records from anon;
revoke all on public.jo_private_records from authenticated;
grant select, insert, update, delete on public.jo_private_records to authenticated;

create index if not exists jo_private_records_owner_module_created_idx
on public.jo_private_records (owner_id, module, created_at desc);

-- 2) AUDIT AVANT DE TOUCHER AUX POLITIQUES EXISTANTES.
-- Exécutez ces SELECT et vérifiez les résultats.
-- products doit permettre SELECT public (site boutique) et écriture uniquement au propriétaire.
-- storage.objects doit permettre lecture publique uniquement pour product-images,
-- et INSERT/UPDATE/DELETE uniquement au propriétaire, dans son dossier auth.uid().
select
  schemaname, tablename, policyname, permissive, roles,
  cmd, qual, with_check
from pg_policies
where (schemaname = 'public' and tablename = 'products')
   or (schemaname = 'storage' and tablename = 'objects')
order by schemaname, tablename, policyname;

-- 3) Vérifier l'activation RLS de products.
select
  n.nspname as schema_name,
  c.relname as table_name,
  c.relrowsecurity as rls_enabled,
  c.relforcerowsecurity as rls_forced
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
where (n.nspname = 'public' and c.relname = 'products')
   or (n.nspname = 'public' and c.relname = 'jo_private_records');

-- IMPORTANT :
-- Ne placez JAMAIS la clé service_role dans le site web ou dans GitHub.
-- La clé sb_publishable est faite pour le navigateur, mais RLS doit protéger les données.
-- La connexion et le contrôle visuel de l'adresse e-mail dans le HTML ne remplacent pas RLS.
