-- ═══════════════════════════════════════════════════════════════════════════
-- 006_rls_privileges_hardening.sql — سد ثغرات الصلاحيات التي لا تغطيها RLS
-- المرحلة D، المهمة 4. لا يُلغي ولا يُضعف أي سياسة موجودة؛ يسحب صلاحيات زائدة فقط.
--
-- نتيجة المراجعة (التفاصيل في DATABASE_MIGRATION_REVIEW.md):
--   الجداول الـ11 كلها RLS مفعّلة، والسياسات صحيحة. لكن Supabase يمنح anon و authenticated
--   افتراضياً كل الصلاحيات على أي جدول في public، ومنها:
--     • TRUNCATE: لا تخضع لـ RLS إطلاقاً. 001 سحبها من anon فقط، فبقيت لـ authenticated،
--       أي أن أي حساب مسجّل (حتى غير مشرف) يستطيع نظرياً تفريغ جدول الطلبات أو المنتجات.
--     • REFERENCES و TRIGGER: لا حاجة لهما للواجهة أو اللوحة.
--   ودوال داخلية تبقى قابلة للاستدعاء من الزائر لأن «revoke from public» لا يسحب منحة
--   anon الصريحة التي يضيفها Supabase.
--
-- ما يغيّره:
--   • سحب TRUNCATE و REFERENCES و TRIGGER على كل جداول public من anon و authenticated.
--   • سحب USAGE على تسلسل أرقام الطلبات من anon و authenticated (يستخدمه create_order فقط).
--     تسلسل المنتجات يبقى لأن اللوحة تُنشئ منتجات.
--   • سحب تنفيذ الدوال الداخلية (المشغّلات والمساعدات) من anon و authenticated.
--   • ضمان تفعيل RLS على الجداول الـ11 (لا يغيّر شيئاً إن كانت مفعّلة).
--
-- ما لا يغيّره: لا سياسة تُحذف أو تُوسَّع. لا تغيير في صلاحيات المشرف على الكتالوج والطلبات.
-- التأثير على البيانات: لا شيء. صلاحيات فقط.
-- التراجع: supabase/rollback/006_down.sql
-- ═══════════════════════════════════════════════════════════════════════════

begin;

do $$
declare t text;
begin
  foreach t in array array['brands', 'categories', 'products', 'store_settings', 'shipping_methods', 'payment_methods',
                           'coupons', 'admin_users', 'orders', 'order_items', 'order_events'] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

revoke truncate, references, trigger on all tables in schema public from anon, authenticated;

revoke all on sequence public.order_number_seq from anon, authenticated;

do $$
declare f text;
begin
  foreach f in array array['public.normalize_sa_phone(text)', 'public.touch_updated_at()', 'public.log_order_status()',
                           'public.free_ship_over()', 'public.order_stock_on_status()'] loop
    if to_regprocedure(f) is not null then
      execute format('revoke all on function %s from public, anon, authenticated', f);
    end if;
  end loop;
end $$;

commit;
