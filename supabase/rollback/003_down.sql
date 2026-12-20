-- تراجع 003: إعادة create_order إلى نسخة 002 وإزالة المخزون والقيود الجديدة.
-- يشترط تطبيق 004_down.sql أولاً إن كان 004 مطبقاً.
-- تحذير: حذف عمود stock يحذف قيم المخزون التي أدخلها المشرف بعد 003 (إن وُجدت).
--   صدّرها أولاً: select id, stock from public.products where stock is not null;
-- يعمل في SQL Editor في Supabase (لا يحتاج psql).
begin;

-- 1) نسخة 002 من create_order كما هي حرفياً (ومعها check_coupon و normalize_sa_phone بلا تغيير)
-- متجر الرجل الراقي V2 — إنشاء الطلب على الخادم برقم فريد.
-- الواجهة ترسل: بيانات العميل + أرقام المنتجات والمقاسات والكميات فقط.
-- الأسعار والخصم والشحن والإجمالي تُحسب هنا من قاعدة البيانات، فلا يمكن للمتصفح تغييرها.
-- الطلب يُسجَّل بحالة pending («بانتظار التأكيد»). فتح واتساب بعده لا يعني تأكيد الطلب ولا الدفع.

create or replace function public.normalize_sa_phone(raw text) returns text
language plpgsql immutable as $$
declare d text := regexp_replace(coalesce(raw, ''), '\D', '', 'g');
begin
  if d like '00%' then d := substr(d, 3); end if;
  if d ~ '^05\d{8}$' then d := '966' || substr(d, 2); end if;
  if d ~ '^5\d{8}$' then d := '966' || d; end if;
  if d ~ '^9665\d{8}$' then return d; end if;
  return null;
end $$;

create or replace function public.create_order(payload jsonb) returns jsonb
language plpgsql volatile security definer set search_path = public as $$
declare
  v_name   text := trim(coalesce(payload->>'name', ''));
  v_phone  text := public.normalize_sa_phone(payload->>'phone');
  v_city   text := trim(coalesce(payload->>'city', ''));
  v_street text := trim(coalesce(payload->>'street', ''));
  v_nat    text := upper(trim(coalesce(payload->>'nat', '')));
  v_note   text := trim(coalesce(payload->>'note', ''));
  v_coupon text := nullif(upper(trim(coalesce(payload->>'coupon', ''))), '');
  v_items  jsonb := coalesce(payload->'items', '[]'::jsonb);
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
  sub      numeric(10,2) := 0;
  disc     numeric(10,2) := 0;
  fee      numeric(10,2) := 0;
  num      text;
  oid      bigint;
begin
  -- بيانات العميل
  if length(v_name) < 2 or length(v_name) > 80 then raise exception 'invalid_name' using errcode = '22023'; end if;
  if v_phone is null then raise exception 'invalid_phone' using errcode = '22023'; end if;
  if length(v_city) < 2 or length(v_city) > 60 then raise exception 'invalid_city' using errcode = '22023'; end if;
  if length(v_street) > 200 or length(v_nat) > 20 or length(v_note) > 500 then raise exception 'field_too_long' using errcode = '22023'; end if;

  -- حدّ بسيط ضد الإغراق: 5 طلبات لكل رقم جوال خلال 10 دقائق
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

  -- المنتجات: نشطة ومسعّرة فقط، والسعر من قاعدة البيانات
  for it in select * from jsonb_array_elements(v_items) loop
    select * into p from public.products where id = (it->>'id')::int and status = 'active';
    if not found then raise exception 'product_unavailable:%', it->>'id' using errcode = 'P0001'; end if;
    if p.price is null then raise exception 'product_not_priced:%', p.id using errcode = 'P0001'; end if;
    v_qty := coalesce((it->>'qty')::int, 0);
    if v_qty < 1 or v_qty > 20 then raise exception 'invalid_qty:%', p.id using errcode = '22023'; end if;
    v_size := trim(coalesce(it->>'size', ''));
    allowed := case when cardinality(p.sizes) > 0 then p.sizes
                    when 'shoes' = any (p.k) then array['40', '41', '42', '43', '44', '45']
                    else '{}'::text[] end;
    if cardinality(allowed) > 0 and not (v_size = any (allowed)) then raise exception 'invalid_size:%', p.id using errcode = '22023'; end if;
    if cardinality(allowed) = 0 then v_size := ''; end if;
    lines := lines || jsonb_build_object('product_id', p.id, 'name', p.name, 'size', v_size, 'price', p.price, 'qty', v_qty);
    sub := sub + p.price * v_qty;
  end loop;

  if v_coupon is not null then
    select c.pct into pct from public.coupons c where c.code = v_coupon and c.active;
    if not found then raise exception 'invalid_coupon' using errcode = '22023'; end if;
    disc := round(sub * pct / 100.0);
  end if;

  fee := ship.fee;
  select nullif(regexp_replace(value, '\D', '', 'g'), '')::numeric into free_over from public.store_settings where key = 'freeShipOver';
  if free_over is not null and sub - disc >= free_over then fee := 0; end if;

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
revoke all on function public.normalize_sa_phone(text) from public;

-- التحقق من الكوبون قبل إرسال الطلب (يعيد النسبة فقط، دون كشف قائمة الكوبونات)
create or replace function public.check_coupon(code text) returns int
language sql stable security definer set search_path = public as $$
  select coalesce((select pct from public.coupons c where c.code = upper(trim(check_coupon.code)) and c.active), 0);
$$;
revoke all on function public.check_coupon(text) from public;
grant execute on function public.check_coupon(text) to anon, authenticated;

-- 2) إزالة إضافات 003
drop trigger if exists orders_stock_on_status on public.orders;
drop function if exists public.order_stock_on_status();
drop function if exists public.free_ship_over();
alter table public.orders drop constraint if exists orders_customer_name_len;
alter table public.orders drop constraint if exists orders_phone_format;
alter table public.orders drop constraint if exists orders_fields_len;
alter table public.orders drop constraint if exists orders_money_consistent;
alter table public.order_items drop constraint if exists order_items_size_len;
alter table public.products drop constraint if exists products_stock_nonneg;
alter table public.products drop column if exists stock;
commit;
