#!/usr/bin/env node
// يدمج إضافات ملف التصميم (migration/merge-map.json) في products.json.
// - لا يحذف أي منتج ولا يغيّر أرقام المنتجات الحالية ولا أسعارها.
// - آمن لإعادة التشغيل: النتيجة نفسها كل مرة.
// - يتحقق من وجود كل صورة يشير إليها الكتالوج قبل الحفظ.
// الاستخدام: node scripts/merge-canvas.mjs [--check]
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const checkOnly = process.argv.includes('--check');
const data = JSON.parse(readFileSync(join(root, 'products.json'), 'utf8'));
const map = JSON.parse(readFileSync(join(root, 'migration/merge-map.json'), 'utf8'));
const before = JSON.parse(JSON.stringify(data));
const byId = new Map(data.products.map((p) => [p.id, p]));
const fail = (m) => { console.error('خطأ: ' + m); process.exit(1); };
const uniq = (a) => [...new Set(a.filter(Boolean))];
const slugOf = (p) => p.name.trim().replace(/[^\p{L}\p{N}]+/gu, '-').replace(/^-|-$/g, '') + '-' + p.id;

// 1) العلامات الجديدة (إن لم تكن موجودة)
for (const b of map.brands_add) if (!data.brands.some((x) => x.id === b.id)) data.brands.push({ ...b });

// 2) إثراء المنتجات الموجودة
for (const e of map.enrich) {
  const p = byId.get(e.id) || fail('المنتج ' + e.id + ' غير موجود');
  if (e.gallery) p.gallery = uniq([...(p.gallery || []), ...e.gallery]).filter((g) => g !== p.img && g !== p.img2);
  if (e.img && !p.img) p.img = e.img; // لا نستبدل صورة رئيسية موجودة
}
for (const f of map.image_fixes) {
  const p = byId.get(f.id) || fail('المنتج ' + f.id + ' غير موجود');
  p.img = f.img; p.img2 = f.img2;
  if (p.gallery) p.gallery = p.gallery.filter((g) => g !== p.img && g !== p.img2);
}
for (const [brand, ids] of Object.entries(map.brand_set)) {
  if (!data.brands.some((b) => b.id === brand)) fail('العلامة ' + brand + ' غير معرّفة');
  for (const id of ids) {
    const p = byId.get(id) || fail('المنتج ' + id + ' غير موجود');
    if (!p.brand) p.brand = brand; // لا نغيّر علامة محددة مسبقاً
  }
}
for (const c of map.categories) for (const id of c.ids) {
  const p = byId.get(id) || fail('المنتج ' + id + ' غير موجود');
  p.cat = c.name;
  p.k = uniq([c.key, ...(p.k || []).filter((k) => k !== c.key)]);
}

// 3) المنتجات الجديدة (تُضاف كمسودات)
for (const a of map.add) {
  const cur = byId.get(a.id);
  if (cur && (!cur.source || cur.source.canvas_id !== a.source.canvas_id)) fail('الرقم ' + a.id + ' مستخدم لمنتج آخر');
  if (!cur) { const p = { ...a }; data.products.push(p); byId.set(p.id, p); }
}

// 4) الحالة والرابط المختصر
const drafts = new Set(map.draft_ids);
for (const p of data.products) {
  if (!p.status) p.status = drafts.has(p.id) ? 'draft' : 'active';
  if (!p.slug) p.slug = slugOf(p);
}

// 5) التحقق
const ids = data.products.map((p) => p.id);
if (new Set(ids).size !== ids.length) fail('أرقام منتجات مكررة');
const slugs = data.products.map((p) => p.slug);
if (new Set(slugs).size !== slugs.length) fail('روابط مختصرة مكررة');
for (const p of before.products) {
  const q = byId.get(p.id);
  if (!q) fail('اختفى المنتج ' + p.id);
  if (q.price !== p.price || q.old !== p.old || q.name !== p.name) fail('تغيّر سعر أو اسم المنتج ' + p.id);
}
const missing = [];
for (const p of data.products) for (const u of [p.img, p.img2, ...(p.gallery || [])].filter(Boolean)) if (!existsSync(join(root, u))) missing.push(p.id + ': ' + u);
if (missing.length) fail('صور غير موجودة:\n' + missing.join('\n'));
for (const b of data.brands) if (b.logo && !existsSync(join(root, b.logo))) fail('شعار غير موجود: ' + b.logo);

const n = (f) => data.products.filter(f).length;
console.log('المنتجات: ' + before.products.length + ' ← ' + data.products.length);
console.log('ظاهرة للزوار: ' + n((p) => p.status === 'active') + ' | مسودات: ' + n((p) => p.status === 'draft'));
console.log('منتجات بمعرض صور: ' + n((p) => p.gallery && p.gallery.length) + ' | العلامات: ' + data.brands.length);

if (checkOnly) { console.log('(فحص فقط، لم يُحفظ شيء)'); process.exit(0); }
data.version = Math.max(Number(data.version) || 1, 2);
writeFileSync(join(root, 'products.json'), JSON.stringify(data, null, 1) + '\n');
console.log('حُفظ products.json');
