#!/usr/bin/env bash
# اختبارات تزامن فعلية للمرحلة D على قاعدة PostgreSQL محلية معزولة (لا يتصل بـ Supabase إطلاقاً).
# كل سيناريو يفتح عدة جلسات psql حقيقية منفصلة، توقفها «بوابة» (قفل استشاري) حتى تتصل كلها،
# ثم تُفتح البوابة فتنطلق الطلبات في اللحظة نفسها. بعدها تُعدّ النتائج من الردود ومن القاعدة.
#
# الاستخدام: PGHOST=localhost PGUSER=postgres PGPASSWORD=... tests/phase-d/concurrency.sh
#   CONC_DB=raqi_conc   اسم القاعدة (يجب أن يبدأ بـ raqi_)
#   MIG_DIR=...         مجلد ملفات الترحيل (افتراضياً supabase/migrations). يُستخدم لتشغيل
#                       الاختبارات نفسها على النسخة القديمة لإثبات أن المشكلة كانت موجودة.
set -uo pipefail
export PGOPTIONS="${PGOPTIONS:-} -c client_min_messages=warning"
cd "$(dirname "$0")/../.."
DB="${CONC_DB:-raqi_conc}"
MIG="${MIG_DIR:-supabase/migrations}"
case "$DB" in raqi_*) ;; *) echo "اسم القاعدة يجب أن يبدأ بـ raqi_"; exit 1;; esac
P="psql -X -q -v ON_ERROR_STOP=1 -d $DB"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
FAILS=0; PASSES=0
pass() { PASSES=$((PASSES+1)); echo "  ✓ $*"; }
fail() { FAILS=$((FAILS+1)); echo "  ✗ $*"; }
check() { if [ "$2" = "$3" ]; then pass "$1 (= $3)"; else fail "$1: المتوقع $3، الفعلي $2"; fi; }

echo "══ قاعدة محلية جديدة: $DB (الترحيلات من $MIG)"
psql -X -q -d postgres -c "drop database if exists $DB" -c "create database $DB" >/dev/null
for f in tests/supabase-local-stub.sql supabase/migrations/001_schema.sql supabase/migrations/002_orders_rpc.sql supabase/seed.sql \
         $MIG/003_order_validation.sql $MIG/004_order_abuse_protection.sql $MIG/005_storage_hardening.sql \
         $MIG/006_rls_privileges_hardening.sql $MIG/007_admin_audit_log.sql; do
  $P -f "$f" >/dev/null || { echo "فشل تطبيق $f"; exit 1; }
done

# تصفير البيانات التجريبية بين السيناريوهات (قاعدة الاختبار فقط)
reset_state() {
  $P >/dev/null <<'SQL'
delete from public.order_events; delete from public.order_items; delete from public.orders;
delete from private.rate_events; delete from private.security_events;
update public.products set price = 199, stock = null, status = 'active' where id = 40;   -- شماغ بلا مقاسات
update public.products set price = 259, stock = null, status = 'active' where id = 96;   -- حذاء 40–45
update public.coupons set active = true, pct = 10 where code = 'RAQI10';
SQL
}

# تشغيل N عامل متزامنين. $1 = العدد، $2 = دالة تطبع SQL العامل رقم i
# البوابة: جلسة تحجز قفلاً حصرياً؛ كل عامل ينتظر قفلاً مشتركاً عليه، ثم تُفتح البوابة بعد أن يتصل الجميع.
run_workers() {
  local n=$1 gen=$2 i
  rm -f "$TMP"/out.*
  psql -X -q -d "$DB" >/dev/null 2>&1 <<SQL &
select pg_advisory_lock(77, 77);
do \$\$ declare t int := 0; begin
  loop
    exit when (select count(*) from pg_locks where locktype = 'advisory' and classid = 77 and objid = 77 and not granted) >= $n or t > 400;
    perform pg_sleep(0.05); t := t + 1;
  end loop; end \$\$;
select pg_advisory_unlock(77, 77);
SQL
  local gate=$!
  sleep 0.3
  for i in $(seq 1 "$n"); do
    { echo "select pg_advisory_lock_shared(77, 77); select pg_advisory_unlock_shared(77, 77);"; $gen "$i"; } \
      | psql -X -qtA -d "$DB" > "$TMP/out.$i" 2>&1 &
  done
  wait
}
count_out() { cat "$TMP"/out.* 2>/dev/null | grep -c -- "$1" || true; }
q() { $P -tAc "$1"; }

