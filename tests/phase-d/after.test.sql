-- «بعد»: يثبت أن 003–007 أغلقت نقاط الضعف، وأن المتجر ولوحة الإدارة يعملان كما كانا.
-- كل شيء داخل معاملة تُلغى في النهاية.
\set ON_ERROR_STOP 1
begin;
\ir helpers.sql
update public.products set price = 259 where id = 96;     -- حذاء (مقاسات 40–45)
update public.products set price = 199 where id = 40;     -- شماغ بلا مقاسات
insert into auth.users (id, email) values ('00000000-0000-0000-0000-0000000000a1', 'admin@test'), ('00000000-0000-0000-0000-0000000000b1', 'user@test');
insert into public.admin_users (user_id, role) values ('00000000-0000-0000-0000-0000000000a1', 'owner');
insert into storage.objects (bucket_id, name) values ('products', 'p7/draft-image.jpg');

-- ═════ المهمة 1: المنتجات والمقاسات والكميات والمخزون والمبالغ ═════
set local role anon;
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"size":"99","qty":1}]}')$q$, 'invalid_size');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"39","qty":1}]}')$q$, 'invalid_size');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"qty":1}]}')$q$, 'invalid_size');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":7,"qty":1}]}')$q$, 'product_unavailable');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":97,"size":"42","qty":1}]}')$q$, 'product_not_priced');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":"abc","qty":1}]}')$q$, 'invalid_items');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":"2.5"}]}')$q$, 'invalid_items');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":0}]}')$q$, 'invalid_qty');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":21}]}')$q$, 'invalid_qty');
select pg_temp.expect_error($q$select public.create_order('[1,2]')$q$, 'invalid_payload');
select pg_temp.expect_error(format($q$select public.create_order(%L)$q$, json_build_object('name', 'عميل', 'phone', '0503000001', 'city', 'الرياض', 'ship', 'std', 'pay', 'cod', 'note', repeat('x', 17000), 'items', json_build_array(json_build_object('id', 40, 'qty', 1)))::text), 'invalid_payload');
select pg_temp.expect_error($q$select public.create_order('{"name":"<script>alert(1)</script>","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')$q$, 'invalid_name');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل 123","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')$q$, 'invalid_name');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"<b>x</b>","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')$q$, 'invalid_city');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","note":"زوروا http://spam.example","items":[{"id":40,"qty":1}]}')$q$, 'invalid_text');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","nat":"@@@@","items":[{"id":40,"qty":1}]}')$q$, 'invalid_national_address');
-- الكوبون غير الصالح يُعاد كرسالة (ولا يُرمى) حتى يُحتسب محاولة في عدّاد التخمين
select pg_temp.ok(pg_temp.order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","coupon":"X Y;--","items":[{"id":40,"qty":1}]}')->>'error' = 'invalid_coupon', 'كوبون بصيغة خاطئة مرفوض');
select pg_temp.ok(pg_temp.order('{"name":"عميل","phone":"0503000001","city":"الرياض","ship":"std","pay":"cod","coupon":"NOPE","items":[{"id":40,"qty":1}]}')->>'error' = 'invalid_coupon', 'كوبون غير موجود مرفوض');
-- طلب صحيح: السعر والخصم والشحن من الخادم، والسعر المرسل (1) يُتجاهل، والمقاس الفارغ للشماغ مقبول
select pg_temp.ok((pg_temp.order('{"name":"عبدالله السالم","phone":"0503000002","city":"الرياض","ship":"std","pay":"cod","coupon":"raqi10","nat":"rrrd 2929","items":[{"id":96,"size":"42","qty":2,"price":1},{"id":40,"size":"","qty":1,"price":1}]}')->>'total')::numeric
  = (259*2 + 199) - round((259*2 + 199) * 0.10) + 25, 'طلب صحيح: الإجمالي من الخادم (سعر + خصم 10% + شحن 25)');
reset role;
select pg_temp.ok((select national_address from public.orders where phone = '966503000002') = 'RRRD2929', 'العنوان المختصر يُحفظ موحّداً');

-- المخزون
update public.products set stock = 1 where id = 96;
set local role anon;
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل مخزون","phone":"0503000003","city":"جدة","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":2}]}')$q$, 'out_of_stock');
select pg_temp.ok(pg_temp.order('{"name":"عميل مخزون","phone":"0503000003","city":"جدة","ship":"std","pay":"cod","items":[{"id":96,"size":"43","qty":1}]}') ? 'number', 'الكمية المتوفرة تُقبل');
reset role;
select pg_temp.ok((select stock from public.products where id = 96) = 0, 'المخزون نقص إلى 0');
set local role anon;
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل آخر","phone":"0503000004","city":"جدة","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":1}]}')$q$, 'out_of_stock');
reset role;

-- حد الشحن المجاني «100.5» يُقرأ 100.5
insert into public.store_settings (key, value) values ('freeShipOver', '100.5') on conflict (key) do update set value = excluded.value;
set local role anon;
select pg_temp.ok((pg_temp.order('{"name":"عميل شحن","phone":"0503000005","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')->>'ship_fee')::numeric = 0, 'حد الشحن 100.5 يُقرأ صحيحاً');
reset role;
update public.store_settings set value = '' where key = 'freeShipOver';

-- قيود الطلبات: حتى الإدراج المباشر بمبالغ غير متسقة يُرفض
select pg_temp.expect_error($q$insert into public.orders (number, customer_name, phone, city, ship_method, ship_label, ship_fee, pay_method, pay_label, subtotal, discount, total)
  values ('T-1', 'اختبار', '966500000000', 'الرياض', 'std', 'x', 25, 'cod', 'x', 100, 0, 1)$q$, 'orders_money_consistent');

-- ═════ المهمة 2: الحدود والتكرار والسجل ═════
set local role anon;
-- التكرار: نفس الجوال ونفس المنتجات ⇒ duplicate_order (ويُسجَّل)
select pg_temp.order('{"name":"عميل تكرار","phone":"0503000010","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}');
select pg_temp.ok(pg_temp.order('{"name":"عميل تكرار","phone":"0503000010","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')->>'error' = 'duplicate_order', 'الطلب المكرر خلال 3 دقائق مرفوض');
-- الجوال: 3 طلبات مختلفة ثم الرابع مرفوض
select pg_temp.order('{"name":"عميل جوال","phone":"0503000011","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}');
select pg_temp.order('{"name":"عميل جوال","phone":"0503000011","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":2}]}');
select pg_temp.order('{"name":"عميل جوال","phone":"0503000011","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":3}]}');
select pg_temp.ok(pg_temp.order('{"name":"عميل جوال","phone":"0503000011","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":4}]}')->>'error' = 'too_many_orders', 'الطلب الرابع من نفس الجوال خلال 10 دقائق مرفوض');
-- الجهاز (IP): 5 طلبات بأرقام مختلفة ثم السادس مرفوض
set local request.headers = '{"cf-connecting-ip":"203.0.113.7","x-forwarded-for":"10.0.0.1"}';
select pg_temp.order(format('{"name":"عميل جهاز","phone":"050400000%s","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}', i)::jsonb) from generate_series(1, 5) i;
select pg_temp.ok(pg_temp.order('{"name":"عميل جهاز","phone":"0504000009","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')->>'error' = 'too_many_orders', 'الطلب السادس من نفس الجهاز بأرقام مختلفة مرفوض');
set local request.headers = '{"x-forwarded-for":"198.51.100.4, 10.0.0.1"}';
select pg_temp.ok(pg_temp.order('{"name":"عميل جهاز آخر","phone":"0504000010","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}') ? 'number', 'جهاز آخر لا يتأثر');
-- تخمين الكوبون: 40 محاولة ثم يعيد 0 حتى للكود الصحيح
select count(*) from (select public.check_coupon('GUESS' || i) from generate_series(1, 39) i) t;
select pg_temp.ok(public.check_coupon('raqi10') = 10, 'الكوبون الصحيح يعمل ضمن الحد');
select pg_temp.ok(public.check_coupon('raqi10') = 0, 'بعد 40 محاولة يتوقف التحقق من الكوبون');
-- الحد العام لفحص الكوبونات (600 / 10 دقائق للمتجر كله، من أجهزة مختلفة)
reset role;
select 600 - count(*) as coupon_need from private.rate_events where bucket = 'coupon_all' \gset
set local role anon;
select count(*) from (select set_config('request.headers', format('{"cf-connecting-ip":"10.9.%s.%s"}', i / 250, i % 250), true), public.check_coupon('G' || i)
                      from generate_series(1, :coupon_need) i) t;
select pg_temp.ok((select set_config('request.headers', '{"cf-connecting-ip":"10.99.0.1"}', true)) is not null and public.check_coupon('raqi10') = 0, 'بعد 600 فحص للمتجر كله يتوقف فحص الكوبون حتى من جهاز جديد');
reset role;
select pg_temp.ok((select count(*) from private.security_events where kind = 'coupon_global_limited') = 1, 'إيقاف الحد العام للكوبونات مسجّل مرة واحدة');
delete from private.rate_events where bucket = 'coupon_all';
set local role anon;
set local request.headers = '{"cf-connecting-ip":"203.0.113.7","x-forwarded-for":"10.0.0.1"}';
-- الزائر لا يصل للمخطط الخاص ولا للدوال الداخلية ولا للسجلات
select pg_temp.expect_error('select * from private.security_events', 'permission denied');
select pg_temp.expect_error('select * from private.rate_events', 'permission denied');
select pg_temp.expect_error($q$select private.create_order_core('{}')$q$, 'permission denied');
select pg_temp.expect_error('select * from public.admin_security_events()', 'permission denied');
select pg_temp.expect_error('select * from public.admin_audit_log()', 'permission denied');
reset role;
-- الحد العام للمتجر: 20 طلباً في الدقيقة
insert into public.orders (number, customer_name, phone, city, ship_method, ship_label, ship_fee, pay_method, pay_label, subtotal, discount, total)
  select 'BULK-' || i, 'اختبار', '96650000' || lpad(i::text, 4, '0'), 'الرياض', 'std', 'x', 25, 'cod', 'x', 100, 0, 125 from generate_series(1, 20) i;
set local role anon;
reset request.headers;
select pg_temp.ok(pg_temp.order('{"name":"عميل ضغط","phone":"0505000001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')->>'error' = 'store_busy', 'الحد العام للمتجر يعمل');
reset role;
delete from public.order_items where order_id in (select id from public.orders where number like 'BULK-%');
delete from public.orders where number like 'BULK-%';
select pg_temp.ok((select count(*) from private.security_events where kind = 'duplicate_order') = 1
              and (select count(*) from private.security_events where kind = 'too_many_orders') = 2
              and (select count(*) from private.security_events where kind = 'store_busy') = 1
              and (select count(*) from private.security_events where kind = 'coupon_rate_limited') = 1, 'كل حالات الرفض مسجّلة في السجل الأمني');
select pg_temp.ok(not exists (select 1 from private.rate_events where key !~ '^[0-9a-f]{64}$' and not (bucket = 'coupon_all' and key = 'all'))
              and not exists (select 1 from private.security_events where client !~ '^[0-9a-f]{64}$' or detail::text ~ '(9665|203\.0\.113)'), 'السجل يحفظ بصمات SHA-256 فقط، بلا أرقام جوال أو عناوين IP');
select pg_temp.ok((select count(distinct number) = count(*) from public.orders), 'أرقام الطلبات فريدة');

-- ═════ المهمة 3: الصور ═════
select pg_temp.ok((select file_size_limit = 8388608 and allowed_mime_types = array['image/jpeg','image/png','image/webp'] from storage.buckets where id = 'products'), 'الحاوية: حد 8MB وأنواع الصور الثلاثة فقط');
set local role anon;
select pg_temp.ok((select count(*) from storage.objects) = 0, 'الزائر لا يسرد ملفات الحاوية');
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('products', 'p40/1700000000000-abc.jpg')$q$, 'row-level security');
reset role;
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000b1';
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('products', 'p40/1700000000000-abc.jpg')$q$, 'row-level security');
select pg_temp.ok((select count(*) from storage.objects) = 0, 'غير المشرف لا يسرد الملفات');
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
insert into storage.objects (bucket_id, name) values ('products', 'p40/1700000000000-abc123.jpg'), ('products', 'pbrand-desar/1700000000001-x.png'), ('products', 'pnew/1700000000002-q1w2e3.webp');
select pg_temp.ok((select count(*) from storage.objects) = 4, 'المشرف يرفع بالمسار المعتمد ويرى كل الملفات');
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('products', 'p40/1700000000000-abc.html')$q$, 'row-level security');
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('products', 'p40/1700000000000-abc.svg')$q$, 'row-level security');
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('products', 'p40/1700000000000-abc.jpg.exe')$q$, 'row-level security');
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('products', '../p40/1700000000000-abc.jpg')$q$, 'row-level security');
select pg_temp.expect_error($q$insert into storage.objects (bucket_id, name) values ('other', 'p40/1700000000000-abc.jpg')$q$, 'row-level security');
-- الصور القديمة (مسار لا يطابق النمط الجديد) والجديدة: العرض والاستبدال
-- الاستبدال في لوحة الإدارة = رفع ملف جديد باسم جديد ثم تغيير رابط المنتج؛ الملف القديم لا يُحذف ولا يُنقل.
select pg_temp.ok((select count(*) from storage.objects where name = 'p7/draft-image.jpg') = 1, 'المشرف يرى الصورة القديمة (مسار قديم)');
insert into storage.objects (bucket_id, name) values ('products', 'p7/1700000000003-repl01.jpg');
update public.products set img = 'https://x.supabase.co/storage/v1/object/public/products/p7/1700000000003-repl01.jpg' where id = 7;
select pg_temp.ok((select count(*) from storage.objects where name in ('p7/draft-image.jpg', 'p7/1700000000003-repl01.jpg')) = 2, 'استبدال صورة قديمة بجديدة: الجديدة رُفعت والقديمة باقية');
-- استبدال صورة جديدة بأخرى جديدة
insert into storage.objects (bucket_id, name) values ('products', 'p7/1700000000004-repl02.webp');
update public.products set img = 'https://x.supabase.co/storage/v1/object/public/products/p7/1700000000004-repl02.webp' where id = 7;
select pg_temp.ok((select count(*) from storage.objects where name like 'p7/%') = 3, 'استبدال صورة جديدة بأخرى: لا شيء حُذف');
-- لا يمكن الكتابة فوق صورة قديمة أو نقلها إلى اسم خارج النمط (الاستبدال يتم دائماً بملف جديد)
select pg_temp.expect_error($q$update storage.objects set name = 'p7/evil.html' where name = 'p7/draft-image.jpg'$q$, 'row-level security');
select pg_temp.ok((select count(*) from storage.objects where name = 'p7/draft-image.jpg') = 1, 'نقل صورة قديمة إلى اسم خارج النمط مرفوض، وبقيت كما هي');

