#!/usr/bin/env bash
# اختبار المرحلة D كاملاً على قاعدة PostgreSQL محلية معزولة (لا يتصل بـ Supabase إطلاقاً).
# الاستخدام: PGHOST=localhost PGUSER=postgres PGPASSWORD=... tests/phase-d/run.sh
# الخطوات: قاعدة جديدة ← 001 + 002 + seed ← «قبل» ← 003..007 ← اختبارات الصلاحيات القديمة + «بعد»
#          ← إعادة تطبيق 003..007 (التكرار آمن) ← التراجع 007..003 ← «قبل» مرة أخرى ← إعادة التطبيق ← «بعد».
set -euo pipefail
export PGOPTIONS="${PGOPTIONS:-} -c client_min_messages=warning"
cd "$(dirname "$0")/../.."
DB="${PHASE_D_DB:-raqi_phase_d}"
case "$DB" in raqi_*) ;; *) echo "اسم القاعدة يجب أن يبدأ بـ raqi_ (حماية من تشغيله على قاعدة أخرى)"; exit 1;; esac
P="psql -X -q -v ON_ERROR_STOP=1 -d $DB"
step() { echo; echo "══ $*"; }
apply_up()   { for f in 003_order_validation 004_order_abuse_protection 005_storage_hardening 006_rls_privileges_hardening 007_admin_audit_log; do $P -f supabase/migrations/$f.sql >/dev/null; echo "  ✓ $f"; done; }
apply_down() { for f in 007 006 005 004 003; do $P -f supabase/rollback/${f}_down.sql >/dev/null; echo "  ✓ ${f}_down"; done; }
quiet() { "$@" 2>&1 | grep -E "FAIL|ERROR|BEFORE:|AFTER:|كل الاختبارات" || true; "$@" >/dev/null 2>&1; }

step "قاعدة محلية جديدة: $DB"
psql -X -q -d postgres -c "drop database if exists $DB" -c "create database $DB" >/dev/null
for f in tests/supabase-local-stub.sql supabase/migrations/001_schema.sql supabase/migrations/002_orders_rpc.sql supabase/seed.sql; do $P -f $f >/dev/null; done
echo "  ✓ stub + 001 + 002 + seed"
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
# هيكل القاعدة وصلاحياتها كاملة. تُرتَّب الأسطر لأن pg_dump قد يغيّر ترتيب المنح دون اختلاف في المعنى.
schema() { pg_dump -s -d "$DB" --no-owner | grep -v -e '^--' -e '^$' -e '^\\restrict' -e '^\\unrestrict' | sed 's/[[:space:]]*$//' | LC_ALL=C sort > "$1"; }
schema "$TMP/base.sql"

step "الفحص المسبق (preflight) في وضع القراءة فقط: يجب أن يعمل دون أي كتابة"
PGOPTIONS="$PGOPTIONS -c default_transaction_read_only=on" $P -AtF '¦' -f supabase/checks/phase_d_preflight.sql > "$TMP/pre.txt"
awk -F'¦' '$6=="⚠️"{print "  ⚠️ "$1"#"$2" "$3}' "$TMP/pre.txt"
if [ "$(awk -F'¦' '$6=="⚠️" && !($1==1 && $2==15)' "$TMP/pre.txt" | wc -l)" = 0 ]; then echo "  ✓ $(wc -l < "$TMP/pre.txt") صفاً، كلها مطابقة (عدا #15: لا مشرف في القاعدة المحلية)"; else echo "  ✗ اختلافات غير متوقعة"; exit 1; fi
# يكتشف تغيّر تعريف سياسة أو صلاحية حتى لو بقي العدد نفسه
$P -c "begin; alter policy products_read on public.products using (true); grant insert on public.orders to anon;" \
   -c "\\o $TMP/pre2.txt" -c "\\pset format unaligned" -c "\\pset fieldsep '¦'" -c "\\pset tuples_only on" -f supabase/checks/phase_d_preflight.sql -c "rollback" >/dev/null
if grep -q "products_read¦.*⚠️" "$TMP/pre2.txt" && grep -q "orders ← anon¦.*⚠️" "$TMP/pre2.txt"; then echo "  ✓ تغيير تعريف سياسة RLS أو منح صلاحية يظهر ⚠️ (والعدد لم يتغير)"; else echo "  ✗ لم يُكتشف التغيير"; exit 1; fi

step "قبل: نقاط الضعف موجودة"; quiet $P -f tests/phase-d/before.test.sql
step "اختبارات الصلاحيات الحالية على النسخة القديمة"; quiet $P -f tests/supabase-rls.test.sql
step "تطبيق 003..007"; apply_up
step "اختبارات الصلاحيات الحالية بعد التطبيق (لا تراجع في أي حماية)"; quiet $P -f tests/supabase-rls.test.sql
step "بعد"; quiet $P -f tests/phase-d/after.test.sql
step "إعادة تطبيق 003..007 مرة ثانية (يجب ألا يفشل)"; apply_up; quiet $P -f tests/phase-d/after.test.sql
step "التراجع 007..003"; apply_down
step "قبل (بعد التراجع): يجب أن يعود السلوك القديم تماماً"; quiet $P -f tests/phase-d/before.test.sql
quiet $P -f tests/supabase-rls.test.sql
schema "$TMP/rolled.sql"
PGOPTIONS="$PGOPTIONS -c default_transaction_read_only=on" $P -AtF '¦' -f supabase/checks/phase_d_preflight.sql > "$TMP/pre3.txt"
if [ "$(awk -F'¦' '$6=="⚠️" && !($1==1 && $2==15)' "$TMP/pre3.txt" | wc -l)" = 0 ]; then echo "  ✓ الفحص المسبق بعد التراجع: كل الأقسام (السياسات والصلاحيات وإعدادات الدوال) عادت ✅"; else awk -F'¦' '$6=="⚠️"' "$TMP/pre3.txt"; exit 1; fi
if diff -u "$TMP/base.sql" "$TMP/rolled.sql" > "$TMP/diff.txt"; then echo "  ✓ هيكل القاعدة بعد التراجع مطابق تماماً للأصل (pg_dump)";
else echo "  ✗ اختلاف بعد التراجع:"; head -60 "$TMP/diff.txt"; exit 1; fi
step "إعادة التطبيق بعد التراجع"; apply_up; quiet $P -f tests/phase-d/after.test.sql
step "التحقق أن الاختبارات لم تترك بيانات"
$P -tAc "select 'orders=' || (select count(*) from public.orders) || ' products=' || (select count(*) from public.products) || ' stock_set=' || (select count(*) from public.products where stock is not null)"
step "الفحص اللاحق (postflight) في وضع القراءة فقط"
PGOPTIONS="$PGOPTIONS -c default_transaction_read_only=on" $P -AtF '¦' -f supabase/checks/phase_d_postflight.sql > "$TMP/post.txt"
if [ "$(awk -F'¦' '$5=="⚠️"' "$TMP/post.txt" | wc -l)" = 0 ]; then echo "  ✓ $(wc -l < "$TMP/post.txt") فحصاً، لا اختلاف"; else awk -F'¦' '$5=="⚠️"' "$TMP/post.txt"; exit 1; fi
step "اختبارات التزامن (قاعدة منفصلة)"; bash tests/phase-d/concurrency.sh | grep -E "✗|النتيجة"; [ "${PIPESTATUS[0]}" = 0 ] || exit 1
echo; echo "نجحت كل خطوات المرحلة D"
