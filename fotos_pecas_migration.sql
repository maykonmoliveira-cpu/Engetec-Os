-- ENGETEC OS — fotos das peças substituídas (antes/depois)
-- Execute no SQL Editor do projeto Supabase utilizado pelo ENGETEC OS.

alter table public.ordens_servico
  add column if not exists fotos_pecas jsonb not null default '[]'::jsonb;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'os-fotos',
  'os-fotos',
  false,
  10485760,
  array['image/jpeg','image/png','image/webp','image/heic']
)
on conflict (id) do update
set public = false,
    file_size_limit = 10485760,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "os_fotos_select_own" on storage.objects;
create policy "os_fotos_select_own"
on storage.objects for select to authenticated
using (
  bucket_id = 'os-fotos'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "os_fotos_insert_own" on storage.objects;
create policy "os_fotos_insert_own"
on storage.objects for insert to authenticated
with check (
  bucket_id = 'os-fotos'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "os_fotos_update_own" on storage.objects;
create policy "os_fotos_update_own"
on storage.objects for update to authenticated
using (
  bucket_id = 'os-fotos'
  and (storage.foldername(name))[1] = auth.uid()::text
)
with check (
  bucket_id = 'os-fotos'
  and (storage.foldername(name))[1] = auth.uid()::text
);

drop policy if exists "os_fotos_delete_own" on storage.objects;
create policy "os_fotos_delete_own"
on storage.objects for delete to authenticated
using (
  bucket_id = 'os-fotos'
  and (storage.foldername(name))[1] = auth.uid()::text
);