order_json() { # $1 phone, $2 items json, $3 coupon(optional)
  local c=""; [ -n "${3:-}" ] && c=",\"coupon\":\"$3\""
  echo "{\"name\":\"عميل تزامن\",\"phone\":\"$1\",\"city\":\"الرياض\",\"ship\":\"std\",\"pay\":\"cod\"$c,\"items\":$2}"
}
phone() { printf '05%08d' "$1"; }

# ── 1) المخزون: طلبات متزامنة على آخر 5 قطع ──
echo; echo "══ 1) المخزون: 15 طلباً متزامناً على منتج مخزونه 5"
reset_state; q "update public.products set stock = 5 where id = 40" >/dev/null
w_stock_core() { echo "select private.create_order_core('$(order_json "$(phone $((1000+$1)))" '[{"id":40,"qty":1}]')'::jsonb)::text;"; }
run_workers 15 w_stock_core
check "نواة الطلب (قفل الصفوف وحده): طلبات نجحت" "$(count_out '"number"')" 5
check "رُفضت بنفاد المخزون" "$(count_out out_of_stock)" 10
check "المخزون النهائي" "$(q 'select stock from public.products where id = 40')" 0
check "الطلبات المحفوظة" "$(q 'select count(*) from public.orders')" 5

reset_state; q "update public.products set stock = 5 where id = 40" >/dev/null
w_stock_api() { echo "set role anon; select public.create_order('$(order_json "$(phone $((2000+$1)))" '[{"id":40,"qty":1}]')'::jsonb)::text;"; }
run_workers 15 w_stock_api
check "عبر create_order للزائر: طلبات نجحت" "$(count_out '"number"')" 5
check "المخزون النهائي لم يصبح سالباً" "$(q 'select stock from public.products where id = 40')" 0

# ── 2) Deadlock: منتجان بترتيبين متعاكسين، مع إلغاء طلب في الوقت نفسه ──
echo; echo "══ 2) منع Deadlock: 20 طلباً بترتيبين متعاكسين + إلغاء طلب متزامن"
reset_state; q "update public.products set stock = 100 where id in (40, 96)" >/dev/null
q "select private.create_order_core('$(order_json "$(phone 3999)" '[{"id":96,"size":"42","qty":3},{"id":40,"qty":3}]')'::jsonb)" >/dev/null
w_dead() {
  if [ "$1" -eq 1 ]; then echo "update public.orders set status = 'cancelled' where phone = '966$(phone 3999 | cut -c2-)'; select 'cancelled';"
  elif [ $(( $1 % 2 )) -eq 0 ]; then echo "select private.create_order_core('$(order_json "$(phone $((3000+$1)))" '[{"id":40,"qty":1},{"id":96,"size":"42","qty":1}]')'::jsonb)::text;"
  else echo "select private.create_order_core('$(order_json "$(phone $((3000+$1)))" '[{"id":96,"size":"43","qty":1},{"id":40,"qty":1}]')'::jsonb)::text;"; fi
}
run_workers 21 w_dead
check "أخطاء Deadlock" "$(count_out -i deadlock)" 0
check "طلبات نجحت" "$(count_out '"number"')" 20
check "مخزون المنتج 40 (100 − 3 + 3 مُعادة − 20)" "$(q 'select stock from public.products where id = 40')" 80
check "مخزون المنتج 96" "$(q 'select stock from public.products where id = 96')" 80

