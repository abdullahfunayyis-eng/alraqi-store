-- ═══════════════════════════════════════════════════════════════════════════
-- فحص مسبق للمرحلة D — قراءة فقط. استعلام SELECT واحد لا يغيّر أي شيء في القاعدة
-- (لا INSERT ولا UPDATE ولا DELETE ولا DDL ولا استدعاء دوال تكتب).
-- يُشغَّل في SQL Editor على قاعدة الإنتاج قبل تطبيق 003..007، ثم تُرسل نتيجته كاملة للمراجعة.
-- الهدف: التأكد أن الإنتاج يطابق 001 + 002 كما في المستودع، وأن لا شيء يتعارض مع الملفات الجديدة.
--
-- النتيجة جدول واحد بأقسام:
--   1 فحوص عامة            2 تعريفات سياسات RLS (نص كل سياسة، لا عددها فقط)
--   3 صلاحيات الجداول      4 صلاحيات التسلسلات      5 صلاحيات الدوال وإعداداتها
--   6 ملفات الصور التي لا تطابق نمط المسار الجديد (بالتفصيل)
--   7 مفاتيح store_settings (دون عرض أي قيمة)
-- كل صف: المتوقع، الفعلي، والنتيجة (✅ مطابق، ⚠️ مختلف، ℹ️ معلومة). أي ⚠️ ⇒ توقف وأرسل النتيجة قبل التطبيق.
-- المتوقع في القسمين 2–5 مأخوذ حرفياً من قاعدة محلية بُنيت من 001 + 002 فقط.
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
),
-- ── 2) سياسات RLS المتوقعة: الأمر | النوع | الأدوار | شرط القراءة (USING) | شرط الكتابة (WITH CHECK)
exp_pol(tbl, pol, def) as (
  values
    ('public.admin_users', 'admin_users_self', 'SELECT | PERMISSIVE | authenticated | (user_id = auth.uid()) | '),
    ('public.brands', 'brands_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.brands', 'brands_read', 'SELECT | PERMISSIVE | public | (visible OR is_admin()) | '),
    ('public.categories', 'categories_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.categories', 'categories_read', 'SELECT | PERMISSIVE | public | true | '),
    ('public.coupons', 'coupons_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.order_events', 'order_events_admin_read', 'SELECT | PERMISSIVE | authenticated | is_admin() | '),
    ('public.order_items', 'order_items_admin_read', 'SELECT | PERMISSIVE | authenticated | is_admin() | '),
    ('public.orders', 'orders_admin_read', 'SELECT | PERMISSIVE | authenticated | is_admin() | '),
    ('public.orders', 'orders_admin_update', 'UPDATE | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.payment_methods', 'payment_methods_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.payment_methods', 'payment_read', 'SELECT | PERMISSIVE | public | (active OR is_admin()) | '),
    ('public.products', 'products_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.products', 'products_read', 'SELECT | PERMISSIVE | public | ((status = ''active''::text) OR is_admin()) | '),
    ('public.shipping_methods', 'shipping_methods_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('public.shipping_methods', 'shipping_read', 'SELECT | PERMISSIVE | public | (active OR is_admin()) | '),
    ('public.store_settings', 'settings_read', 'SELECT | PERMISSIVE | public | (is_public OR is_admin()) | '),
    ('public.store_settings', 'store_settings_admin', 'ALL | PERMISSIVE | authenticated | is_admin() | is_admin()'),
    ('storage.objects', 'products_bucket_admin', 'ALL | PERMISSIVE | authenticated | ((bucket_id = ''products''::text) AND is_admin()) | ((bucket_id = ''products''::text) AND is_admin())'),
    ('storage.objects', 'products_bucket_read', 'SELECT | PERMISSIVE | public | (bucket_id = ''products''::text) | ')
), act_pol as (
  select schemaname || '.' || tablename tbl, policyname pol,
         cmd || ' | ' || permissive || ' | ' || array_to_string(roles, ',') || ' | ' || coalesce(qual, '') || ' | ' || coalesce(with_check, '') def
  from pg_policies
  where schemaname = 'public' or (schemaname = 'storage' and tablename = 'objects')
), pol_rows as (
  -- المقارنة تتجاهل المسافات والبادئة public. (تختلف طريقة العرض حسب search_path فقط)
  select coalesce(e.tbl, a.tbl) || ' / ' || coalesce(e.pol, a.pol) label, e.def expected, a.def actual,
         case when e.pol is null and a.tbl like 'storage.%' then 'ℹ️'
              when lower(regexp_replace(replace(coalesce(e.def, '∅'), 'public.', ''), '\s+', '', 'g'))
                 = lower(regexp_replace(replace(coalesce(a.def, '∅'), 'public.', ''), '\s+', '', 'g')) then '✅' else '⚠️' end res
  from exp_pol e full join act_pol a on a.tbl = e.tbl and a.pol = e.pol
),
-- ── 3–5) الصلاحيات المتوقعة لكل دور (anon = الزائر، authenticated = أي مستخدم مسجّل، PUBLIC = الجميع)
exp_priv(kind, obj, role, privs) as (
  values
    ('تسلسل', 'order_events_id_seq', 'anon', 'UPDATE'),
    ('تسلسل', 'order_events_id_seq', 'authenticated', 'SELECT,UPDATE,USAGE'),
    ('تسلسل', 'order_items_id_seq', 'anon', 'UPDATE'),
    ('تسلسل', 'order_items_id_seq', 'authenticated', 'SELECT,UPDATE,USAGE'),
    ('تسلسل', 'order_number_seq', 'anon', 'UPDATE'),
    ('تسلسل', 'order_number_seq', 'authenticated', 'SELECT,UPDATE,USAGE'),
    ('تسلسل', 'orders_id_seq', 'anon', 'UPDATE'),
    ('تسلسل', 'orders_id_seq', 'authenticated', 'SELECT,UPDATE,USAGE'),
    ('تسلسل', 'products_id_seq', 'anon', 'UPDATE'),
    ('تسلسل', 'products_id_seq', 'authenticated', 'SELECT,UPDATE,USAGE'),
    ('جدول', 'admin_users', 'anon', '-'),
    ('جدول', 'admin_users', 'authenticated', 'REFERENCES,SELECT,TRIGGER,TRUNCATE'),
    ('جدول', 'brands', 'anon', 'REFERENCES,SELECT,TRIGGER'),
    ('جدول', 'brands', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('جدول', 'categories', 'anon', 'REFERENCES,SELECT,TRIGGER'),
    ('جدول', 'categories', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('جدول', 'coupons', 'anon', '-'),
    ('جدول', 'coupons', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('جدول', 'order_events', 'anon', '-'),
    ('جدول', 'order_events', 'authenticated', 'REFERENCES,SELECT,TRIGGER,TRUNCATE'),
    ('جدول', 'order_items', 'anon', '-'),
    ('جدول', 'order_items', 'authenticated', 'REFERENCES,SELECT,TRIGGER,TRUNCATE'),
    ('جدول', 'orders', 'anon', '-'),
    ('جدول', 'orders', 'authenticated', 'REFERENCES,SELECT,TRIGGER,TRUNCATE'),
    ('جدول', 'payment_methods', 'anon', 'REFERENCES,SELECT,TRIGGER'),
    ('جدول', 'payment_methods', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('جدول', 'products', 'anon', 'REFERENCES,SELECT,TRIGGER'),
    ('جدول', 'products', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('جدول', 'shipping_methods', 'anon', 'REFERENCES,SELECT,TRIGGER'),
    ('جدول', 'shipping_methods', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('جدول', 'store_settings', 'anon', 'REFERENCES,SELECT,TRIGGER'),
    ('جدول', 'store_settings', 'authenticated', 'DELETE,INSERT,REFERENCES,SELECT,TRIGGER,TRUNCATE,UPDATE'),
    ('دالة', 'check_coupon(text)', 'PUBLIC', '-'),
    ('دالة', 'check_coupon(text)', 'anon', 'EXECUTE'),
    ('دالة', 'check_coupon(text)', 'authenticated', 'EXECUTE'),
    ('دالة', 'create_order(jsonb)', 'PUBLIC', '-'),
    ('دالة', 'create_order(jsonb)', 'anon', 'EXECUTE'),
    ('دالة', 'create_order(jsonb)', 'authenticated', 'EXECUTE'),
    ('دالة', 'get_catalog()', 'PUBLIC', '-'),
    ('دالة', 'get_catalog()', 'anon', 'EXECUTE'),
    ('دالة', 'get_catalog()', 'authenticated', 'EXECUTE'),
    ('دالة', 'is_admin()', 'PUBLIC', '-'),
    ('دالة', 'is_admin()', 'anon', 'EXECUTE'),
    ('دالة', 'is_admin()', 'authenticated', 'EXECUTE'),
    ('دالة', 'log_order_status()', 'PUBLIC', 'EXECUTE'),
    ('دالة', 'log_order_status()', 'anon', 'EXECUTE'),
    ('دالة', 'log_order_status()', 'authenticated', 'EXECUTE'),
    ('دالة', 'normalize_sa_phone(text)', 'PUBLIC', '-'),
    ('دالة', 'normalize_sa_phone(text)', 'anon', 'EXECUTE'),
    ('دالة', 'normalize_sa_phone(text)', 'authenticated', 'EXECUTE'),
    ('دالة', 'touch_updated_at()', 'PUBLIC', 'EXECUTE'),
    ('دالة', 'touch_updated_at()', 'anon', 'EXECUTE'),
    ('دالة', 'touch_updated_at()', 'authenticated', 'EXECUTE')
), act_priv as (
  select 'جدول' kind, c.relname obj, r role,
         coalesce((select string_agg(pr, ',' order by pr) from unnest(array['SELECT','INSERT','UPDATE','DELETE','TRUNCATE','REFERENCES','TRIGGER']) pr
                   where has_table_privilege(r, c.oid, pr)), '-') privs
  from pg_class c join pg_namespace n on n.oid = c.relnamespace, unnest(array['anon','authenticated']) r
  where n.nspname = 'public' and c.relkind in ('r', 'p', 'v', 'm')
  union all
  select 'تسلسل', c.relname, r,
         coalesce((select string_agg(pr, ',' order by pr) from unnest(array['USAGE','SELECT','UPDATE']) pr
                   where has_sequence_privilege(r, c.oid, pr)), '-')
  from pg_class c join pg_namespace n on n.oid = c.relnamespace, unnest(array['anon','authenticated']) r
  where n.nspname = 'public' and c.relkind = 'S'
  union all
  select 'دالة', p.oid::regprocedure::text, r,
         case when r = 'PUBLIC' then (case when p.proacl is null or exists (select 1 from aclexplode(p.proacl) x where x.grantee = 0 and x.privilege_type = 'EXECUTE') then 'EXECUTE' else '-' end)
              else (case when has_function_privilege(r, p.oid, 'EXECUTE') then 'EXECUTE' else '-' end) end
  from pg_proc p join pg_namespace n on n.oid = p.pronamespace, unnest(array['PUBLIC','anon','authenticated']) r
  where n.nspname = 'public'
    and not exists (select 1 from pg_depend d where d.objid = p.oid and d.deptype = 'e')   -- دوال الإضافات (pgcrypto…) خارج الفحص
), priv_rows as (
  select coalesce(e.kind, a.kind) kind, coalesce(e.obj, a.obj) || ' ← ' || coalesce(e.role, a.role) label, e.privs expected, a.privs actual,
         case when e.obj is null then 'ℹ️' when e.privs = a.privs then '✅' else '⚠️' end res
  from exp_priv e full join act_priv a on a.kind = e.kind and a.obj = e.obj and a.role = e.role
), fn_cfg(proname, expected) as (
  values ('check_coupon', 'definer | search_path=public | stable'), ('create_order', 'definer | search_path=public | volatile'),
         ('get_catalog', 'definer | search_path=public | stable'), ('is_admin', 'definer | search_path=public | stable'),
         ('log_order_status', 'definer | search_path=public | volatile'), ('normalize_sa_phone', 'invoker | - | immutable'),
         ('touch_updated_at', 'invoker | - | volatile')
), fn_cfg_rows as (
  select e.proname label, e.expected,
         (select case when p.prosecdef then 'definer' else 'invoker' end || ' | ' || coalesce(array_to_string(p.proconfig, ';'), '-') || ' | '
                 || case p.provolatile when 'i' then 'immutable' when 's' then 'stable' else 'volatile' end
          from pg_proc p join pg_namespace n on n.oid = p.pronamespace where n.nspname = 'public' and p.proname = e.proname limit 1) actual
  from fn_cfg e
),
-- ── 6) ملفات حاوية products التي لا تطابق نمط المسار الجديد (لا تُحذف ولا تُنقل؛ تبقى تُعرض)
bad_files as (
  select o.name, coalesce(o.metadata->>'mimetype', '?') mime, coalesce(o.metadata->>'size', '?') size, o.created_at
  from storage.objects o
  where o.bucket_id = 'products' and o.name !~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$'
  order by o.name limit 500
), odd_files as (
  -- ملفات تطابق المسار لكن نوعها أو حجمها خارج الحدود الجديدة (معلومة: لا تتأثر، الحدود للرفع الجديد فقط)
  select o.name, coalesce(o.metadata->>'mimetype', '?') mime, coalesce(o.metadata->>'size', '?') size
  from storage.objects o
  where o.bucket_id = 'products' and o.name ~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$'
    and (coalesce(o.metadata->>'mimetype', '') not in ('image/jpeg', 'image/png', 'image/webp')
         or coalesce((o.metadata->>'size')::bigint, 0) > 8388608)
  order by o.name limit 500
),
-- ── 7) مفاتيح الإعدادات: هل يوجد إعداد غير عام أو يبدو سرياً؟ (القيمة نفسها لا تُعرض أبداً)
settings_rows as (
  select s.key label, s.is_public,
         (s.key ~* '(secret|token|passw|pwd|api[_-]?key|apikey|service[_-]?role|private|credential|jwt|smtp|webhook|signing|salt|auth)'
          or s.value ~ '(eyJ[A-Za-z0-9_-]{10,}|sb_secret_|sb_publishable_|sk_(live|test)_|pk_(live|test)_|service_role|-----BEGIN)') secretish,
         char_length(s.value) len
  from public.store_settings s
)
select * from (
  select 1 "القسم", n "#", label "الفحص", expected "المتوقع", coalesce(actual, '(غير موجود)') "الفعلي",
         case when expected like '(%' then 'ℹ️'
              when expected = '>=1' then case when actual::int >= 1 then '✅' else '⚠️' end
              when actual = expected then '✅' else '⚠️' end "النتيجة"
  from checks
  union all
  select 2, row_number() over (order by label)::int, 'سياسة RLS: ' || label, coalesce(expected, '(غير متوقعة)'), coalesce(actual, '(غير موجودة)'), res from pol_rows
  union all
  select case kind when 'جدول' then 3 when 'تسلسل' then 4 else 5 end, row_number() over (partition by kind order by label)::int,
         'صلاحية ' || kind || ': ' || label, coalesce(expected, '(غير متوقع)'), coalesce(actual, '(غير موجود)'), res from priv_rows
  union all
  select 5, 100 + row_number() over (order by label)::int, 'إعداد الدالة ' || label || ' (تنفيذ | search_path | النوع)', expected,
         coalesce(actual, '(غير موجودة)'), case when actual = expected then '✅' else '⚠️' end from fn_cfg_rows
  union all
  select 6, row_number() over (order by name)::int, 'ملف لا يطابق النمط الجديد: ' || name,
         'p<معرّف>/<رقم>-<حروف>.(jpg|jpeg|png|webp)', 'النوع ' || mime || ' | الحجم ' || size || ' | ' || coalesce(created_at::text, ''), 'ℹ️' from bad_files
  union all
  select 6, 0, 'عدد الملفات التي لا تطابق النمط الجديد (تبقى تعمل ولا تُحذف)', '0',
         (select count(*)::text from storage.objects where bucket_id = 'products' and name !~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$'),
         case when exists (select 1 from storage.objects where bucket_id = 'products' and name !~ '^p[a-z0-9-]{1,40}/[0-9]{10,16}-[a-z0-9]{1,12}\.(jpg|jpeg|png|webp)$') then 'ℹ️' else '✅' end
  union all
  select 6, 1000 + row_number() over (order by name)::int, 'ملف بنوع أو حجم خارج الحدود الجديدة: ' || name, 'jpeg/png/webp ≤ 8MB',
         'النوع ' || mime || ' | الحجم ' || size, 'ℹ️' from odd_files
  union all
  select 7, row_number() over (order by label)::int, 'إعداد المتجر: ' || label || ' (القيمة لا تُعرض)', 'عام | لا يبدو سرياً',
         case when is_public then 'عام' else 'غير عام' end || ' | ' || case when secretish then 'يبدو سرياً (سيُحجب في سجل التدقيق)' else 'لا يبدو سرياً' end
         || ' | طول القيمة ' || len,
         case when is_public and not secretish then '✅' else '⚠️' end from settings_rows
) r
order by 1, 2;