-- ═════ المهمة 4: الصلاحيات ═════
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000b1';
select pg_temp.expect_error('truncate public.order_events, public.order_items, public.orders', 'permission denied');
select pg_temp.expect_error('truncate public.products cascade', 'permission denied');
select pg_temp.expect_error('select * from public.admin_security_events()', 'not_admin');
select pg_temp.expect_error('select * from public.admin_audit_log()', 'not_admin');
select pg_temp.ok((select count(*) from public.orders) = 0, 'غير المشرف لا يرى الطلبات');
reset role;
set local role anon;
select pg_temp.expect_error($q$select public.normalize_sa_phone('0501234567')$q$, 'permission denied');
select pg_temp.expect_error($q$select nextval('public.order_number_seq')$q$, 'permission denied');
select pg_temp.expect_error('truncate public.products', 'permission denied');
select pg_temp.expect_error('select * from public.orders', 'permission denied');
select pg_temp.ok(jsonb_array_length(public.get_catalog()->'products') = 60, 'get_catalog يعمل للزائر كما كان');
reset role;
select pg_temp.ok((select bool_and(relrowsecurity) from pg_class where oid in (
  'public.brands'::regclass, 'public.categories'::regclass, 'public.products'::regclass, 'public.store_settings'::regclass,
  'public.shipping_methods'::regclass, 'public.payment_methods'::regclass, 'public.coupons'::regclass, 'public.admin_users'::regclass,
  'public.orders'::regclass, 'public.order_items'::regclass, 'public.order_events'::regclass)), 'RLS مفعّلة على الجداول الـ11');

