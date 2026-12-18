-- Run this in Supabase Dashboard -> SQL Editor -> New query.
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  description text default '',
  price text default '',
  image_url text,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.products enable row level security;

-- Everyone can view active products on the public H&H website.
create policy "Public can read active products"
on public.products for select
to anon, authenticated
using (active = true);

-- Signed-in admin users can view all products and manage them.
create policy "Admin can read all products"
on public.products for select
to authenticated
using (true);

create policy "Admin can add products"
on public.products for insert
to authenticated
with check (true);

create policy "Admin can update products"
on public.products for update
to authenticated
using (true)
with check (true);

create policy "Admin can delete products"
on public.products for delete
to authenticated
using (true);

-- Create a public image bucket. Only authenticated users may upload/delete.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('product-images', 'product-images', true, 5242880, array['image/jpeg','image/png','image/webp'])
on conflict (id) do nothing;

create policy "Public can view product images"
on storage.objects for select
to anon, authenticated
using (bucket_id = 'product-images');

create policy "Admin can upload product images"
on storage.objects for insert
to authenticated
with check (bucket_id = 'product-images');

create policy "Admin can update product images"
on storage.objects for update
to authenticated
using (bucket_id = 'product-images')
with check (bucket_id = 'product-images');

create policy "Admin can delete product images"
on storage.objects for delete
to authenticated
using (bucket_id = 'product-images');
