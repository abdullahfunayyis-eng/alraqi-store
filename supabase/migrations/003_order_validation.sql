-- ═══════════════════════════════════════════════════════════════════════════
-- 003_order_validation.sql — التحقق من المنتجات والمقاسات والكميات والمخزون والمبالغ
-- المرحلة D، المهمة 1. يُطبَّق بعد 001 و002.
--
-- السبب:
--   1) create_order كان يقبل مقاساً لمنتج بلا مقاسات (مثل «99» لشماغ) ثم يمسحه بصمت.
--   2) لا يوجد مخزون، فلا يمكن منع بيع كمية غير متوفرة.
--   3) حد الشحن المجاني كان يُقرأ بحذف كل ما ليس رقماً: «100.5» تصبح 1005.
--   4) لا حد لحجم الطلب المرسل، ولا تحقق من نوع القيم (رقم المنتج نص عشوائي ⇒ خطأ عام).
--   5) لا قيود على جدول الطلبات نفسه تمنع حفظ مبالغ غير متسقة لو أُضيف مسار آخر للإدراج.
--   6) (مراجعة) القراءة كانت قبل القفل: طلب يتزامن مع تعديل السعر أو الأرشفة قد يُحسب بالسعر القديم
--      أو يُقبل لمنتج أُرشف للتو. الآن: تُقفل صفوف المنتجات أولاً بترتيب رقم المنتج، ثم يُقرأ كل
--      شيء (الحالة والسعر والمقاسات والمخزون) بعد القفل.
--
-- التأثير على البيانات:
--   • products: عمود جديد stock (فارغ = المخزون غير مُتابع، وهو الوضع الحالي لكل المنتجات).
--     لا يتغير أي صف موجود.
--   • orders / order_items: قيود CHECK بصيغة NOT VALID، أي تُطبَّق على الطلبات الجديدة فقط
--     ولا تُفحص الطلبات القديمة ولا تُعدَّل. (ملف الفحص المسبق يعدّ أي طلب قديم يخالفها.)
--   • لا حذف ولا تعديل لأي منتج أو طلب أو عميل.
--
-- الجداول المتأثرة: products (عمود + قيد)، orders (قيود)، order_items (قيود)،
--   الدوال: create_order (استبدال)، free_ship_over (جديدة)، order_stock_on_status (جديدة + مشغّل).
--
-- التراجع: supabase/rollback/003_down.sql
-- الاختبار: tests/phase-d/run.sh (قبل/بعد على قاعدة محلية)
-- ═══════════════════════════════════════════════════════════════════════════

begin;

-- ── المخزون (اختياري لكل منتج) ──
alter table public.products add column if not exists stock int;
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'products_stock_nonneg') then
    alter table public.products add constraint products_stock_nonneg check (stock is null or stock >= 0);
  end if;
end $$;
comment on column public.products.stock is 'المخزون المتاح. فارغ = غير مُتابع (لا حد). يُنقص عند الطلب ويُعاد عند الإلغاء.';

-- ── قيود سلامة الطلبات (للطلبات الجديدة فقط: NOT VALID) ──
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'orders_customer_name_len') then
    alter table public.orders add constraint orders_customer_name_len check (char_length(customer_name) between 2 and 80) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'orders_phone_format') then
    alter table public.orders add constraint orders_phone_format check (phone ~ '^9665[0-9]{8}$') not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'orders_fields_len') then
    alter table public.orders add constraint orders_fields_len check (
      char_length(city) between 2 and 60 and char_length(street) <= 200
      and char_length(national_address) <= 20 and char_length(note) <= 500) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'orders_money_consistent') then
    alter table public.orders add constraint orders_money_consistent check (
      subtotal >= 0 and discount >= 0 and discount <= subtotal and ship_fee >= 0
      and total = subtotal - discount + ship_fee) not valid;
  end if;
  if not exists (select 1 from pg_constraint where conname = 'order_items_size_len') then
    alter table public.order_items add constraint order_items_size_len check (char_length(size) <= 10) not valid;
  end if;
end $$;

