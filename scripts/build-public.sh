#!/usr/bin/env bash
# يبني نسخة النشر العامة من فرع (الافتراضي: الفرع الحالي) في مجلد، ثم يفحص أنها خالية من ملفات التطوير.
# الاستخدام: scripts/build-public.sh <مجلد-الإخراج> [الفرع]
# لا يرفع شيئاً: الرفع إلى مستودع المعاينة أو الموقع الرسمي خطوة منفصلة بعد الاعتماد.
set -euo pipefail
OUT="${1:?اكتب مجلد الإخراج}"; REF="${2:-HEAD}"
cd "$(dirname "$0")/.."
mkdir -p "$OUT"
git archive "$REF" | tar -x -C "$OUT"
# ممنوع في النشر العام:
BAD=$(cd "$OUT" && find . \( -name '*.md' -o -name '*.sql' -o -name 'products.json' -o -name 'admin.html' -o -name 'Main.dc.html' \
  -o -path './supabase*' -o -path './tests*' -o -path './scripts*' -o -path './migration*' -o -path './.claude*' -o -path './.netlify*' -o -name '.gitattributes' \) -print)
if [ -n "$BAD" ]; then echo "خطأ: ملفات تطوير في نسخة النشر:"; echo "$BAD"; exit 1; fi
# مطلوب للموقع:
for f in index.html Product.dc.html Checkout.dc.html Account.dc.html Card.dc.html about.html privacy.html terms.html \
         raqi-store.js js/config.js _runtime/support.js admin/index.html admin/admin.js robots.txt sitemap.xml .nojekyll; do
  [ -e "$OUT/$f" ] || { echo "خطأ: ملف مطلوب مفقود: $f"; exit 1; }
done
echo "نسخة النشر جاهزة في $OUT ($(cd "$OUT" && find . -type f | wc -l) ملفاً)، ولا تحتوي ملفات تطوير."
