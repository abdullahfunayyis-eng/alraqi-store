-- تراجع 005: إعادة سياسات الحاوية كما في 001، وإزالة حد الحجم والأنواع.
-- لا يحذف أي صورة.
begin;
update storage.buckets set file_size_limit = null, allowed_mime_types = null where id = 'products';
drop policy if exists products_bucket_admin_select on storage.objects;
drop policy if exists products_bucket_admin_insert on storage.objects;
drop policy if exists products_bucket_admin_update on storage.objects;
drop policy if exists products_bucket_admin_delete on storage.objects;
drop policy if exists products_bucket_read on storage.objects;
create policy products_bucket_read on storage.objects for select using (bucket_id = 'products');
drop policy if exists products_bucket_admin on storage.objects;
create policy products_bucket_admin on storage.objects for all to authenticated
  using (bucket_id = 'products' and public.is_admin()) with check (bucket_id = 'products' and public.is_admin());
commit;