-- ── حد الشحن المجاني: يقرأ أول رقم عشري صحيح (نفس قراءة الواجهة parseFloat) ──
create or replace function public.free_ship_over() returns numeric
language sql stable security definer set search_path = public as $$
  select nullif((regexp_match(value, '([0-9]+(\.[0-9]+)?)'))[1], '')::numeric
  from public.store_settings where key = 'freeShipOver';
$$;
revoke all on function public.free_ship_over() from public, anon, authenticated;

-- ── إنشاء الطلب (يستبدل نسخة 002) ──
create or replace function public.create_order(payload jsonb) returns jsonb
language plpgsql volatile security definer
set search_path = public
set statement_timeout = '5s'
as $$
declare
  v_name   text;
  v_phone  text;
  v_city   text;
  v_street text;
  v_nat    text;
  v_note   text;
  v_coupon text;
  v_items  jsonb;
  ship     public.shipping_methods;
  pay      public.payment_methods;
  pct      int := 0;
  free_over numeric;
  it       jsonb;
  p        public.products;
  v_size   text;
  v_qty    int;
  allowed  text[];
  lines    jsonb := '[]'::jsonb;
  need     jsonb := '{}'::jsonb;   -- مجموع الكمية لكل منتج (للمخزون)
  total_qty int := 0;
  sub      numeric(10,2) := 0;
  disc     numeric(10,2) := 0;
  fee      numeric(10,2) := 0;
  num      text;
  oid      bigint;
  v_pid    text;
  v_ids    int[];
  cc       constant text := '[\x01-\x09\x0B-\x1F\x7F]';            -- محارف تحكم (يُسمح بسطر جديد في الملاحظات)
  spam     constant text := '(https?://|www\.|<[a-zA-Z/!?])';       -- روابط ووسوم HTML
