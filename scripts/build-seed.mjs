#!/usr/bin/env node
// يحوّل products.json إلى supabase/seed.sql لترحيل البيانات إلى Supabase.
// - لا يحذف products.json ولا يغيّره.
// - آمن لإعادة التشغيل: يحدّث الصفوف الموجودة بالرقم نفسه (upsert).
// - ينتهي الملف باستعلام مطابقة يقارن العدد بما في products.json.
// الاستخدام: node scripts/build-seed.mjs  ثم الصق supabase/seed.sql في SQL Editor في Supabase.
import { readFileSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const data = JSON.parse(readFileSync(join(root, 'products.json'), 'utf8'));

const q = (v) => (v === null || v === undefined ? 'null' : "'" + String(v).replace(/'/g, "''") + "'");
const arr = (a) => (Array.isArray(a) && a.length ? 'array[' + a.map(q).join(', ') + ']::text[]' : "'{}'::text[]");
const num = (v) => (Number(v) > 0 ? String(Number(v)) : 'null');

// الأقسام: مفتاح القسم الأساسي = أول مفتاح في k، والاسم = cat
const cats = new Map();
for (const p of data.products) {
  const key = (p.k || [])[0];
  if (key && p.cat && !cats.has(key)) cats.set(key, p.cat);
}
const brandIds = new Set(data.brands.map((b) => b.id));
const bad = data.products.filter((p) => p.brand && !brandIds.has(p.brand));
if (bad.length) { console.error('منتجات بعلامة غير معرّفة: ' + bad.map((p) => p.id).join(', ')); process.exit(1); }

const L = [];
L.push('-- مولَّد تلقائياً من products.json بواسطة scripts/build-seed.mjs — لا تعدّله يدوياً.');
L.push('-- آخر تحديث للكتالوج: ' + (data.updated || ''));
L.push('begin;');
L.push('');
L.push('-- العلامات التجارية');
data.brands.forEach((b, i) => {
  L.push(`insert into public.brands (id, name, logo, ticker, visible, sort) values (${q(b.id)}, ${q(b.name)}, ${q(b.logo || '')}, ${b.ticker !== false}, ${b.visible !== false}, ${i})
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;`);
});
L.push('');
L.push('-- الأقسام');
[...cats].forEach(([key, name], i) => {
  L.push(`insert into public.categories (key, name, sort) values (${q(key)}, ${q(name)}, ${i}) on conflict (key) do update set name = excluded.name, sort = excluded.sort;`);
});
L.push('');
L.push('-- المنتجات (' + data.products.length + ')');
for (const p of data.products) {
  L.push(`insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  ${p.id}, ${q(p.slug)}, ${q(p.name)}, ${q(p.cat)}, ${arr(p.k)}, ${p.brand ? q(p.brand) : 'null'}, ${num(p.price)}, ${Number(p.price) > 0 ? num(p.old) : 'null'}, ${q(p.status || 'draft')}, ${arr(p.f)},
  ${q(p.tagline)}, ${q(p.bg)}, ${q(p.img)}, ${q(p.img2)}, ${arr(p.gallery)}, ${arr(p.sizes)}, ${p.source ? q(JSON.stringify(p.source)) + '::jsonb' : 'null'})
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;`);
}
L.push(`select setval('public.products_id_seq', greatest((select max(id) from public.products), 1));`);
L.push('');
L.push('-- الإعدادات (القيم الحالية من products.json)');
for (const [k, v] of Object.entries(data.settings || {})) {
  L.push(`insert into public.store_settings (key, value, is_public) values (${q(k)}, ${q(v)}, true) on conflict (key) do update set value = excluded.value;`);
}
L.push('');
L.push('-- طرق الشحن والدفع كما في صفحة إتمام الطلب الحالية');
[['std', 'شحن عادي (3–5 أيام عمل)', 25], ['fast', 'شحن سريع (1–2 يوم عمل)', 45], ['pickup', 'استلام من المتجر / يُتفق عليه', 0]].forEach(([k, l, f], i) =>
  L.push(`insert into public.shipping_methods (key, label, fee, sort) values (${q(k)}, ${q(l)}, ${f}, ${i}) on conflict (key) do nothing;`));
[['transfer', 'تحويل بنكي'], ['cod', 'الدفع عند الاستلام'], ['link', 'رابط دفع إلكتروني'], ['agree', 'يُتفق عليها']].forEach(([k, l], i) =>
  L.push(`insert into public.payment_methods (key, label, sort) values (${q(k)}, ${q(l)}, ${i}) on conflict (key) do nothing;`));
L.push('');
L.push('-- كود الخصم الموجود في المتجر الحالي (RAQI10 = 10%). يُعطَّل أو يُغيَّر من لوحة التحكم.');
L.push(`insert into public.coupons (code, pct, active) values ('RAQI10', 10, true) on conflict (code) do nothing;`);
L.push('');
L.push('commit;');
L.push('');
const active = data.products.filter((p) => p.status === 'active').length;
L.push('-- مطابقة الترحيل: يجب أن تكون كل القيم true');
L.push(`select (select count(*) from public.products) = ${data.products.length} as products_ok,
       (select count(*) from public.products where status = 'active') = ${active} as active_ok,
       (select count(*) from public.brands) = ${data.brands.length} as brands_ok,
       (select count(*) from public.products where price is not null) = ${data.products.filter((p) => Number(p.price) > 0).length} as prices_ok;`);

writeFileSync(join(root, 'supabase/seed.sql'), L.join('\n') + '\n');
console.log('supabase/seed.sql: ' + data.products.length + ' منتج (' + active + ' ظاهر)، ' + data.brands.length + ' علامة، ' + cats.size + ' قسم');
