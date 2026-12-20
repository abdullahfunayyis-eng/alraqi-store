-- ═══════════════════════════════════════════════════════════════════════════
-- 005_storage_hardening.sql — حماية رفع الصور في حاوية products
-- المرحلة D، المهمة 3. مستقل عن 003 و004.
--
-- السبب:
--   • الحاوية بلا حد حجم ولا قائمة أنواع، فالحماية كلها في المتصفح (admin.js) ويمكن تجاوزها.
--   • سياسة المشرف «for all» تسمح برفع أي اسم ملف وأي امتداد (مثل .html أو .svg أو .exe).
--   • سياسة القراءة العامة تسمح لأي زائر بسرد كل الملفات (ومنها صور المسودات).
--     عرض الصور لا يحتاجها: الحاوية عامة والصور تُعرض بالرابط العام مباشرة.
--
-- ما يغيّره:
--   • storage.buckets: حد 8 ميجابايت، والأنواع المسموحة: image/jpeg و image/png و image/webp فقط
--     (يرفضها خادم Supabase Storage قبل الحفظ، أياً كان من يرفع).
--   • سياسات storage.objects للحاوية products:
--       - السرد والقراءة عبر API: للمشرف فقط (الرابط العام للصورة يبقى يعمل للجميع).
--       - الرفع والتعديل: للمشرف، وبمسار وامتداد محددين فقط: p<معرّف>/<رقم>-<حروف>.(jpg|jpeg|png|webp)
--       - الحذف: للمشرف (كما كان).
--   • فحص توقيع الملف الفعلي (أول بايتات الصورة) يتم في admin.js قبل الرفع، لأن Storage لا يفحص
--     محتوى الملف؛ يقارن النوع المُعلَن بنوع الحاوية. انظر SECURITY_CHANGES.md.
--
-- التأثير على البيانات: لا حذف ولا نقل لأي صورة. الصور الحالية تبقى بروابطها.
--   الحد والأنواع تُطبَّق على الرفع الجديد فقط.
-- الجداول المتأثرة: storage.buckets (صف products)، سياسات storage.objects.
-- التراجع: supabase/rollback/005_down.sql
-- ═══════════════════════════════════════════════════════════════════════════

begin;

update storage.buckets
   set public = true,
       file_size_limit = 8388608,
       allowed_mime_types = array['image/jpeg', 'image/png', 'image/webp']
 where id = 'products';

drop policy if exists products_bucket_read on storage.objects;
drop policy if exists products_bucket_admin on storage.objects;
drop policy if exists products_bucket_admin_select on storage.objects;
drop policy if exists products_bucket_admin_insert on storage.objects;
drop policy if exists products_bucket_admin_update on storage.objects;
drop policy if exists products_bucket_admin_delete on storage.objects;

create policy products_bucket_admin_select on storage.objects for select to authenticated
  using (bucket_id = 'products' and public.is_admin());

create policy products_bucket_admin_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'products' and public.is_admin()
              and name ~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$');

create policy products_bucket_admin_update on storage.objects for update to authenticated
  using (bucket_id = 'products' and public.is_admin())
  with check (bucket_id = 'products' and public.is_admin()
              and name ~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$');

create policy products_bucket_admin_delete on storage.objects for delete to authenticated
  using (bucket_id = 'products' and public.is_admin());

commit;
