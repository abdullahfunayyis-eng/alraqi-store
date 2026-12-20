-- ═══════════════════════════════════════════════════════════════════════════
-- 004_order_abuse_protection.sql — حماية إنشاء الطلبات من الإغراق والتكرار، وسجل أمني
-- المرحلة D، المهمة 2. يُطبَّق بعد 003.
--
-- السبب:
--   • الحد الوحيد كان 5 طلبات لكل رقم جوال خلال 10 دقائق. من يغيّر الرقم في كل مرة لا يوقفه شيء.
--   • لا حماية من إرسال الطلب نفسه مرتين (نقر مزدوج أو إعادة إرسال).
--   • التحقق من الكوبون بلا حد، فيمكن تخمين الأكواد آلياً.
--   • لا سجل لمحاولات الإساءة.
--
-- ما يضيفه:
--   • مخطط private غير مكشوف لواجهة API (لا يصل إليه الزائر ولا المستخدم المسجّل).
--   • private.rate_events: أحداث مختصرة للحدود (بصمة مجزّأة فقط، لا رقم جوال ولا IP صريح).
--   • private.security_events: سجل الرفض (الحد، التكرار، تخمين الكوبون).
--   • حدود الطلب: لكل جوال 3 / 10 دقائق و10 / يوم، لكل عنوان IP 5 / 10 دقائق و30 / يوم (أعلى من حد الجوال لأن شبكات الجوال
--     تُشارك عنوان IP واحداً بين عملاء كثيرين)،
--     وللمتجر كله 20 / دقيقة و200 / ساعة، ورفض الطلب المطابق خلال 3 دقائق.
--   • التحقق من الكوبون: 40 محاولة لكل IP خلال 10 دقائق، و600 للمتجر كله، وبعدها يعيد 0.
--     الكوبون غير الصحيح داخل create_order يُحتسب من العدّاد نفسه (كان طريقاً للتخمين بلا حد).
--   • (مراجعة) التزامن: كل الحدود تُفحص بعد pg_advisory_xact_lock على مفاتيحها (بترتيب ثابت)،
--     ويُحفظ حدث الحد قبل تحرير القفل، فلا يتجاوز طلبان متزامنان الحد. انظر private.lock_keys.
--   • دالة للمشرف فقط لقراءة السجل الأمني: public.admin_security_events.
--
-- طريقة البناء: نسخة 003 من create_order تُنقل كما هي إلى private.create_order_core،
--   وتصبح public.create_order غلافاً يفحص الحدود ثم يستدعيها. لا تغيير في شكل الطلب أو الرد.
--   الرفض بسبب الحد يُعاد كـ {"error": "...", "message": "..."} (ولا يُرمى خطأ) حتى يبقى
--   تسجيله في السجل الأمني؛ والواجهة الحالية تعرض رسالته لأنها تتحقق من وجود number.
--
-- عنوان IP: يُقرأ من ترويسات Supabase (cf-connecting-ip ثم x-forwarded-for). يُخزَّن مجزّأً
--   بـ SHA-256 مع ملح سري عشوائي داخل private، فلا يُحفظ العنوان نفسه. إن غابت الترويسات
--   (مثلاً الاختبار المحلي) يُتجاوز حد IP وتبقى بقية الحدود.
--
-- التأثير على البيانات: جداول جديدة فقط داخل private. لا تعديل على الطلبات أو العملاء أو المنتجات.
-- الجداول المتأثرة: private.secrets، private.rate_events، private.security_events (جديدة).
--   الدوال: create_order (غلاف جديد)، private.create_order_core (نسخة 003 منقولة)،
--   check_coupon (استبدال بنسخة محدودة)، admin_security_events (جديدة).
-- التراجع: supabase/rollback/004_down.sql
-- ═══════════════════════════════════════════════════════════════════════════

begin;

create schema if not exists private;
revoke all on schema private from public;
revoke all on schema private from anon, authenticated;