# ── 3) تعديل السعر والأرشفة بالتزامن مع الطلب ──
echo; echo "══ 3) تعديل السعر والأرشفة أثناء إنشاء الطلب"
reset_state
psql -X -q -d "$DB" -c "begin; update public.products set price = 300 where id = 40; select pg_sleep(1.5); commit;" >/dev/null 2>&1 &
sleep 0.5
R=$(q "select private.create_order_core('$(order_json "$(phone 4001)" '[{"id":40,"qty":1}]')'::jsonb)->'items'->0->>'price'"); wait
check "الطلب انتظر تعديل السعر وحُسب بالسعر الجديد" "$R" 300.00

reset_state
psql -X -q -d "$DB" -c "begin; update public.products set status = 'archived' where id = 40; select pg_sleep(1.5); commit;" >/dev/null 2>&1 &
sleep 0.5
R=$(q "select private.create_order_core('$(order_json "$(phone 4002)" '[{"id":40,"qty":1}]')'::jsonb)::text" 2>&1); wait
check "منتج أُرشف أثناء الطلب ⇒ مرفوض" "$(echo "$R" | grep -c product_unavailable)" 1
check "لم يُحفظ أي طلب" "$(q 'select count(*) from public.orders')" 0

reset_state
psql -X -q -d "$DB" -c "begin; update public.products set status = 'archived' where id = 40; select pg_sleep(1.5); rollback;" >/dev/null 2>&1 &
sleep 0.5
R=$(q "select private.create_order_core('$(order_json "$(phone 4003)" '[{"id":40,"qty":1}]')'::jsonb) ? 'number'"); wait
check "أرشفة أُلغيت (rollback) ⇒ الطلب يُقبل بعد انتظارها" "$R" t

reset_state
# الطلب يبدأ أولاً ويحجز الصف: تعديل السعر ينتظر حتى يُحفظ الطلب بالسعر الذي رآه
psql -X -q -d "$DB" -c "begin; select private.create_order_core('$(order_json "$(phone 4004)" '[{"id":40,"qty":1}]')'::jsonb); select pg_sleep(1.5); commit;" >/dev/null 2>&1 &
sleep 0.5
T0=$(date +%s%N); q "update public.products set price = 310 where id = 40" >/dev/null; T1=$(date +%s%N); wait
check "تعديل السعر انتظر انتهاء الطلب (≥ 0.7 ث)" "$(( (T1-T0)/1000000 >= 700 ))" 1
check "الطلب حُفظ بالسعر الذي رآه (199)" "$(q "select price from public.order_items limit 1")" 199.00
check "السعر الجديد محفوظ بعده" "$(q 'select price from public.products where id = 40')" 310.00

reset_state
psql -X -q -d "$DB" -c "begin; update public.coupons set active = false where code = 'RAQI10'; select pg_sleep(1.5); commit;" >/dev/null 2>&1 &
sleep 0.5
R=$(q "set role anon; select public.create_order('$(order_json "$(phone 4005)" '[{"id":40,"qty":1}]' raqi10)'::jsonb)->>'error'"); wait
check "كوبون عُطّل أثناء الطلب ⇒ مرفوض" "$R" invalid_coupon

# ── 4) الحد العام للمتجر ──
echo; echo "══ 4) الحد العام: 30 طلباً متزامناً من أجهزة وأرقام مختلفة (الحد 20 / دقيقة)"
reset_state
w_global() { echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"198.51.100.$1\"}'; select public.create_order('$(order_json "$(phone $((5000+$1)))" '[{"id":40,"qty":1}]')'::jsonb)::text;"; }
run_workers 30 w_global
check "طلبات نجحت" "$(count_out '"number"')" 20
check "رُفضت store_busy" "$(count_out store_busy)" 10
check "الطلبات المحفوظة" "$(q 'select count(*) from public.orders')" 20

# ── 5) حد عنوان IP ──
echo; echo "══ 5) حد IP: 12 طلباً متزامناً من جهاز واحد بأرقام مختلفة (الحد 5 / 10 دقائق)"
reset_state
w_ip() { echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"203.0.113.9\"}'; select public.create_order('$(order_json "$(phone $((6000+$1)))" '[{"id":40,"qty":1}]')'::jsonb)::text;"; }
run_workers 12 w_ip
check "طلبات نجحت" "$(count_out '"number"')" 5
check "رُفضت too_many_orders" "$(count_out too_many_orders)" 7

