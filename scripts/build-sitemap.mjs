#!/usr/bin/env node
/*
 * يولّد sitemap.xml و robots.txt للموقع الرسمي.
 *
 * مصدر المنتجات: قاعدة البيانات (get_catalog) بالمفتاح العام. إن تعذّر الاتصال يتوقف السكربت
 * ولا يكتب شيئاً (products.json فيه مسودات وبيانات قديمة، ولا يُستخدم إلا بطلب صريح --file).
 * تدخل الخريطة المنتجات المنشورة فقط (status = active).
 *
 * الاستخدام:
 *   node scripts/build-sitemap.mjs                # النطاق من js/config.js (siteUrl)
 *   node scripts/build-sitemap.mjs --site https://example.com
 *   node scripts/build-sitemap.mjs --file         # من products.json فقط
 *
 * أعد تشغيله بعد إضافة منتجات أو أرشفتها من لوحة الإدارة، ثم ارفع الملفين.
 */
import { readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2);
const opt = (name) => { const i = args.indexOf(name); return i >= 0 ? args[i + 1] : undefined; };

const cfgText = readFileSync(join(root, 'js/config.js'), 'utf8');
const cfg = (k) => (cfgText.match(new RegExp(k + "\\s*:\\s*'([^']*)'")) || [])[1] || '';
const site = (opt('--site') || cfg('siteUrl')).replace(/\/+$/, '');
if (!/^https:\/\/[^/]+$/.test(site)) { console.error('نطاق غير صالح: ' + site); process.exit(1); }

const DRAFT_IDS = [2, 14, 3, 4, 19, 20, 15, 16, 6, 17, 8, 18, 7, 9, 11, 13];
const isPublic = (p) => p && (p.status ? p.status === 'active' : !DRAFT_IDS.includes(Number(p.id)));

async function loadCatalog() {
  const url = cfg('supabaseUrl'), key = cfg('supabaseAnonKey');
  if (!args.includes('--file') && url && key) {
    try {
      const headers = { apikey: key, 'Content-Type': 'application/json' };
      if (key.startsWith('eyJ')) headers.Authorization = 'Bearer ' + key;
      const r = await fetch(url.replace(/\/+$/, '') + '/rest/v1/rpc/get_catalog', { method: 'POST', headers, body: '{}' });
      if (r.ok) { const c = await r.json(); if (c && Array.isArray(c.products)) return { c, src: 'supabase' }; }
      console.error('تعذّر القراءة من قاعدة البيانات (' + r.status + '). لم يُكتب أي ملف.');
    } catch (e) { console.error('تعذّر الاتصال بقاعدة البيانات. لم يُكتب أي ملف.'); }
    process.exit(1);
  }
  return { c: JSON.parse(readFileSync(join(root, 'products.json'), 'utf8')), src: 'products.json' };
}

const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const abs = (u) => /^https?:/i.test(u) ? u : site + '/' + String(u).replace(/^\.?\//, '');

const { c, src } = await loadCatalog();
const day = String(c.updated || new Date().toISOString()).slice(0, 10);
const products = c.products.filter(isPublic).sort((a, b) => a.id - b.id);

const pages = [
  { loc: site + '/', pri: '1.0', freq: 'daily' },
  { loc: site + '/about.html', pri: '0.4', freq: 'yearly' },
  { loc: site + '/terms.html', pri: '0.2', freq: 'yearly' },
  { loc: site + '/privacy.html', pri: '0.2', freq: 'yearly' }
];
const urls = pages.map((p) => `  <url><loc>${esc(p.loc)}</loc><lastmod>${day}</lastmod><changefreq>${p.freq}</changefreq><priority>${p.pri}</priority></url>`);
for (const p of products) {
  const imgs = [p.img, p.img2, ...(p.gallery || [])].filter(Boolean).filter((v, i, a) => a.indexOf(v) === i).slice(0, 6);
  const im = imgs.map((u) => `<image:image><image:loc>${esc(abs(u))}</image:loc></image:image>`).join('');
  urls.push(`  <url><loc>${esc(site + '/Product.dc.html?id=' + p.id)}</loc><lastmod>${day}</lastmod><changefreq>weekly</changefreq><priority>0.8</priority>${im}</url>`);
}
const xml = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">
${urls.join('\n')}
</urlset>
`;
const robots = `User-agent: *
Allow: /
Disallow: /admin/
Disallow: /admin.html
Disallow: /Checkout.dc.html
Disallow: /Account.dc.html
Disallow: /supabase/
Disallow: /migration/
Disallow: /scripts/
Disallow: /tests/

Sitemap: ${site}/sitemap.xml
`;
writeFileSync(join(root, 'sitemap.xml'), xml);
writeFileSync(join(root, 'robots.txt'), robots);
console.log(`sitemap.xml: ${urls.length} رابطاً (${products.length} منتجاً من ${src})، النطاق ${site}`);
