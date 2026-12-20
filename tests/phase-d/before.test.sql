-- «قبل»: يثبت أن نقاط الضعف التي تعالجها المرحلة D موجودة في النسخة الحالية (001 + 002).
-- يُشغَّل على القاعدة قبل 003–007، ومرة أخرى بعد ملفات التراجع للتأكد أن التراجع أعاد الوضع كما كان.
\set ON_ERROR_STOP 1
begin;
\ir helpers.sql
update public.products set price = 259 where id = 96;
update public.products set price = 199 where id = 40;
insert into auth.users (id, email) values ('00000000-0000-0000-0000-0000000000b1', 'user@test');
insert into storage.objects (bucket_id, name) values ('products', 'p7/draft-image.jpg');

set local role anon;
-- 1) مقاس «99» لشماغ بلا مقاسات يُقبل ويُمسح بصمت
select pg_temp.ok((pg_temp.order('{"name":"عميل أ","phone":"0501110001","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"size":"99","qty":1}]}')->'items'->0->>'size') = '',
  'ضعف: مقاس 99 لمنتج بلا مقاسات مقبول');
-- 2) نفس الطلب مرتين متتاليتين يُقبل
select pg_temp.order('{"name":"عميل ب","phone":"0501110002","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":1}]}');
select pg_temp.ok(pg_temp.order('{"name":"عميل ب","phone":"0501110002","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":1}]}') ? 'number',
  'ضعف: الطلب المكرر مقبول');
-- 3) لا حد لكل جهاز: أرقام جوال مختلفة بلا حد
set local request.headers = '{"cf-connecting-ip":"203.0.113.9"}';
select pg_temp.order(format('{"name":"عميل ج","phone":"050222000%s","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}', i)::jsonb) from generate_series(1, 5) i;
select pg_temp.ok(true, 'ضعف: 5 طلبات من نفس الجهاز بأرقام مختلفة مقبولة');
-- 4) رقم منتج نصي ⇒ خطأ عام بدل رسالة واضحة
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501110003","city":"الرياض","ship":"std","pay":"cod","items":[{"id":"abc","qty":1}]}')$q$, 'invalid input syntax');
-- 5) الزائر يسرد ملفات الحاوية (ومنها صور المسودات)
select pg_temp.ok((select count(*) from storage.objects where bucket_id = 'products') = 1, 'ضعف: الزائر يسرد ملفات الحاوية');
-- 6) الزائر ينفّذ دالة داخلية
select pg_temp.ok(public.normalize_sa_phone('0501234567') = '966501234567', 'ضعف: الزائر ينفّذ normalize_sa_phone');
-- 7) رابط في الملاحظات مقبول
select pg_temp.ok(pg_temp.order('{"name":"عميل د","phone":"0501110004","city":"الرياض","ship":"std","pay":"cod","note":"زوروا http://spam.example","items":[{"id":40,"qty":1}]}') ? 'number',
  'ضعف: رابط في الملاحظات مقبول');
reset role;

-- 8) حد الشحن المجاني «100.5» يُقرأ 1005
update public.store_settings set value = '100.5' where key = 'freeShipOver';
insert into public.store_settings (key, value) select 'freeShipOver', '100.5' where not exists (select 1 from public.store_settings where key = 'freeShipOver');
set local role anon;
select pg_temp.ok((pg_temp.order('{"name":"عميل هـ","phone":"0501110005","city":"الرياض","ship":"std","pay":"cod","items":[{"id":40,"qty":1}]}')->>'ship_fee')::numeric = 25,
  'ضعف: حد الشحن 100.5 يُقرأ 1005 فيُحسب شحن على طلب 199');
reset role;

-- 9) مستخدم مسجّل غير مشرف يملك TRUNCATE (لا تخضع لـ RLS)
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-0000000000b1';
savepoint t;
truncate public.order_events, public.order_items, public.orders;
select pg_temp.ok(true, 'ضعف: غير المشرف نفّذ TRUNCATE على الطلبات');
rollback to savepoint t;
reset role;

-- 10) لا مخزون
select pg_temp.ok(not exists (select 1 from information_schema.columns where table_schema = 'public' and table_name = 'products' and column_name = 'stock'), 'ضعف: لا يوجد عمود مخزون');
-- 11) لا حد ولا قائمة أنواع على الحاوية
select pg_temp.ok((select file_size_limit is null and allowed_mime_types is null from storage.buckets where id = 'products'), 'ضعف: الحاوية بلا حد حجم ولا أنواع');

rollback;
\echo 'BEFORE: كل نقاط الضعف الموثّقة موجودة (11)'