# ── 6) حد رقم الجوال ──
echo; echo "══ 6) حد الجوال: 8 طلبات متزامنة مختلفة من رقم واحد (الحد 3 / 10 دقائق)"
reset_state
w_phone() { echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"192.0.2.$1\"}'; select public.create_order('$(order_json "$(phone 7000)" "[{\"id\":40,\"qty\":$1}]")'::jsonb)::text;"; }
run_workers 8 w_phone
check "طلبات نجحت" "$(count_out '"number"')" 3
check "رُفضت too_many_orders" "$(count_out too_many_orders)" 5

# ── 7) الطلب المكرر ──
echo; echo "══ 7) التكرار: 6 نسخ متزامنة من الطلب نفسه (نقر مزدوج)"
reset_state
w_dup() { echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"192.0.2.$((100+$1))\"}'; select public.create_order('$(order_json "$(phone 7100)" '[{"id":40,"qty":1}]')'::jsonb)::text;"; }
run_workers 6 w_dup
check "طلب واحد فقط نجح" "$(count_out '"number"')" 1
check "رُفضت duplicate_order" "$(count_out duplicate_order)" 5

# ── 8) الكوبونات ──
echo; echo "══ 8) الكوبونات: 60 فحصاً متزامناً من جهاز واحد (الحد 40 / 10 دقائق)"
reset_state
w_coupon() { echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"203.0.113.50\"}'; select 'pct=' || public.check_coupon('raqi10');"; }
run_workers 60 w_coupon
check "فحوص خُدمت (أعادت 10)" "$(count_out 'pct=10')" 40
check "فحوص أوقفها الحد (أعادت 0)" "$(count_out 'pct=0')" 20
check "تسجيل الإيقاف في السجل الأمني مرة واحدة" "$(q "select count(*) from private.security_events where kind = 'coupon_rate_limited'")" 1

echo; echo "══ 9) تخمين الكوبون عبر الطلب نفسه: 50 طلباً متزامناً بكوبونات خاطئة من جهاز واحد"
reset_state
w_guess() { echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"203.0.113.60\"}'; select public.create_order('$(order_json "$(phone $((8000+$1)))" '[{"id":40,"qty":1}]' "GUESS$1")'::jsonb)::text;"; }
run_workers 50 w_guess
check "محاولات احتُسبت (invalid_coupon)" "$(count_out '"invalid_coupon"')" 40
check "محاولات أوقفها الحد (coupon_rate_limited)" "$(count_out coupon_rate_limited)" 10
check "لم يُحفظ أي طلب" "$(q 'select count(*) from public.orders')" 0

echo; echo "══ 10) فحص الكوبون والطلب معاً من الجهاز نفسه (عدّاد مشترك): 30 + 30 متزامنة"
reset_state
w_mix() {
  if [ $(( $1 % 2 )) -eq 0 ]; then echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"203.0.113.70\"}'; select 'pct=' || public.check_coupon('NOPE$1');"
  else echo "set role anon; set request.headers = '{\"cf-connecting-ip\":\"203.0.113.70\"}'; select public.create_order('$(order_json "$(phone $((8500+$1)))" '[{"id":40,"qty":1}]' "NOPE$1")'::jsonb)::text;"; fi
}
run_workers 60 w_mix
SERVED=$(q "select (select count(*) from private.rate_events where bucket = 'coupon_ip') - (select count(*) from private.security_events where kind = 'coupon_rate_limited' and detail = '{}'::jsonb)")
check "المحاولات المحتسبة من الطريقين معاً لم تتجاوز الحد" "$SERVED" 40
check "كل طلبات الكوبون أُجيبت: محتسبة أو موقوفة بالحد" "$(( $(count_out '"invalid_coupon"') + $(count_out coupon_rate_limited) ))" 30

reset_state
echo
echo "النتيجة: $PASSES نجح، $FAILS فشل"
[ "$FAILS" -eq 0 ]
