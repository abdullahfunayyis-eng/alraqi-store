-- تراجع 006: إعادة الصلاحيات كما كانت حرفياً بعد 001 + 002 (وهذا يعيد الثغرات الموثّقة؛
-- لا يُستخدم إلا عند عطل مؤكد). لا يلمس RLS ولا السياسات.
begin;
-- الجداول: كما منحها Supabase افتراضياً، ثم ما سحبه 001
grant truncate, references, trigger on all tables in schema public to anon, authenticated;
revoke truncate on all tables in schema public from anon;
revoke all on public.orders, public.order_items, public.order_events, public.coupons, public.admin_users from anon;
-- تسلسل أرقام الطلبات: كما كان (001 سحب usage و select من anon فقط)
grant all on sequence public.order_number_seq to authenticated;
grant update on sequence public.order_number_seq to anon;
-- الدوال الداخلية
grant execute on function public.touch_updated_at(), public.log_order_status() to public;
grant execute on function public.touch_updated_at(), public.log_order_status(), public.normalize_sa_phone(text) to anon, authenticated;
commit;
