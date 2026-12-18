-- متجر الرجل الراقي V2 — هيكل قاعدة البيانات وصلاحياتها (Supabase / PostgreSQL)
-- يُنفَّذ مرة واحدة من SQL Editor في Supabase، أو عبر `supabase db push`.
-- المبدأ: الزائر (anon) يقرأ المعروض فقط. لا يقرأ الطلبات ولا بيانات العملاء ولا الكوبونات،
-- ولا يكتب في أي جدول مباشرة. الطلب يُنشأ عبر الدالة create_order فقط (002_orders_rpc.sql).
-- المشرف = مستخدم مسجّل في Supabase Auth وموجود في جدول admin_users.

create extension if not exists pgcrypto;

-- ───────────── الجداول ─────────────

create table if not exists public.brands (
  id         text primary key check (id ~ '^[a-z0-9-]+$'),
  name       text not null,
  logo       text not null default '',
  ticker     boolean not null default true,
  visible    boolean not null default true,
  sort       int not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.categories (
  key  text primary key check (key ~ '^[a-z0-9-]+$'),
  name text not null unique,
  sort int not null default 0
);

create table if not exists public.products (
  id         int primary key,
  slug       text not null unique,
  name       text not null check (length(trim(name)) > 0),
  cat        text not null,
  k          text[] not null default '{}',          -- مفاتيح الأقسام والأنماط (shoes, easternshoes, red ...)
  brand_id   text references public.brands(id) on update cascade on delete set null,
  price      numeric(10,2) check (price is null or price > 0),           -- null = «قريباً»
  old_price  numeric(10,2) check (old_price is null or (price is not null and old_price > price)),
  status     text not null default 'draft' check (status in ('active', 'draft', 'archived')),
  flags      text[] not null default '{}',          -- new, feat, best, season
  tagline    text,
  bg         text,
  img        text,
  img2       text,
  gallery    text[] not null default '{}',
  sizes      text[] not null default '{}',
  source     jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists products_status_idx on public.products (status);
create index if not exists products_brand_idx on public.products (brand_id);
create sequence if not exists public.products_id_seq owned by public.products.id;
alter table public.products alter column id set default nextval('public.products_id_seq');

-- إعدادات المتجر الظاهرة في الواجهة (واتساب، السجل التجاري...). is_public=false لأي إعداد داخلي.
create table if not exists public.store_settings (
  key       text primary key,
  value     text not null default '',
  is_public boolean not null default true
);

create table if not exists public.shipping_methods (
  key    text primary key,
  label  text not null,
  fee    numeric(10,2) not null default 0 check (fee >= 0),
  active boolean not null default true,
  sort   int not null default 0
);

create table if not exists public.payment_methods (
  key    text primary key,
  label  text not null,
  active boolean not null default true,
  sort   int not null default 0
);

-- الكوبونات: يقرؤها المشرف فقط، وتُتحقق على الخادم داخل create_order.
create table if not exists public.coupons (
  code   text primary key check (code = upper(code)),
  pct    int not null check (pct between 1 and 90),
  active boolean not null default true
);

create table if not exists public.admin_users (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  role       text not null default 'editor' check (role in ('owner', 'editor')),
  created_at timestamptz not null default now()
);

create sequence if not exists public.order_number_seq;

create table if not exists public.orders (
  id               bigint generated always as identity primary key,
  number           text not null unique,
  status           text not null default 'pending'
                   check (status in ('pending', 'confirmed', 'paid', 'shipped', 'delivered', 'cancelled')),
  customer_name    text not null,
  phone            text not null,
  city             text not null,
  street           text not null default '',
  national_address text not null default '',
  note             text not null default '',
  ship_method      text not null references public.shipping_methods(key),
  ship_label       text not null,
  ship_fee         numeric(10,2) not null,
  pay_method       text not null references public.payment_methods(key),
  pay_label        text not null,
  coupon           text,
  subtotal         numeric(10,2) not null,
  discount         numeric(10,2) not null default 0,
  total            numeric(10,2) not null,
  admin_note       text not null default '',
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index if not exists orders_created_idx on public.orders (created_at desc);
create index if not exists orders_status_idx on public.orders (status);

create table if not exists public.order_items (
  id         bigint generated always as identity primary key,
  order_id   bigint not null references public.orders(id) on delete cascade,
  product_id int references public.products(id) on delete set null,
  name       text not null,
  size       text not null default '',
  price      numeric(10,2) not null check (price > 0),
  qty        int not null check (qty between 1 and 20)
);
create index if not exists order_items_order_idx on public.order_items (order_id);

-- سجل تغيّر حالة الطلب (من غيّرها ومتى).
create table if not exists public.order_events (
  id         bigint generated always as identity primary key,
  order_id   bigint not null references public.orders(id) on delete cascade,
  status     text not null,
  note       text not null default '',
  actor      uuid,
  created_at timestamptz not null default now()
);

-- ───────────── دوال مساعدة ─────────────

create or replace function public.is_admin() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

create or replace function public.touch_updated_at() returns trigger
language plpgsql as $$ begin new.updated_at := now(); return new; end $$;

drop trigger if exists products_touch on public.products;
create trigger products_touch before update on public.products for each row execute function public.touch_updated_at();
drop trigger if exists brands_touch on public.brands;
create trigger brands_touch before update on public.brands for each row execute function public.touch_updated_at();
drop trigger if exists orders_touch on public.orders;
create trigger orders_touch before update on public.orders for each row execute function public.touch_updated_at();

-- تسجيل كل تغيير في حالة الطلب
create or replace function public.log_order_status() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' or new.status is distinct from old.status then
    insert into public.order_events (order_id, status, actor) values (new.id, new.status, auth.uid());
  end if;
  return new;
end $$;
drop trigger if exists orders_log_status on public.orders;
create trigger orders_log_status after insert or update of status on public.orders
  for each row execute function public.log_order_status();

-- ───────────── الصلاحيات (RLS) ─────────────

alter table public.brands           enable row level security;
alter table public.categories       enable row level security;
alter table public.products         enable row level security;
alter table public.store_settings   enable row level security;
alter table public.shipping_methods enable row level security;
alter table public.payment_methods  enable row level security;
alter table public.coupons          enable row level security;
alter table public.admin_users      enable row level security;
alter table public.orders           enable row level security;
alter table public.order_items      enable row level security;
alter table public.order_events     enable row level security;

-- الزائر لا يكتب في أي جدول مباشرة، ولا يقرأ الجداول الحساسة حتى لو أُضيفت سياسة خطأً.
revoke insert, update, delete, truncate on all tables in schema public from anon;
revoke all on public.orders, public.order_items, public.order_events, public.coupons, public.admin_users from anon;
revoke usage, select on all sequences in schema public from anon;

-- قراءة عامة لما هو معروض
drop policy if exists brands_read on public.brands;
create policy brands_read on public.brands for select using (visible or public.is_admin());
drop policy if exists categories_read on public.categories;
create policy categories_read on public.categories for select using (true);
drop policy if exists products_read on public.products;
create policy products_read on public.products for select using (status = 'active' or public.is_admin());
drop policy if exists settings_read on public.store_settings;
create policy settings_read on public.store_settings for select using (is_public or public.is_admin());
drop policy if exists shipping_read on public.shipping_methods;
create policy shipping_read on public.shipping_methods for select using (active or public.is_admin());
drop policy if exists payment_read on public.payment_methods;
create policy payment_read on public.payment_methods for select using (active or public.is_admin());

-- المشرف: إدارة كاملة للكتالوج والإعدادات والكوبونات
do $$
declare t text;
begin
  foreach t in array array['brands', 'categories', 'products', 'store_settings', 'shipping_methods', 'payment_methods', 'coupons'] loop
    execute format('drop policy if exists %I on public.%I', t || '_admin', t);
    execute format('create policy %I on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())', t || '_admin', t);
  end loop;
end $$;

-- الطلبات: المشرف يقرأ ويحدّث الحالة والملاحظة فقط. لا إدراج مباشر (عبر create_order)، ولا حذف.
drop policy if exists orders_admin_read on public.orders;
create policy orders_admin_read on public.orders for select to authenticated using (public.is_admin());
drop policy if exists orders_admin_update on public.orders;
create policy orders_admin_update on public.orders for update to authenticated using (public.is_admin()) with check (public.is_admin());
revoke insert, delete on public.orders from authenticated;
revoke update on public.orders from authenticated;
grant update (status, admin_note) on public.orders to authenticated;

drop policy if exists order_items_admin_read on public.order_items;
create policy order_items_admin_read on public.order_items for select to authenticated using (public.is_admin());
revoke insert, update, delete on public.order_items from authenticated;

drop policy if exists order_events_admin_read on public.order_events;
create policy order_events_admin_read on public.order_events for select to authenticated using (public.is_admin());
revoke insert, update, delete on public.order_events from authenticated;

-- المستخدم يرى صفّه فقط في admin_users (لمعرفة إن كان مشرفاً). إضافة المشرفين من لوحة Supabase فقط.
drop policy if exists admin_users_self on public.admin_users;
create policy admin_users_self on public.admin_users for select to authenticated using (user_id = auth.uid());
revoke insert, update, delete on public.admin_users from authenticated;

-- ───────────── الكتالوج للواجهة في طلب واحد ─────────────
-- يعيد نفس شكل products.json (products/brands/settings) للمعروض فقط.
create or replace function public.get_catalog() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'version', 2,
    'updated', (select max(updated_at) from public.products),
    'settings', coalesce((select jsonb_object_agg(key, value) from public.store_settings where is_public), '{}'::jsonb),
    'brands', coalesce((select jsonb_agg(jsonb_build_object('id', id, 'name', name, 'logo', logo, 'ticker', ticker, 'visible', visible) order by sort, id)
                        from public.brands where visible), '[]'::jsonb),
    'products', coalesce((select jsonb_agg(jsonb_strip_nulls(jsonb_build_object(
                  'id', id, 'slug', slug, 'name', name, 'cat', cat, 'k', k, 'brand', coalesce(brand_id, ''),
                  'price', price, 'old', old_price, 'soon', price is null, 'status', status, 'f', flags,
                  'tagline', tagline, 'bg', bg, 'img', img, 'img2', img2,
                  'gallery', case when cardinality(gallery) > 0 then to_jsonb(gallery) end,
                  'sizes', case when cardinality(sizes) > 0 then to_jsonb(sizes) end)) order by id)
                  from public.products where status = 'active'), '[]'::jsonb),
    'shipping', coalesce((select jsonb_agg(jsonb_build_object('key', key, 'label', label, 'fee', fee) order by sort) from public.shipping_methods where active), '[]'::jsonb),
    'payments', coalesce((select jsonb_agg(jsonb_build_object('key', key, 'label', label) order by sort) from public.payment_methods where active), '[]'::jsonb)
  );
$$;
revoke all on function public.get_catalog() from public;
grant execute on function public.get_catalog() to anon, authenticated;
revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to anon, authenticated;

-- ───────────── تخزين الصور (Supabase Storage) ─────────────
-- حاوية عامة القراءة للصور، والرفع والحذف للمشرف فقط.
insert into storage.buckets (id, name, public) values ('products', 'products', true)
  on conflict (id) do update set public = true;
drop policy if exists products_bucket_read on storage.objects;
create policy products_bucket_read on storage.objects for select using (bucket_id = 'products');
drop policy if exists products_bucket_admin on storage.objects;
create policy products_bucket_admin on storage.objects for all to authenticated
  using (bucket_id = 'products' and public.is_admin()) with check (bucket_id = 'products' and public.is_admin());