create table if not exists private.secrets (
  key   text primary key,
  value text not null
);
insert into private.secrets (key, value)
  values ('ip_salt', replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''))
  on conflict (key) do nothing;

create table if not exists private.rate_events (
  id         bigint generated always as identity primary key,
  bucket     text not null,
  key        text not null,
  created_at timestamptz not null default now()
);
create index if not exists rate_events_lookup on private.rate_events (bucket, key, created_at desc);

create table if not exists private.security_events (
  id         bigint generated always as identity primary key,
  kind       text not null,
  client     text,                       -- بصمة IP مجزّأة (ليست العنوان)
  detail     jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index if not exists security_events_created on private.security_events (created_at desc);

revoke all on all tables in schema private from public, anon, authenticated;
revoke all on all sequences in schema private from public, anon, authenticated;

-- بصمة مجزّأة لقيمة (لا تُخزَّن القيمة الأصلية)
create or replace function private.fingerprint(v text) returns text
language sql stable security definer set search_path = private, public as $$
  select encode(sha256(convert_to((select value from private.secrets where key = 'ip_salt') || '|' || coalesce(v, ''), 'UTF8')), 'hex');
$$;

-- بصمة عميل الطلب الحالي من ترويسات Supabase، أو null إن غابت
create or replace function private.client_fingerprint() returns text
language plpgsql stable security definer set search_path = private, public as $$
declare h jsonb; ip text;
begin
  begin h := nullif(current_setting('request.headers', true), '')::jsonb; exception when others then h := null; end;
  if h is null then return null; end if;
  ip := nullif(btrim(h->>'cf-connecting-ip'), '');
  if ip is null then ip := nullif(btrim(split_part(coalesce(h->>'x-forwarded-for', ''), ',', 1)), ''); end if;
  if ip is null then return null; end if;
  return private.fingerprint('ip:' || ip);
end $$;

-- عدد الأحداث خلال نافذة زمنية
create or replace function private.rate_count(p_bucket text, p_key text, p_window interval) returns int
language sql stable security definer set search_path = private, public as $$
  select count(*)::int from private.rate_events where bucket = p_bucket and key = p_key and created_at > now() - p_window;
$$;

create or replace function private.log_security(p_kind text, p_client text, p_detail jsonb) returns void
language sql volatile security definer set search_path = private, public as $$
  insert into private.security_events (kind, client, detail) values (p_kind, p_client, coalesce(p_detail, '{}'::jsonb));
$$;

-- تنظيف دوري خفيف (يُستدعى أحياناً من داخل الطلب)
create or replace function private.prune() returns void
language sql volatile security definer set search_path = private, public as $$
  delete from private.rate_events where created_at < now() - interval '2 days';
  delete from private.security_events where created_at < now() - interval '180 days';
$$;

-- نقل نسخة 003 كما هي لتصبح النواة
do $$ begin
  if to_regprocedure('private.create_order_core(jsonb)') is null then
    alter function public.create_order(jsonb) rename to create_order_core;
    alter function public.create_order_core(jsonb) set schema private;
  end if;
end $$;
revoke all on function private.create_order_core(jsonb) from public, anon, authenticated;

-- أقفال معاملة استشارية (pg_advisory_xact_lock) لعدة مفاتيح، بترتيب ثابت دائماً (حسب قيمة
-- المفتاح المجزّأ تصاعدياً)، فلا يحدث Deadlock مهما اختلفت المفاتيح بين دالتين أو طلبين.
-- القفل يبقى حتى نهاية المعاملة (أي حتى يُحفظ الطلب وأحداث الحد)، ثم يُحرَّر تلقائياً.
-- قاعدة: كل دالة تأخذ كل أقفالها الاستشارية في استدعاء واحد لهذه الدالة، قبل أي قفل صفوف.
create or replace function private.lock_keys(p_keys text[]) returns void
language plpgsql volatile security definer set search_path = private, public as $$
declare k bigint;
begin
  for k in select distinct hashtextextended('raqi:' || x, 0) from unnest(p_keys) x where x is not null order by 1 loop
    perform pg_advisory_xact_lock(k);
  end loop;
end $$;

create or replace function public.create_order(payload jsonb) returns jsonb
language plpgsql volatile security definer
set search_path = public
set statement_timeout = '5s'
set lock_timeout = '3s'
as $$
declare
  client  text := private.client_fingerprint();
  v_phone text := public.normalize_sa_phone(payload->>'phone');
  v_coupon text;
  phone_k text;
  fp      text;
  reason  text;
  res     jsonb;
  err_msg text;
begin
  if random() < 0.02 then perform private.prune(); end if;

  if jsonb_typeof(payload) = 'object' then
    v_coupon := nullif(upper(btrim(coalesce(payload->>'coupon', ''))), '');
  end if;
  if v_phone is not null then
    phone_k := private.fingerprint('phone:' || v_phone);
    if jsonb_typeof(payload->'items') = 'array' then
      select string_agg(x, ',' order by x) into fp
        from (select coalesce(e->>'id', '') || ':' || btrim(coalesce(e->>'size', '')) || ':' || coalesce(e->>'qty', '') x
              from jsonb_array_elements(payload->'items') e) t;
      fp := private.fingerprint('order:' || v_phone || '|' || coalesce(fp, ''));
    end if;
  end if;

  -- (1) الأقفال أولاً: الحد العام، ثم IP والجوال والكوبون (بترتيب ثابت داخل lock_keys).
  --     طلبان متزامنان لا يستطيعان قراءة العدّاد نفسه قبل أن يحفظ أحدهما حدثه.
  begin
    perform private.lock_keys(array['order:global', 'order:ip:' || client, 'order:phone:' || phone_k,
                                    case when v_coupon is not null then 'coupon:ip:' || client end,
                                    case when v_coupon is not null then 'coupon:global' end]);
  exception when lock_not_available then
    perform private.log_security('store_busy', client, jsonb_build_object('fn', 'create_order', 'why', 'lock_timeout'));
    return jsonb_build_object('error', 'store_busy', 'message', 'store_busy');
  end;

  -- (2) بعد الحصول على الأقفال: إعادة فحص كل الحدود على بيانات محفوظة فعلاً
  -- الحد العام للمتجر (يحمي من الإغراق الموزّع)
  if (select count(*) from public.orders where created_at > now() - interval '1 minute') >= 20
     or (select count(*) from public.orders where created_at > now() - interval '1 hour') >= 200 then
    reason := 'store_busy';
  end if;

  -- لكل عنوان IP (متساهل نسبياً: عملاء شبكة الجوال نفسها قد يتشاركون العنوان)
  if reason is null and client is not null and (
       private.rate_count('order_ip', client, interval '10 minutes') >= 5
    or private.rate_count('order_ip', client, interval '1 day') >= 30) then
    reason := 'too_many_orders';
  end if;

  if reason is null and phone_k is not null then
    -- لكل رقم جوال
    if private.rate_count('order_phone', phone_k, interval '10 minutes') >= 3
       or private.rate_count('order_phone', phone_k, interval '1 day') >= 10
       or (select count(*) from public.orders o where o.phone = v_phone and created_at > now() - interval '10 minutes') >= 3 then
      reason := 'too_many_orders';
    end if;
    -- الطلب نفسه (الجوال + المنتجات والمقاسات والكميات) خلال 3 دقائق
    if reason is null and fp is not null and private.rate_count('order_fp', fp, interval '3 minutes') > 0 then
      reason := 'duplicate_order';
    end if;
  end if;

  -- تخمين الكوبونات عبر الطلب نفسه: نفس عدّاد check_coupon لكل IP
  if reason is null and v_coupon is not null and client is not null
     and private.rate_count('coupon_ip', client, interval '10 minutes') >= 40 then
    reason := 'coupon_rate_limited';
  end if;

  if reason is not null then
    perform private.log_security(reason, client, jsonb_build_object('fn', 'create_order'));
    return jsonb_build_object('error', reason, 'message', reason);
  end if;

  -- (3) إنشاء الطلب. الكوبون غير الصحيح يُحتسب محاولة (ولا يُرمى خطأ يلغي تسجيلها)،
  --     وأي خطأ تحقق آخر يُرمى كما في 003.
  begin
    res := private.create_order_core(payload);
  exception
    when lock_not_available then
      perform private.log_security('store_busy', client, jsonb_build_object('fn', 'create_order', 'why', 'row_lock_timeout'));
      return jsonb_build_object('error', 'store_busy', 'message', 'store_busy');
    when others then
      get stacked diagnostics err_msg = message_text;
      if err_msg = 'invalid_coupon' then
        if client is not null then insert into private.rate_events (bucket, key) values ('coupon_ip', client); end if;
        insert into private.rate_events (bucket, key) values ('coupon_all', 'all');
        return jsonb_build_object('error', 'invalid_coupon', 'message', 'invalid_coupon');
      end if;
      raise;
  end;

  if client is not null then insert into private.rate_events (bucket, key) values ('order_ip', client); end if;
  if phone_k is not null then insert into private.rate_events (bucket, key) values ('order_phone', phone_k); end if;
  if fp is not null then insert into private.rate_events (bucket, key) values ('order_fp', fp); end if;
  return res;
end $$;
revoke all on function public.create_order(jsonb) from public;
grant execute on function public.create_order(jsonb) to anon, authenticated;

-- التحقق من الكوبون: نفس النتيجة، مع حد لكل IP (40 / 10 دقائق) وحد عام للمتجر (600 / 10 دقائق)
-- ضد التخمين. العدّ والإضافة يتمّان تحت قفل، فالطلبات المتزامنة لا تتجاوز الحد.
create or replace function public.check_coupon(code text) returns int
language plpgsql volatile security definer set search_path = public
set lock_timeout = '3s'
as $$
declare client text := private.client_fingerprint(); n int;
begin
  begin
    perform private.lock_keys(array['coupon:global', 'coupon:ip:' || client]);
  exception when lock_not_available then
    return 0;
  end;
  n := private.rate_count('coupon_all', 'all', interval '10 minutes');
  if n >= 600 then
    if n = 600 then
      perform private.log_security('coupon_global_limited', null, '{}'::jsonb);
      insert into private.rate_events (bucket, key) values ('coupon_all', 'all');
    end if;
    return 0;
  end if;
  if client is not null then
    n := private.rate_count('coupon_ip', client, interval '10 minutes');
    if n >= 40 then
      if n = 40 then
        perform private.log_security('coupon_rate_limited', client, '{}'::jsonb);
        insert into private.rate_events (bucket, key) values ('coupon_ip', client);
      end if;
      return 0;
    end if;
    insert into private.rate_events (bucket, key) values ('coupon_ip', client);
  end if;
  insert into private.rate_events (bucket, key) values ('coupon_all', 'all');
  if code is null or length(code) > 30 then return 0; end if;
  return coalesce((select pct from public.coupons c where c.code = upper(btrim(check_coupon.code)) and c.active), 0);
end $$;
revoke all on function public.check_coupon(text) from public;
grant execute on function public.check_coupon(text) to anon, authenticated;

-- قراءة السجل الأمني للمشرف فقط
create or replace function public.admin_security_events(p_limit int default 200)
returns table (kind text, client text, detail jsonb, created_at timestamptz)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not_admin' using errcode = '42501'; end if;
  return query select e.kind, left(e.client, 12), e.detail, e.created_at
    from private.security_events e order by e.created_at desc limit least(greatest(coalesce(p_limit, 200), 1), 1000);
end $$;
revoke all on function public.admin_security_events(int) from public, anon;
grant execute on function public.admin_security_events(int) to authenticated;

-- الدوال الداخلية: لا تنفيذ مباشر من الواجهة
revoke all on all functions in schema private from public, anon, authenticated;

commit;