begin
  -- شكل الطلب وحجمه
  if payload is null or jsonb_typeof(payload) <> 'object' or length(payload::text) > 16000 then
    raise exception 'invalid_payload' using errcode = '22023';
  end if;

  v_name   := btrim(regexp_replace(coalesce(payload->>'name', ''), cc, '', 'g'));
  v_phone  := public.normalize_sa_phone(payload->>'phone');
  v_city   := btrim(regexp_replace(coalesce(payload->>'city', ''), cc, '', 'g'));
  v_street := btrim(regexp_replace(coalesce(payload->>'street', ''), cc, '', 'g'));
  v_nat    := upper(regexp_replace(coalesce(payload->>'nat', ''), '[\s-]', '', 'g'));
  v_note   := btrim(regexp_replace(coalesce(payload->>'note', ''), cc, '', 'g'));
  v_coupon := nullif(upper(btrim(coalesce(payload->>'coupon', ''))), '');
  v_items  := coalesce(payload->'items', '[]'::jsonb);

  -- بيانات العميل
  if char_length(v_name) < 2 or char_length(v_name) > 80
     or v_name !~ '^[A-Za-z\u0600-\u06FF\u0750-\u077F\uFB50-\uFDFF\uFE70-\uFEFF .''-]+$' then
    raise exception 'invalid_name' using errcode = '22023';
  end if;
  if v_phone is null then raise exception 'invalid_phone' using errcode = '22023'; end if;
  if char_length(v_city) < 2 or char_length(v_city) > 60 or v_city !~ '^[A-Za-z\u0600-\u06FF .-]+$' then
    raise exception 'invalid_city' using errcode = '22023';
  end if;
  if char_length(v_street) > 200 or char_length(v_nat) > 20 or char_length(v_note) > 500 then
    raise exception 'field_too_long' using errcode = '22023';
  end if;
  if v_nat <> '' and v_nat !~ '^[A-Z0-9\u0600-\u06FF]{4,12}$' then
    raise exception 'invalid_national_address' using errcode = '22023';
  end if;
  if v_street ~* spam or v_note ~* spam then raise exception 'invalid_text' using errcode = '22023'; end if;
  if v_coupon is not null and v_coupon !~ '^[A-Z0-9_-]{1,30}$' then raise exception 'invalid_coupon' using errcode = '22023'; end if;

  -- حدّ بسيط ضد الإغراق لكل رقم جوال (يُقوّى في 004)
  if (select count(*) from public.orders where phone = v_phone and created_at > now() - interval '10 minutes') >= 5 then
    raise exception 'too_many_orders' using errcode = 'P0001';
  end if;

  select * into ship from public.shipping_methods where key = payload->>'ship' and active;
  if not found then raise exception 'invalid_shipping' using errcode = '22023'; end if;
  select * into pay from public.payment_methods where key = payload->>'pay' and active;
  if not found then raise exception 'invalid_payment' using errcode = '22023'; end if;

  if jsonb_typeof(v_items) <> 'array' or jsonb_array_length(v_items) = 0 or jsonb_array_length(v_items) > 30 then
    raise exception 'invalid_items' using errcode = '22023';
  end if;

  -- (1) شكل العناصر فقط، دون قراءة أي منتج بعد: الرقم والكمية، وجمع الكمية لكل منتج
  for it in select * from jsonb_array_elements(v_items) loop
    if jsonb_typeof(it) <> 'object' or coalesce(it->>'id', '') !~ '^[0-9]{1,9}$'
       or coalesce(it->>'qty', '') !~ '^[0-9]{1,3}$' then
      raise exception 'invalid_items' using errcode = '22023';
    end if;
    v_qty := (it->>'qty')::int;
    if v_qty < 1 or v_qty > 20 then raise exception 'invalid_qty:%', (it->>'id')::int using errcode = '22023'; end if;
    total_qty := total_qty + v_qty;
    v_pid := ((it->>'id')::int)::text;
    need := jsonb_set(need, array[v_pid], to_jsonb(coalesce((need->>v_pid)::int, 0) + v_qty));
  end loop;
  if total_qty > 60 then raise exception 'invalid_items' using errcode = '22023'; end if;

  -- (2) قفل صفوف كل المنتجات المطلوبة مرة واحدة، بترتيب ثابت حسب رقم المنتج (يمنع Deadlock بين
  --     طلبين يطلبان المنتجات نفسها بترتيب مختلف). من يعدّل السعر أو الحالة أو المخزون الآن
  --     ينتظر حتى ينتهي هذا الطلب، ومن بدأ قبلنا ننتظره ثم نقرأ ما حفظه.
  select array_agg(k::int order by k::int) into v_ids from jsonb_object_keys(need) k;
  perform 1 from public.products where id = any (v_ids) order by id for update;

  -- (3) بعد القفل فقط: قراءة المنتج من جديد والتحقق أنه ما زال منشوراً ومسعّراً، والمقاس، والسعر من القاعدة
  for it in select * from jsonb_array_elements(v_items) loop
    select * into p from public.products where id = (it->>'id')::int and status = 'active';
    if not found then raise exception 'product_unavailable:%', (it->>'id')::int using errcode = 'P0001'; end if;
    if p.price is null or p.price <= 0 then raise exception 'product_not_priced:%', p.id using errcode = 'P0001'; end if;
    v_qty := (it->>'qty')::int;
    v_size := btrim(coalesce(it->>'size', ''));
    allowed := case when cardinality(p.sizes) > 0 then p.sizes
                    when 'shoes' = any (p.k) then array['40', '41', '42', '43', '44', '45']
                    else '{}'::text[] end;
    if cardinality(allowed) > 0 and not (v_size = any (allowed)) then
      raise exception 'invalid_size:%', p.id using errcode = '22023';
    end if;
    -- جديد: منتج بلا مقاسات لا يقبل أي مقاس (كان يُمسح بصمت)
    if cardinality(allowed) = 0 and v_size <> '' then
      raise exception 'invalid_size:%', p.id using errcode = '22023';
    end if;
    lines := lines || jsonb_build_object('product_id', p.id, 'name', p.name, 'size', v_size, 'price', p.price, 'qty', v_qty);
    sub := sub + p.price * v_qty;
  end loop;

  -- (4) المخزون: الصفوف مقفلة، فالقراءة والإنقاص لا يتداخلان مع طلب آخر (المخزون الفارغ = غير مُتابع)
  for v_pid in select k from jsonb_object_keys(need) k order by k::int loop
    if exists (select 1 from public.products where id = v_pid::int and stock is not null and stock < (need->>v_pid)::int) then
      raise exception 'out_of_stock:%', v_pid using errcode = 'P0001';
    end if;
  end loop;
  update public.products pr set stock = pr.stock - (need->>pr.id::text)::int
   where pr.id = any (v_ids) and pr.stock is not null;

  if v_coupon is not null then
    -- قفل مشترك: لو عُطّل الكوبون الآن ننتظر ثم نرى الحالة الجديدة
    select c.pct into pct from public.coupons c where c.code = v_coupon and c.active for share;
    if not found then raise exception 'invalid_coupon' using errcode = '22023'; end if;
    disc := least(round(sub * pct / 100.0), sub);
  end if;

  fee := ship.fee;
  free_over := public.free_ship_over();
  if free_over is not null and free_over > 0 and sub - disc >= free_over then fee := 0; end if;

  num := 'RQ-' || to_char(now() at time zone 'Asia/Riyadh', 'YYYY') || '-' || lpad(nextval('public.order_number_seq')::text, 6, '0');

  insert into public.orders (number, customer_name, phone, city, street, national_address, note,
                             ship_method, ship_label, ship_fee, pay_method, pay_label, coupon, subtotal, discount, total)
  values (num, v_name, v_phone, v_city, v_street, v_nat, v_note,
          ship.key, ship.label, fee, pay.key, pay.label, case when pct > 0 then v_coupon end, sub, disc, sub - disc + fee)
  returning id into oid;

  insert into public.order_items (order_id, product_id, name, size, price, qty)
  select oid, (l->>'product_id')::int, l->>'name', l->>'size', (l->>'price')::numeric, (l->>'qty')::int
  from jsonb_array_elements(lines) l;

  return jsonb_build_object(
    'number', num, 'status', 'pending',
    'items', lines, 'subtotal', sub, 'discount', disc, 'coupon', case when pct > 0 then v_coupon end,
    'ship_label', ship.label, 'ship_fee', fee, 'pay_label', pay.label, 'total', sub - disc + fee
  );
