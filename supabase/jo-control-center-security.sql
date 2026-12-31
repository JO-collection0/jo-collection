-- JO COLLECTION — durcissement sécurité Supabase
-- Projet : ohomrjxkqtkgvrgidusy
-- Ce script reflète les protections actuellement appliquées à la base de production.
-- Les identifiants ci-dessous correspondent au compte Owner JO actuel.
-- Ne jamais placer la clé service_role / sb_secret dans le navigateur.

begin;

-- 1) Table privée JO CONTROL CENTER.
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
revoke all privileges on table public.jo_private_records from anon, authenticated;
grant select, insert, update, delete on table public.jo_private_records to authenticated;

drop policy if exists "JO owner can read private records" on public.jo_private_records;
drop policy if exists "JO owner can insert private records" on public.jo_private_records;
drop policy if exists "JO owner can update private records" on public.jo_private_records;
drop policy if exists "JO owner can delete private records" on public.jo_private_records;
drop policy if exists "jo_private_owner_select" on public.jo_private_records;
drop policy if exists "jo_private_owner_insert" on public.jo_private_records;
drop policy if exists "jo_private_owner_update" on public.jo_private_records;
drop policy if exists "jo_private_owner_delete" on public.jo_private_records;

create policy "JO owner can read private records"
on public.jo_private_records for select to authenticated
using ((select auth.uid()) = owner_id);
create policy "JO owner can insert private records"
on public.jo_private_records for insert to authenticated
with check ((select auth.uid()) = owner_id);
create policy "JO owner can update private records"
on public.jo_private_records for update to authenticated
using ((select auth.uid()) = owner_id)
with check ((select auth.uid()) = owner_id);
create policy "JO owner can delete private records"
on public.jo_private_records for delete to authenticated
using ((select auth.uid()) = owner_id);

create index if not exists jo_private_records_owner_module_created_idx
on public.jo_private_records (owner_id, module, created_at desc);

-- 2) PRODUCTS: lecture publique, écriture réservée au compte Owner.
-- Description en créole pour la boutique bilingue (facultative pour les anciennes fiches).
alter table public.products add column if not exists description_ht text;
revoke all privileges on table public.products from anon, authenticated;
grant select on table public.products to anon, authenticated;
grant insert, update, delete on table public.products to authenticated;
alter table public.products enable row level security;
alter table public.products force row level security;

drop policy if exists "Public can view JO products" on public.products;
drop policy if exists "Public can view products" on public.products;
drop policy if exists "Public can view products." on public.products;
drop policy if exists "JO products are publicly readable" on public.products;
drop policy if exists "Only JO admin can insert products" on public.products;
drop policy if exists "Only admin can insert products" on public.products;
drop policy if exists "Only admin can insert products." on public.products;
drop policy if exists "Only JO admin can update products" on public.products;
drop policy if exists "Only admin can update products" on public.products;
drop policy if exists "Only admin can update products." on public.products;
drop policy if exists "Only JO admin can delete products" on public.products;
drop policy if exists "Only admin can delete products" on public.products;
drop policy if exists "Only admin can delete products." on public.products;
drop policy if exists "JO owner can insert products" on public.products;
drop policy if exists "JO owner can update products" on public.products;
drop policy if exists "JO owner can delete products" on public.products;

create policy "JO products are publicly readable"
on public.products for select to anon, authenticated
using (true);
create policy "JO owner can insert products"
on public.products for insert to authenticated
with check ((select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid);
create policy "JO owner can update products"
on public.products for update to authenticated
using ((select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid)
with check ((select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid);
create policy "JO owner can delete products"
on public.products for delete to authenticated
using ((select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid);

-- 3) STORAGE: only the current public image bucket is readable publicly.
-- Upload/update/delete remain limited to the Owner.
drop policy if exists "Only admin can delete images" on storage.objects;
drop policy if exists "Only admin can delete images 16wiy3a_0" on storage.objects;
drop policy if exists "Only admin can delete images 16wiy3a_1" on storage.objects;
drop policy if exists "Only admin can update images" on storage.objects;
drop policy if exists "Only admin can update images 16wiy3a_0" on storage.objects;
drop policy if exists "Only admin can update images 16wiy3a_1" on storage.objects;
drop policy if exists "Only admin can upload images" on storage.objects;
drop policy if exists "Only admin can upload images 16wiy3a_0" on storage.objects;
drop policy if exists "Public can view product images" on storage.objects;
drop policy if exists "Public can view product images 16wiy3a_0" on storage.objects;
drop policy if exists "Only JO admin can upload product images" on storage.objects;
drop policy if exists "Only JO admin can update product images" on storage.objects;
drop policy if exists "Only JO admin can delete product images" on storage.objects;
drop policy if exists "Public can view JO product images" on storage.objects;
drop policy if exists "Public can read JO product images" on storage.objects;
drop policy if exists "JO owner can upload product images" on storage.objects;
drop policy if exists "JO owner can update product images" on storage.objects;
drop policy if exists "JO owner can delete product images" on storage.objects;

create policy "Public can read JO product images"
on storage.objects for select to anon, authenticated
using (bucket_id = 'product-images');
create policy "JO owner can upload product images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'product-images'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);
create policy "JO owner can update product images"
on storage.objects for update to authenticated
using (
  bucket_id = 'product-images'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
)
with check (
  bucket_id = 'product-images'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);
create policy "JO owner can delete product images"
on storage.objects for delete to authenticated
using (
  bucket_id = 'product-images'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

-- 4) Future tables created by the postgres migration owner do not inherit
-- unnecessary client-side grants.
alter default privileges for role postgres in schema public
revoke all privileges on tables from anon, authenticated;

-- The helper is intentionally unavailable to API roles.
revoke execute on function public.rls_auto_enable() from public, anon, authenticated;

commit;

-- Post-deployment verification:
-- SELECT * FROM pg_policies WHERE (schemaname='public' AND tablename IN ('products','jo_private_records'))
--    OR (schemaname='storage' AND tablename='objects');
-- SELECT relname, relrowsecurity, relforcerowsecurity FROM pg_class
-- WHERE oid IN ('public.products'::regclass, 'public.jo_private_records'::regclass);
-- SELECT has_table_privilege('anon','public.products','TRUNCATE'),
--        has_table_privilege('authenticated','public.products','TRUNCATE');
