-- اختبارات الصلاحيات وإنشاء الطلب على قاعدة محلية (بعد الملفات: stub ← 001 ← 002 ← seed).
-- كل الاختبارات داخل معاملة تُلغى في النهاية، فلا تبقى أي بيانات تجريبية.
-- التشغيل: psql -v ON_ERROR_STOP=1 -d <db> -f tests/supabase-rls.test.sql
\set ON_ERROR_STOP 1
begin;

-- تجهيز: سعر تجريبي لمنتجين نشطين، ومستخدمان (مشرف وغير مشرف)
update public.products set price = 259, old_price = 299 where id = 96;
update public.products set price = 199 where id = 40;
insert into auth.users (id, email) values ('00000000-0000-0000-0000-00000000000a', 'admin@test'), ('00000000-0000-0000-0000-00000000000b', 'user@test');
insert into public.admin_users (user_id, role) values ('00000000-0000-0000-0000-00000000000a', 'owner');

-- الرفض إما خطأ مرمي، أو (منذ المرحلة D للكوبون غير الصالح) رد {"error": "..."} يحتوي الرمز نفسه
create function pg_temp.expect_error(sql text, needle text) returns void language plpgsql as $$
declare r text;
begin
  begin execute sql into r; exception when others then
    if position(needle in sqlerrm) = 0 then raise exception 'FAIL: % → خطأ غير متوقع: %', sql, sqlerrm; end if;
    raise notice 'ok (رُفض كما يجب): %', left(sql, 70); return;
  end;
  if r is not null and r ~ '^\{' and r::jsonb ->> 'error' = needle then
    raise notice 'ok (رُفض برسالة): %', left(sql, 70); return;
  end if;
  raise exception 'FAIL: كان يجب أن يُرفض: %', sql;
end $$;
create function pg_temp.ok(cond boolean, label text) returns void language plpgsql as $$
begin if not cond then raise exception 'FAIL: %', label; end if; raise notice 'ok: %', label; end $$;
grant execute on function pg_temp.expect_error(text, text), pg_temp.ok(boolean, text) to anon, authenticated;

-- ── الزائر ──
set local role anon;
select pg_temp.ok((select count(*) from public.products) = 60, 'الزائر يرى 60 منتجاً نشطاً فقط');
select pg_temp.ok(not exists (select 1 from public.products where status <> 'active'), 'الزائر لا يرى المسودات');
select pg_temp.ok(jsonb_array_length(public.get_catalog()->'products') = 60, 'get_catalog يعيد المنتجات النشطة فقط');
select pg_temp.ok(public.check_coupon('raqi10') = 10 and public.check_coupon('X') = 0, 'التحقق من الكوبون دون كشف القائمة');
select pg_temp.expect_error('select * from public.orders', 'permission denied');
select pg_temp.expect_error('select * from public.order_items', 'permission denied');
select pg_temp.expect_error('select * from public.coupons', 'permission denied');
select pg_temp.expect_error('select * from public.admin_users', 'permission denied');
select pg_temp.expect_error($q$update public.products set price = 1 where id = 96$q$, 'permission denied');
select pg_temp.expect_error($q$insert into public.orders (number) values ('x')$q$, 'permission denied');

-- إنشاء طلب: السعر من القاعدة وليس من المتصفح (السعر المرسل 1 يُتجاهل)
select pg_temp.ok(
  (public.create_order('{"name":"عميل تجربة","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","coupon":"raqi10",
     "items":[{"id":96,"size":"42","qty":2,"price":1},{"id":40,"qty":1}]}'::jsonb) ->> 'total')::numeric
  = (259*2 + 199) - round((259*2 + 199) * 0.10) + 25,
  'الإجمالي محسوب على الخادم (سعر + خصم 10% + شحن 25)');
select pg_temp.expect_error($q$select public.create_order('{"name":"س","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":1}]}')$q$, 'invalid_name');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"12345","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":1}]}')$q$, 'invalid_phone');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"39","qty":1}]}')$q$, 'invalid_size');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"qty":1}]}')$q$, 'invalid_size');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[{"id":7,"qty":1}]}')$q$, 'product_unavailable');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[{"id":97,"size":"42","qty":1}]}')$q$, 'product_not_priced');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[{"id":96,"size":"42","qty":50}]}')$q$, 'invalid_qty');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","coupon":"FAKE","items":[{"id":96,"size":"42","qty":1}]}')$q$, 'invalid_coupon');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"drone","pay":"cod","items":[{"id":96,"size":"42","qty":1}]}')$q$, 'invalid_shipping');
select pg_temp.expect_error($q$select public.create_order('{"name":"عميل","phone":"0501234567","city":"الرياض","ship":"std","pay":"cod","items":[]}')$q$, 'invalid_items');
select pg_temp.ok(public.create_order('{"name":"عميل ثان","phone":"+966 55 000 0000","city":"جدة","ship":"pickup","pay":"agree","items":[{"id":40,"qty":1}]}'::jsonb) ->> 'number' ~ '^RQ-\d{4}-\d{6}$', 'رقم الطلب بصيغة RQ-السنة-تسلسل');
reset role;

-- ── مستخدم مسجّل غير مشرف ──
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000b';
select pg_temp.ok((select count(*) from public.orders) = 0, 'المستخدم غير المشرف لا يرى أي طلب');
select pg_temp.ok((select count(*) from public.products) = 60, 'المستخدم غير المشرف لا يرى المسودات');
select pg_temp.ok(not public.is_admin(), 'is_admin = false لغير المشرف');
select pg_temp.expect_error($q$insert into public.admin_users (user_id) values ('00000000-0000-0000-0000-00000000000b')$q$, 'permission denied');
reset role;

-- ── المشرف ──
set local role authenticated;
set local request.jwt.claim.sub = '00000000-0000-0000-0000-00000000000a';
select pg_temp.ok(public.is_admin(), 'is_admin = true للمشرف');
select pg_temp.ok((select count(*) from public.orders) = 2, 'المشرف يرى الطلبات');
select pg_temp.ok((select count(*) from public.products) = 112, 'المشرف يرى كل المنتجات بما فيها المسودات');
select pg_temp.ok((select count(distinct number) from public.orders) = 2, 'أرقام الطلبات فريدة');
select pg_temp.ok((select count(*) from public.order_items) = 3, 'بنود الطلبات محفوظة');
update public.orders set status = 'confirmed', admin_note = 'تم التأكيد بالاتصال' where number = (select min(number) from public.orders);
select pg_temp.ok((select count(*) from public.order_events where status = 'confirmed') = 1, 'تغيير الحالة مسجّل في order_events');
select pg_temp.expect_error($q$update public.orders set total = 1$q$, 'permission denied');
select pg_temp.expect_error($q$delete from public.orders$q$, 'permission denied');
select pg_temp.expect_error($q$update public.orders set status = 'lost'$q$, 'orders_status_check');
update public.products set status = 'active' where id = 7;
select pg_temp.ok((select status from public.products where id = 7) = 'active', 'المشرف يفعّل مسودة');
reset role;

rollback;
\echo 'كل الاختبارات نجحت'
