-- ═══════════════════════════════════════════════════════════════════════════
-- فحص لاحق للمرحلة D — قراءة فقط. يُشغَّل بعد تطبيق 003..007 للتأكد أن كل تغيير موجود.
-- أي ⚠️ ⇒ أرسل النتيجة قبل أي خطوة أخرى (ويمكن التراجع بملفات supabase/rollback).
-- ═══════════════════════════════════════════════════════════════════════════
with checks(n, label, expected, actual) as (
  values
  (1,  'عمود stock موجود (فارغ لكل المنتجات)', '0', (select count(*)::text from public.products where stock is not null)),
  (2,  'قيود الطلبات الجديدة (5) وقيد المخزون', '6', (select count(*)::text from pg_constraint where conname in ('orders_customer_name_len','orders_phone_format','orders_fields_len','orders_money_consistent','order_items_size_len','products_stock_nonneg'))),
  (3,  'create_order غلاف + النواة في private', 'true', (select (to_regprocedure('public.create_order(jsonb)') is not null and to_regprocedure('private.create_order_core(jsonb)') is not null)::text)),
  (4,  'جداول private الثلاثة + سجل التدقيق', '4', (select count(*)::text from pg_tables where schemaname = 'private' and tablename in ('secrets','rate_events','security_events','audit_log'))),
  (5,  'الزائر لا يملك صلاحية على private', 'false', (select has_schema_privilege('anon', 'private', 'USAGE')::text)),
  (6,  'المستخدم المسجّل لا يملك صلاحية على private', 'false', (select has_schema_privilege('authenticated', 'private', 'USAGE')::text)),
  (7,  'الزائر يستطيع إنشاء طلب', 'true', (select has_function_privilege('anon', 'public.create_order(jsonb)', 'EXECUTE')::text)),
  (8,  'الزائر يستطيع التحقق من الكوبون', 'true', (select has_function_privilege('anon', 'public.check_coupon(text)', 'EXECUTE')::text)),
  (9,  'الزائر لا ينفّذ normalize_sa_phone', 'false', (select has_function_privilege('anon', 'public.normalize_sa_phone(text)', 'EXECUTE')::text)),
  (10, 'TRUNCATE مسحوبة من authenticated على orders', 'false', (select has_table_privilege('authenticated', 'public.orders', 'TRUNCATE')::text)),
  (11, 'TRUNCATE مسحوبة من authenticated على products', 'false', (select has_table_privilege('authenticated', 'public.products', 'TRUNCATE')::text)),
  (12, 'RLS مفعّلة على الجداول الـ11', '11', (select count(*)::text from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relrowsecurity
                                             and c.relname in ('brands','categories','products','store_settings','shipping_methods','payment_methods','coupons','admin_users','orders','order_items','order_events'))),
  (13, 'سياسات الجداول الـ11 لم تُحذف', '18', (select count(*)::text from pg_policies where schemaname = 'public')),
  (14, 'حد حجم الحاوية 8MB', '8388608', (select file_size_limit::text from storage.buckets where id = 'products')),
  (15, 'أنواع الحاوية', '{image/jpeg,image/png,image/webp}', (select allowed_mime_types::text from storage.buckets where id = 'products')),
  (16, 'سياسات الحاوية الجديدة', 'products_bucket_admin_delete,products_bucket_admin_insert,products_bucket_admin_select,products_bucket_admin_update',
        (select string_agg(policyname, ',' order by policyname) from pg_policies where schemaname = 'storage' and tablename = 'objects' and policyname like 'products_bucket%')),
  (17, 'مشغّلات سجل التدقيق على الجداول (7)', '7', (select count(*)::text from pg_trigger t join pg_class c on c.oid = t.tgrelid join pg_namespace n on n.oid = c.relnamespace
         where n.nspname = 'public' and t.tgname like 'audit_%' and not t.tgisinternal)),
  (18, 'مشغّل المخزون عند تغيير حالة الطلب', '1', (select count(*)::text from pg_trigger where tgname = 'orders_stock_on_status')),
  (19, 'الكتالوج يعمل (عدد المنتجات الظاهرة)', '(نفس العدد قبل التطبيق)', (select jsonb_array_length(public.get_catalog()->'products')::text)),
  (20, 'دالة الأقفال المرتبة موجودة', 'true', (select (to_regprocedure('private.lock_keys(text[])') is not null)::text)),
  (21, 'create_order: مهلة انتظار القفل 3s', 'true', (select (proconfig @> array['lock_timeout=3s'])::text from pg_proc where oid = to_regprocedure('public.create_order(jsonb)'))),
  (22, 'check_coupon: مهلة انتظار القفل 3s', 'true', (select (proconfig @> array['lock_timeout=3s'])::text from pg_proc where oid = to_regprocedure('public.check_coupon(text)'))),
  (23, 'سجل التدقيق للإضافة فقط (مشغّلان)', '2', (select count(*)::text from pg_trigger where tgrelid = to_regclass('private.audit_log') and tgname in ('audit_log_no_update', 'audit_log_no_truncate'))),
  (24, 'حجب القيم الحساسة في سجل التدقيق', 'true', (select (to_regprocedure('private.audit_redact(text,jsonb)') is not null)::text)),
  (25, 'الزائر والمستخدم المسجّل لا يقرآن سجل التدقيق', 'false,false', (select has_table_privilege('anon', 'private.audit_log', 'SELECT')::text || ',' || has_table_privilege('authenticated', 'private.audit_log', 'SELECT')::text)),
  (26, 'أي سر مكشوف في سجل التدقيق', '0', (select count(*)::text from private.audit_log where tbl = 'store_settings'
         and coalesce(new_row->>'value', old_row->>'value', '') ~ '(eyJ[A-Za-z0-9_-]{10,}|sb_secret_|sk_(live|test)_|service_role|-----BEGIN)'))
)
select n as "#", label as "الفحص", expected as "المتوقع", coalesce(actual, '(غير موجود)') as "الفعلي",
       case when expected like '(%' then 'ℹ️' when actual = expected then '✅' else '⚠️' end as "النتيجة"
from checks order by n;
