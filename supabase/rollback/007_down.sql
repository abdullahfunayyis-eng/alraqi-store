-- تراجع 007: إزالة مشغّلات وسجل التدقيق.
-- تحذير: يحذف private.audit_log وما فيه من سجلات. صدّره أولاً إن أردت الاحتفاظ به:
--   select * from private.audit_log order by id;
begin;
do $$
declare t text;
begin
  foreach t in array array['products', 'coupons', 'store_settings', 'shipping_methods', 'payment_methods', 'brands', 'admin_users'] loop
    execute format('drop trigger if exists audit_%1$s on public.%1$I', t);
  end loop;
end $$;
drop function if exists public.admin_audit_log(int);
drop function if exists private.audit_row();
drop table if exists private.audit_log;   -- يحذف معه مشغّلي منع التعديل
drop function if exists private.audit_log_append_only();
drop function if exists private.audit_redact(text, jsonb);
commit;