end $$;

revoke all on function public.create_order(jsonb) from public;
grant execute on function public.create_order(jsonb) to anon, authenticated;

-- ── إعادة المخزون عند إلغاء الطلب، وإنقاصه إن أُعيد فتحه ──
create or replace function public.order_stock_on_status() returns trigger
language plpgsql security definer set search_path = public as $$
declare r record;
begin
  if (new.status = 'cancelled') is distinct from (old.status = 'cancelled') then
    -- قفل منتجات الطلب بنفس الترتيب الذي يستخدمه create_order (حسب الرقم) لتجنب Deadlock
    perform 1 from public.products
     where id in (select product_id from public.order_items where order_id = new.id and product_id is not null)
     order by id for update;
  end if;
  if new.status = 'cancelled' and old.status <> 'cancelled' then
    update public.products pr set stock = pr.stock + s.q
      from (select product_id, sum(qty) q from public.order_items where order_id = new.id and product_id is not null group by product_id) s
     where pr.id = s.product_id and pr.stock is not null;
  elsif old.status = 'cancelled' and new.status <> 'cancelled' then
    for r in select product_id, sum(qty) q from public.order_items where order_id = new.id and product_id is not null group by product_id order by product_id loop
      if exists (select 1 from public.products where id = r.product_id and stock is not null and stock < r.q) then
        raise exception 'out_of_stock:%', r.product_id using errcode = 'P0001';
      end if;
      update public.products set stock = stock - r.q where id = r.product_id and stock is not null;
    end loop;
  end if;
  return new;
end $$;
revoke all on function public.order_stock_on_status() from public, anon, authenticated;
drop trigger if exists orders_stock_on_status on public.orders;
create trigger orders_stock_on_status after update of status on public.orders
  for each row execute function public.order_stock_on_status();

commit;
