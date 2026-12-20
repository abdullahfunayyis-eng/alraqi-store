-- ═══════════════════════════════════════════════════════════════════════════
-- فحص مسبق للمرحلة D — قراءة فقط (SELECT). لا يغيّر أي شيء في القاعدة.
-- يُشغَّل في SQL Editor على قاعدة الإنتاج قبل تطبيق 003..007، ثم تُرسل نتيجته للمراجعة.
-- الهدف: التأكد أن الإنتاج يطابق 001 + 002 كما في المستودع، وأن لا شيء يتعارض مع الملفات الجديدة.
-- كل صف: الفحص، المتوقع، الفعلي، والنتيجة (✅ أو ⚠️). أي ⚠️ ⇒ توقف وأرسل النتيجة قبل التطبيق.
-- ═══════════════════════════════════════════════════════════════════════════
with fn as (
  select p.proname, md5(p.prosrc) h, p.prosecdef def, array_to_string(p.proconfig, ',') cfg
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public'
), checks(n, label, expected, actual) as (
  values
  (1,  'create_order = نسخة 002 حرفياً',   '647cd27e334807756fd34cc655d0aa50', (select h from fn where proname = 'create_order')),
  (2,  'check_coupon = نسخة 002 حرفياً',   '96f2d18da1bda8e0fb2c9169dd5eafe4', (select h from fn where proname = 'check_coupon')),
  (3,  'get_catalog = نسخة 001',            'f1895043e27aaa30558a24eb63bf4ed8', (select h from fn where proname = 'get_catalog')),
  (4,  'is_admin = نسخة 001',               'a47f2e4c36d26644653422f580595a46', (select h from fn where proname = 'is_admin')),
  (5,  'normalize_sa_phone = نسخة 002',     '2f811c27d3c264eec1f5215f36a20ee0', (select h from fn where proname = 'normalize_sa_phone')),
  (6,  'دالة create_order واحدة فقط',       '1', (select count(*)::text from fn where proname = 'create_order')),
  (7,  'مخطط private غير موجود بعد',        'false', (select (count(*) > 0)::text from pg_namespace where nspname = 'private')),
  (8,  'عمود products.stock غير موجود بعد', 'false', (select (count(*) > 0)::text from information_schema.columns where table_schema = 'public' and table_name = 'products' and column_name = 'stock')),
  (9,  'RLS مفعّلة على الجداول الـ11',       '11', (select count(*)::text from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relrowsecurity
                                                     and c.relname in ('brands','categories','products','store_settings','shipping_methods','payment_methods','coupons','admin_users','orders','order_items','order_events'))),
  (10, 'عدد سياسات الجداول الـ11 (حسب 001)', '18', (select count(*)::text from pg_policies where schemaname = 'public')),
  (11, 'سياسات الحاوية الحالية',            'products_bucket_admin,products_bucket_read', (select string_agg(policyname, ',' order by policyname) from pg_policies where schemaname = 'storage' and tablename = 'objects' and policyname like 'products_bucket%')),
  (12, 'حاوية products موجودة وعامة',       'true', (select (public)::text from storage.buckets where id = 'products')),
  (13, 'طلبات قديمة تخالف قيود 003 (معلومة)', '0', (select count(*)::text from public.orders where not (
         char_length(customer_name) between 2 and 80 and phone ~ '^9665[0-9]{8}$' and char_length(city) between 2 and 60
         and char_length(street) <= 200 and char_length(national_address) <= 20 and char_length(note) <= 500
         and subtotal >= 0 and discount >= 0 and discount <= subtotal and ship_fee >= 0 and total = subtotal - discount + ship_fee))),
  (14, 'أسماء قيود 003 غير مستخدمة',        '0', (select count(*)::text from pg_constraint where conname in ('orders_customer_name_len','orders_phone_format','orders_fields_len','orders_money_consistent','order_items_size_len','products_stock_nonneg'))),
  (15, 'جداول المشرفين ليست فارغة',         '>=1', (select count(*)::text from public.admin_users)),
  (16, 'قيمة freeShipOver (معلومة)',        '(أي قيمة)', (select coalesce(nullif(value, ''), '(فارغ)') from public.store_settings where key = 'freeShipOver')),
  (17, 'ملفات حالية خارج نمط المسار الجديد (معلومة؛ لا تتأثر)', '(أي عدد)', (select count(*)::text from storage.objects where bucket_id = 'products'
         and name !~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$')),
  (18, 'أي مستخدم مسجّل ليس مشرفاً (معلومة)', '0', (select count(*)::text from auth.users u where not exists (select 1 from public.admin_users a where a.user_id = u.id)))
)
select n as "#", label as "الفحص", expected as "المتوقع", coalesce(actual, '(غير موجود)') as "الفعلي",
       case when expected like '(%' then 'ℹ️'
            when expected = '>=1' then case when actual::int >= 1 then '✅' else '⚠️' end
            when actual = expected then '✅' else '⚠️' end as "النتيجة"
from checks order by n;