-- ═════ لوحة الإدارة تعمل كما كانت + سجل التدقيق ═════
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
select pg_temp.ok((select count(*) from public.orders) > 0, 'المشرف يرى الطلبات');
update public.products set price = 265 where id = 96;
insert into public.products (slug, name, cat, status) values ('tmp-test', 'منتج تجربة', 'الأحذية', 'draft');
update public.products set slug = 'test-' || id where slug = 'tmp-test';
update public.products set status = 'archived' where slug like 'test-%';
update public.coupons set pct = 15 where code = 'RAQI10';
insert into public.store_settings (key, value) values ('whatsapp', '0500000000') on conflict (key) do update set value = excluded.value;
update public.orders set status = 'cancelled', admin_note = 'إلغاء تجربة' where phone = '966503000003';
select pg_temp.ok((select count(*) from public.admin_audit_log() where tbl = 'products' and op = 'UPDATE' and row_key = '96') >= 1
              and (select actor from public.admin_audit_log() where tbl = 'coupons' limit 1) = '00000000-0000-0000-0000-0000000000a1', 'تغييرات المشرف مسجّلة باسمه');
select pg_temp.ok((select count(*) from public.admin_security_events()) >= 5, 'المشرف يقرأ السجل الأمني');
select pg_temp.expect_error($q$update public.orders set total = 1$q$, 'permission denied');
select pg_temp.expect_error($q$delete from public.orders$q$, 'permission denied');
reset role;
select pg_temp.ok((select stock from public.products where id = 96) = 1, 'إلغاء الطلب أعاد المخزون');
select pg_temp.ok((select count(*) from public.order_events e join public.orders o on o.id = e.order_id where o.phone = '966503000003' and e.status = 'cancelled') = 1, 'تغيير الحالة مسجّل في order_events');
-- إعادة فتح الطلب الملغى تُنقص المخزون مرة أخرى
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
update public.orders set status = 'confirmed' where phone = '966503000003';
reset role;
select pg_temp.ok((select stock from public.products where id = 96) = 0, 'إعادة فتح الطلب أنقصت المخزون');


