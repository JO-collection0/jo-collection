-- JO COLLECTION public gallery
-- Public visitors can read published items only. Only the JO Owner can manage records and images.
-- The gallery image bucket is public for displaying approved images on the storefront.
create table if not exists public.jo_gallery_items (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete cascade,
  image_path text not null unique,
  title text not null default '' check (char_length(title) <= 120),
  caption text not null default '' check (char_length(caption) <= 400),
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.jo_gallery_items enable row level security;
alter table public.jo_gallery_items force row level security;

revoke all on public.jo_gallery_items from anon, authenticated;
grant select on public.jo_gallery_items to anon, authenticated;
grant insert, update, delete on public.jo_gallery_items to authenticated;

create policy "Public can read published JO gallery items"
on public.jo_gallery_items for select to anon, authenticated
using (is_published = true);

create policy "JO owner can read all gallery items"
on public.jo_gallery_items for select to authenticated
using (
  owner_id = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

create policy "JO owner can insert gallery items"
on public.jo_gallery_items for insert to authenticated
with check (
  owner_id = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

create policy "JO owner can update gallery items"
on public.jo_gallery_items for update to authenticated
using (
  owner_id = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
)
with check (
  owner_id = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

create policy "JO owner can delete gallery items"
on public.jo_gallery_items for delete to authenticated
using (
  owner_id = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('jo-gallery', 'jo-gallery', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do update
set public = excluded.public,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

create policy "JO owner can upload gallery images"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'jo-gallery'
  and (storage.foldername(name))[1] = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

create policy "JO owner can list gallery images"
on storage.objects for select to authenticated
using (
  bucket_id = 'jo-gallery'
  and (storage.foldername(name))[1] = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);

create policy "JO owner can delete gallery images"
on storage.objects for delete to authenticated
using (
  bucket_id = 'jo-gallery'
  and (storage.foldername(name))[1] = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'
  and (select auth.uid()) = '542573ac-581d-4bc3-a4c6-9a53cbe1a030'::uuid
);
