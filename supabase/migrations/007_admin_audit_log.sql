-- ═══════════════════════════════════════════════════════════════════════════
-- 007_admin_audit_log.sql — سجل تدقيق لتغييرات لوحة الإدارة
-- المرحلة D، المهمة 2 (تسجيل العمليات المهمة). يعتمد على مخطط private من 004.
--
-- السبب: تغيير سعر أو كوبون أو رقم واتساب أو إضافة مشرف لا يترك أثراً اليوم.
--   order_events يسجّل حالة الطلب فقط.
--
-- ما يضيفه:
--   • private.audit_log: من غيّر ماذا ومتى (الجدول، العملية، المفتاح، القيم قبل وبعد).
--   • مشغّلات على: products، coupons، store_settings، shipping_methods، payment_methods،
--     brands، admin_users. (الطلبات لها order_events أصلاً.)
--   • public.admin_audit_log(): قراءة للمشرف فقط.
--
-- الخصوصية: لا يسجّل أي بيانات عملاء (الجداول المراقَبة كلها إعدادات وكتالوج).
--   (مراجعة) store_settings: محتواها الحالي معلومات عامة للمتجر (واتساب، البريد، العنوان، السجل
--   التجاري، الرقم الضريبي، معروف، حد الشحن المجاني، أيام الاسترجاع) وكلها is_public = true.
--   مع ذلك، أي إعداد غير عام، أو اسمه يدل على سر (key/secret/token/password…)، أو قيمته تشبه
--   مفتاحاً (JWT أو sb_secret_ أو sk_live_…) تُستبدل قيمته في السجل بـ «[محجوب]»، فلا يُحفظ أي سر.
--   السجل للإضافة فقط: لا يُعدَّل ولا يُحذف صف منه (مشغّل يمنع ذلك)، ولا يقرؤه إلا المشرف عبر دالة.
-- التأثير على البيانات: جدول جديد داخل private فقط. لا تعديل على أي صف موجود.
--   كل تعديل لاحق من اللوحة يضيف صفاً للسجل في نفس المعاملة.
-- التراجع: supabase/rollback/007_down.sql
-- ═══════════════════════════════════════════════════════════════════════════

begin;

create table if not exists private.audit_log (
  id         bigint generated always as identity primary key,
  tbl        text not null,
  op         text not null,
  row_key    text,
  old_row    jsonb,
  new_row    jsonb,
  actor      uuid,
  created_at timestamptz not null default now()
);
create index if not exists audit_log_created on private.audit_log (created_at desc);
revoke all on private.audit_log from public, anon, authenticated;

-- سجل للإضافة فقط: أي تعديل أو حذف أو تفريغ يُرفض (حتى من المالك، ما لم يُعطّل المشغّل عمداً)
create or replace function private.audit_log_append_only() returns trigger
language plpgsql as $$
begin
  raise exception 'audit_log_append_only' using errcode = '42501';
end $$;
drop trigger if exists audit_log_no_update on private.audit_log;
create trigger audit_log_no_update before update or delete on private.audit_log
  for each row execute function private.audit_log_append_only();
drop trigger if exists audit_log_no_truncate on private.audit_log;
create trigger audit_log_no_truncate before truncate on private.audit_log
  for each statement execute function private.audit_log_append_only();

-- حجب القيم الحساسة قبل الحفظ في السجل
create or replace function private.audit_redact(p_tbl text, r jsonb) returns jsonb
language sql immutable as $$
  select case
    when r is null then null
    when p_tbl = 'store_settings' and (
           coalesce((r->>'is_public')::boolean, true) = false
        or coalesce(r->>'key', '') ~* '(secret|token|passw|pwd|api[_-]?key|apikey|service[_-]?role|private|credential|jwt|smtp|webhook|signing|salt|auth)'
        or coalesce(r->>'value', '') ~ '(eyJ[A-Za-z0-9_-]{10,}|sb_secret_|sb_publishable_|sk_(live|test)_|pk_(live|test)_|service_role|-----BEGIN)')
      then r || jsonb_build_object('value', '[محجوب]')
    else r end;
$$;

create or replace function private.audit_row() returns trigger
language plpgsql security definer set search_path = private, public as $$
declare o jsonb; n jsonb; k text;
begin
  if tg_op in ('UPDATE', 'DELETE') then o := to_jsonb(old); end if;
  if tg_op in ('INSERT', 'UPDATE') then n := to_jsonb(new); end if;
  if tg_op = 'UPDATE' and o = n then return new; end if;
  k := coalesce(n, o) ->> tg_argv[0];
  o := private.audit_redact(tg_table_name, o);
  n := private.audit_redact(tg_table_name, n);
  insert into private.audit_log (tbl, op, row_key, old_row, new_row, actor)
    values (tg_table_name, tg_op, k, o, n, auth.uid());
  return coalesce(new, old);
end $$;
revoke all on function private.audit_row() from public, anon, authenticated;
revoke all on function private.audit_redact(text, jsonb) from public, anon, authenticated;
revoke all on function private.audit_log_append_only() from public, anon, authenticated;

do $$
declare r record;
begin
  for r in select * from (values ('products', 'id'), ('coupons', 'code'), ('store_settings', 'key'),
                                 ('shipping_methods', 'key'), ('payment_methods', 'key'), ('brands', 'id'),
                                 ('admin_users', 'user_id')) v(t, k) loop
    execute format('drop trigger if exists audit_%1$s on public.%1$I', r.t);
    execute format('create trigger audit_%1$s after insert or update or delete on public.%1$I for each row execute function private.audit_row(%2$L)', r.t, r.k);
  end loop;
end $$;

create or replace function public.admin_audit_log(p_limit int default 200)
returns table (tbl text, op text, row_key text, old_row jsonb, new_row jsonb, actor uuid, created_at timestamptz)
language plpgsql stable security definer set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'not_admin' using errcode = '42501'; end if;
  return query select a.tbl, a.op, a.row_key, a.old_row, a.new_row, a.actor, a.created_at
    from private.audit_log a order by a.created_at desc limit least(greatest(coalesce(p_limit, 200), 1), 1000);
end $$;
revoke all on function public.admin_audit_log(int) from public, anon;
grant execute on function public.admin_audit_log(int) to authenticated;

commit;