-- ═════ 007: خصوصية سجل التدقيق ═════
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000a1';
insert into public.store_settings (key, value, is_public) values ('smtp_password', 'hunter2-very-secret', false);
insert into public.store_settings (key, value, is_public) values ('payments_token', 'abc123', true);
insert into public.store_settings (key, value, is_public) values ('note_x', 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.e30.x', true);
update public.store_settings set value = 'hunter3-new-secret' where key = 'smtp_password';
update public.store_settings set value = '0511111111' where key = 'whatsapp';
select pg_temp.ok(not exists (select 1 from public.admin_audit_log() where (coalesce(old_row::text, '') || coalesce(new_row::text, '')) ~ '(hunter|abc123|eyJhbGci)'), 'لا تُسجَّل قيم الإعدادات السرية (غير عامة، أو اسمها أو قيمتها تدل على سر)');
select pg_temp.ok((select count(*) from public.admin_audit_log() where tbl = 'store_settings' and row_key = 'smtp_password' and new_row->>'value' = '[محجوب]') = 2, 'تغيير الإعداد السري مسجّل بقيمة محجوبة');
select pg_temp.ok(exists (select 1 from public.admin_audit_log() where tbl = 'store_settings' and row_key = 'whatsapp' and new_row->>'value' = '0511111111'), 'الإعدادات العامة تُسجَّل كما هي');
reset role;
select pg_temp.expect_error($q$update private.audit_log set actor = null$q$, 'audit_log_append_only');
select pg_temp.expect_error($q$delete from private.audit_log$q$, 'audit_log_append_only');
select pg_temp.expect_error($q$truncate private.audit_log$q$, 'audit_log_append_only');
set local role anon;
select pg_temp.expect_error('select * from private.audit_log', 'permission denied');
select pg_temp.expect_error('delete from private.audit_log', 'permission denied');
reset role;
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000b1';
select pg_temp.expect_error('select * from private.audit_log', 'permission denied');
select pg_temp.expect_error('delete from private.audit_log', 'permission denied');
select pg_temp.expect_error($q$select private.audit_redact('x', '{}')$q$, 'permission denied');
reset role;

rollback;
\echo 'AFTER: كل الاختبارات نجحت'
