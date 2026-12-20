-- تراجع 004: إعادة create_order إلى نسخة 003، و check_coupon إلى نسخة 002، وحذف جداول الحدود.
-- يشترط ألا يكون 007 مطبقاً (يعتمد على مخطط private): طبّق 007_down.sql أولاً.
-- تحذير: يحذف private.rate_events و private.security_events و private.secrets.
begin;
drop function if exists public.admin_security_events(int);
drop function if exists public.create_order(jsonb);
alter function private.create_order_core(jsonb) set schema public;
alter function public.create_order_core(jsonb) rename to create_order;
revoke all on function public.create_order(jsonb) from public;
grant execute on function public.create_order(jsonb) to anon, authenticated;

drop function if exists public.check_coupon(text);
create function public.check_coupon(code text) returns int
language sql stable security definer set search_path = public as $$
  select coalesce((select pct from public.coupons c where c.code = upper(trim(check_coupon.code)) and c.active), 0);
$$;
revoke all on function public.check_coupon(text) from public;
grant execute on function public.check_coupon(text) to anon, authenticated;

drop function if exists private.lock_keys(text[]);
drop function if exists private.prune();
drop function if exists private.log_security(text, text, jsonb);
drop function if exists private.rate_count(text, text, interval);
drop function if exists private.client_fingerprint();
drop function if exists private.fingerprint(text);
drop table if exists private.security_events;
drop table if exists private.rate_events;
drop table if exists private.secrets;
drop schema if exists private;   -- يفشل عمداً إن بقي فيه شيء غير متوقع
commit;
