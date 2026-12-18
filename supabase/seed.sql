-- مولَّد تلقائياً من products.json بواسطة scripts/build-seed.mjs — لا تعدّله يدوياً.
-- آخر تحديث للكتالوج: 2026-12-17T21:18:10.399Z
begin;

-- العلامات التجارية
insert into public.brands (id, name, logo, ticker, visible, sort) values ('florra', 'FLORRA', '', true, true, 0)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('mayfair', 'MAYFAIR', '', true, true, 1)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('johnlean', 'JOHN LEAN', '', true, true, 2)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('albassam', 'شماغ البسام', './assets/logos/albassam.png', true, true, 3)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('mariovalentino', 'MARIO VALENTINO', './assets/logos/mariovalentino.png', true, true, 4)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('desar', 'DESAR دسار', './assets/logos/desar.png', true, true, 5)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('alfanoos', 'AL FANOOS', '', true, true, 6)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('dunhill', 'DUNHILL', './assets/logos/dunhill.png', true, true, 7)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('givenchy', 'GIVENCHY', './assets/logos/givenchy.png', true, true, 8)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('gazzaz', 'GAZZAZ قزاز', './assets/logos/gazzaz.png', true, true, 9)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('ajlan', 'عجلان وإخوانه', './assets/logos/ajlan.png', true, true, 10)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('dazzle', 'DAZZLE', '', true, true, 11)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('brugge', 'شماغ بروجيه', '', true, true, 12)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('dooc', 'DOOC', '', true, true, 13)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;
insert into public.brands (id, name, logo, ticker, visible, sort) values ('tags', 'TAGS', '', true, true, 14)
  on conflict (id) do update set name = excluded.name, logo = excluded.logo, ticker = excluded.ticker, visible = excluded.visible, sort = excluded.sort;

-- الأقسام
insert into public.categories (key, name, sort) values ('red', 'شماغ أحمر', 0) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('white', 'شماغ أبيض', 1) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('easternshoes', 'حذاء شرقي', 2) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('shoes', 'الأحذية', 3) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('casual', 'حذاء كاجول', 4) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('formalshoes', 'الجزم الرسمية', 5) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('ghutra', 'غترة بيضاء', 6) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('formal', 'رسمي', 7) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('sport', 'سبورت', 8) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('eastern', 'شرقي', 9) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('winter', 'الشتوي', 10) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('perfume', 'العطور والإكسسوارات', 11) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('gifts', 'أطقم الهدايا', 12) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('under', 'ملابس داخلية', 13) on conflict (key) do update set name = excluded.name, sort = excluded.sort;
insert into public.categories (key, name, sort) values ('pens', 'الأقلام', 14) on conflict (key) do update set name = excluded.name, sort = excluded.sort;

-- المنتجات (112)
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  40, 'شماغ-دسار-شبابي-40', 'شماغ دسار شبابي', 'شماغ أحمر', array['red', 'classic']::text[], 'desar', null, null, 'active', array['new']::text[],
  'الشماغ الذي يليق بمقامك', 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/desar-shababi.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  41, 'شماغ-دسار-ملكي-41', 'شماغ دسار ملكي', 'شماغ أحمر', array['red', 'classic']::text[], 'desar', null, null, 'active', array['new', 'feat']::text[],
  'الشماغ الذي يليق بمقامك', 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/desar-malaki.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  42, 'شماغ-دسار-الشيوخ-2026-42', 'شماغ دسار الشيوخ 2026', 'شماغ أحمر', array['red', 'classic']::text[], 'desar', null, null, 'active', array['new']::text[],
  'الشماغ الذي يليق بمقامك', 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/desar-shuyookh.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  43, 'شماغ-دسار-أبيض-43', 'شماغ دسار أبيض', 'شماغ أبيض', array['white', 'classic']::text[], 'desar', null, null, 'active', array['new']::text[],
  'الشماغ الذي يليق بمقامك', 'repeating-linear-gradient(0deg,rgba(210,205,195,.7) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#D2CDC3 0 6px,#FFFFFF 6px 14px)', './assets/desar-white.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  50, 'حذاء-شرقي-فلورا-كريمي-بنعل-بني-50', 'حذاء شرقي فلورا كريمي بنعل بني', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/florra-cream-brown.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  51, 'حذاء-شرقي-فلورا-بيج-51', 'حذاء شرقي فلورا بيج', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/florra-beige.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  52, 'حذاء-شرقي-فلورا-رمادي-52', 'حذاء شرقي فلورا رمادي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/florra-grey.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  53, 'حذاء-شرقي-فلورا-كريمي-53', 'حذاء شرقي فلورا كريمي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/florra-cream.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  54, 'حذاء-رسمي-أسود-54', 'حذاء رسمي أسود', 'الأحذية', array['shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#2B2B2B,#141414)', './assets/loafer-black.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  55, 'حذاء-شرقي-بنقشة-التمساح-55', 'حذاء شرقي بنقشة التمساح', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#5C4330,#2E2118)', './assets/sandal-croc.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  56, 'صندل-بأشرطة-متقاطعة-بني-فاتح-56', 'صندل بأشرطة متقاطعة بني فاتح', 'الأحذية', array['shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/sandal-cross-tan.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  57, 'حذاء-شرقي-الفانوس-رمادي-57', 'حذاء شرقي الفانوس رمادي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'alfanoos', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/alfanoos-grey.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  58, 'صندل-بأشرطة-متقاطعة-رمادي-فاتح-58', 'صندل بأشرطة متقاطعة رمادي فاتح', 'الأحذية', array['shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/sandal-cross-grey.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  59, 'صندل-بأشرطة-متقاطعة-أسود-59', 'صندل بأشرطة متقاطعة أسود', 'الأحذية', array['shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#2B2B2B,#141414)', './assets/sandal-cross-black.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  66, 'حذاء-شرقي-الفانوس-بيج-مثق-ب-66', 'حذاء شرقي الفانوس بيج مثقّب', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'alfanoos', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/alfanoos-beige.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  60, 'حذاء-شرقي-فلورا-كاكي-بنعل-مريح-60', 'حذاء شرقي فلورا كاكي بنعل مريح', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/florra-khaki.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  61, 'حذاء-شرقي-فلورا-أسود-بنعل-مريح-61', 'حذاء شرقي فلورا أسود بنعل مريح', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#2B2B2B,#141414)', './assets/florra-black.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  62, 'حذاء-شرقي-فلورا-أسود-بنعل-بني-62', 'حذاء شرقي فلورا أسود بنعل بني', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#2B2B2B,#141414)', './assets/florra-black-brown.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  63, 'حذاء-شرقي-فلورا-كحلي-63', 'حذاء شرقي فلورا كحلي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'florra', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#2E3A55,#141B2B)', './assets/florra-navy.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  64, 'حذاء-شرقي-أبيض-بنعل-بني-64', 'حذاء شرقي أبيض بنعل بني', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/eastern-white.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  65, 'حذاء-شرقي-رمادي-فاتح-65', 'حذاء شرقي رمادي فاتح', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', 'linear-gradient(160deg,#C8B9A2,#8C7A62)', './assets/eastern-lightgrey.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  67, 'حذاء-شرقي-دازل-عسلي-منقوش-67', 'حذاء شرقي دازل عسلي منقوش', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/dazzle-brown.jpg', null, array['./assets/v2/p67-1.jpg', './assets/v2/p67-2.jpg']::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  68, 'حذاء-شرقي-دازل-رمادي-68', 'حذاء شرقي دازل رمادي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/dazzle-grey.jpg', './assets/dazzle-grey-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  69, 'حذاء-شرقي-كحلي-بخياطة-عسلية-69', 'حذاء شرقي كحلي بخياطة عسلية', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-navy-tan.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  70, 'حذاء-شرقي-بيج-بخياطة-زيتية-70', 'حذاء شرقي بيج بخياطة زيتية', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-cream-olive.jpg', './assets/eastern-cream-olive-worn.jpg', array['./assets/v2/p70-2.jpg']::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  71, 'حذاء-شرقي-عسلي-بخياطة-كحلية-71', 'حذاء شرقي عسلي بخياطة كحلية', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-tan-navy.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  72, 'حذاء-شرقي-أسود-بنعل-رمادي-72', 'حذاء شرقي أسود بنعل رمادي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-black-grey.jpg', null, array['./assets/v2/p72-1.jpg']::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  73, 'حذاء-شرقي-كحلي-بنعل-بيج-73', 'حذاء شرقي كحلي بنعل بيج', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-navy-cream-worn.jpg', './assets/eastern-grey-black.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  74, 'حذاء-شرقي-رمادي-بنعل-أسود-74', 'حذاء شرقي رمادي بنعل أسود', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-grey-black-worn.jpg', './assets/v2/p74-1.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  75, 'حذاء-شرقي-مطرز-أخضر-زيتي-75', 'حذاء شرقي مطرز أخضر زيتي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/eastern-green-embroidered.jpg', './assets/eastern-green-embroidered-worn.jpg', array['./assets/v2/p75-1.jpg']::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  76, 'حذاء-شرقي-مطرز-بيج-76', 'حذاء شرقي مطرز بيج', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/emb-beige.jpg', './assets/emb-beige-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  77, 'حذاء-شرقي-مطرز-أسود-77', 'حذاء شرقي مطرز أسود', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new', 'feat']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/emb-black.jpg', './assets/emb-black-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  78, 'حذاء-شرقي-مطرز-بني-78', 'حذاء شرقي مطرز بني', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/emb-brown.jpg', './assets/emb-brown-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  79, 'حذاء-شرقي-مطرز-كحلي-79', 'حذاء شرقي مطرز كحلي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/emb-navy.jpg', './assets/emb-navy-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  80, 'حذاء-شرقي-شمواه-أسود-80', 'حذاء شرقي شمواه أسود', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/suede-black.jpg', './assets/suede-black-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  81, 'حذاء-شرقي-شمواه-كحلي-81', 'حذاء شرقي شمواه كحلي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/suede-navy.jpg', './assets/suede-navy-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  82, 'حذاء-شرقي-شمواه-عسلي-82', 'حذاء شرقي شمواه عسلي', 'حذاء شرقي', array['easternshoes', 'shoes', 'eastern']::text[], 'dazzle', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/suede-tan.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  83, 'نعال-مريح-زيتي-83', 'نعال مريح زيتي', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/slide-olive.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  84, 'نعال-أبيض-بإبزيم-84', 'نعال أبيض بإبزيم', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/slide-white-buckle.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  85, 'نعال-فلورا-زيتي-رمادي-بإبزيم-85', 'نعال فلورا زيتي رمادي بإبزيم', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/florra-slide-olivegrey.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  86, 'نعال-فلورا-زيتي-بنعل-عسلي-86', 'نعال فلورا زيتي بنعل عسلي', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/florra-slide-olive-tan.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  88, 'نعال-فلورا-زيتي-بإبزيم-بارز-88', 'نعال فلورا زيتي بإبزيم بارز', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/florra-slide-khaki.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  90, 'نعال-فلورا-بيج-بإبزيم-ذهبي-90', 'نعال فلورا بيج بإبزيم ذهبي', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/florra-slide-beige-gold.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  92, 'نعال-فلورا-بيج-بأشرطة-متقاطعة-92', 'نعال فلورا بيج بأشرطة متقاطعة', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], 'florra', null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/florra-slide-beige-cross.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  87, 'نعال-بيج-بنقشة-الزهور-87', 'نعال بيج بنقشة الزهور', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/slide-beige-floral.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  89, 'نعال-بني-رمادي-بإبزيم-89', 'نعال بني رمادي بإبزيم', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/slide-taupe-buckle.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  91, 'صندل-بأشرطة-متقاطعة-بيج-91', 'صندل بأشرطة متقاطعة بيج', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/cross-beige-crest.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  93, 'صندل-بأشرطة-متقاطعة-زيتي-93', 'صندل بأشرطة متقاطعة زيتي', 'حذاء كاجول', array['casual', 'shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/cross-olive-crest.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  96, 'حذاء-موكاسين-أسود-بحزام-معدني-96', 'حذاء موكاسين أسود بحزام معدني', 'الجزم الرسمية', array['formalshoes', 'shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2F2F2', './assets/moc-black-strap.jpg', './assets/moc-black-strap-worn.jpg', array['./assets/v2/p96-1.jpg', './assets/v2/p96-3.jpg']::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  97, 'حذاء-موكاسين-رمادي-بحزام-معدني-97', 'حذاء موكاسين رمادي بحزام معدني', 'الجزم الرسمية', array['formalshoes', 'shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2F2F2', './assets/moc-grey.jpg', './assets/moc-grey-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  98, 'حذاء-موكاسين-عسلي-بحزام-معدني-98', 'حذاء موكاسين عسلي بحزام معدني', 'الجزم الرسمية', array['formalshoes', 'shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2F2F2', './assets/moc-tan.jpg', './assets/moc-tan-worn.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  99, 'حذاء-موكاسين-أسود-بشعار-معدني-99', 'حذاء موكاسين أسود بشعار معدني', 'الجزم الرسمية', array['formalshoes', 'shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2F2F2', './assets/moc-black-shield.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  100, 'حذاء-موكاسين-أسود-بحلية-معدنية-100', 'حذاء موكاسين أسود بحلية معدنية', 'الجزم الرسمية', array['formalshoes', 'shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2F2F2', './assets/moc-black-trim.jpg', './assets/moc-black-trim-worn.jpg', array['./assets/v2/p100-1.jpg']::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  95, 'حذاء-رسمي-أسود-بنقشة-جلد-التمساح-95', 'حذاء رسمي أسود بنقشة جلد التمساح', 'الجزم الرسمية', array['formalshoes', 'shoes', 'formal']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2F2F2', './assets/loafer-croc-black.jpg', './assets/loafer-croc-black-mood.jpg', '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  94, 'صندل-بأشرطة-متقاطعة-أسود-بشعار-ذهبي-94', 'صندل بأشرطة متقاطعة أسود بشعار ذهبي', 'الأحذية', array['shoes', 'sport']::text[], null, null, null, 'active', array['new']::text[],
  'فخامة تُرى… وراحة تُحس', '#F2EEE8', './assets/cross-black-goldcrest.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  30, 'شماغ-ماريو-فالنتينو-أحمر-30', 'شماغ ماريو فالنتينو أحمر', 'شماغ أحمر', array['red', 'classic']::text[], 'mariovalentino', null, null, 'active', array['new', 'feat']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/mv-red-3.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  31, 'شماغ-ماريو-فالنتينو-أبيض-31', 'شماغ ماريو فالنتينو أبيض', 'شماغ أبيض', array['white', 'classic']::text[], 'mariovalentino', null, null, 'active', array['new', 'feat']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(210,205,195,.7) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#D2CDC3 0 6px,#FFFFFF 6px 14px)', './assets/mv-white-1.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  1, 'شماغ-ماي-فير-أحمر-1', 'شماغ ماي فير أحمر', 'شماغ أحمر', array['red', 'classic']::text[], 'mayfair', 189, 229, 'active', array['new', 'best', 'feat']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/b518089758d970d4bee6cdb4e5dd009f.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  21, 'شماغ-جون-لين-أحمر-21', 'شماغ جون لين أحمر', 'شماغ أحمر', array['red', 'classic']::text[], 'johnlean', 215, null, 'active', array['new', 'feat']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/3613c29f70f68fd6d7a772b3a1dadc75.png', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  22, 'شماغ-أحمر-كلاسيكي-22', 'شماغ أحمر كلاسيكي', 'شماغ أحمر', array['red', 'classic']::text[], null, 165, 190, 'active', array['best']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(158,27,27,.9) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#9E1B1B 0 6px,#F4EFE6 6px 14px)', './assets/fa6555ae8ac749fea5901187f7a28f0b.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  2, 'شماغ-أحمر-صوف-شتوي-2', 'شماغ أحمر صوف شتوي', 'شماغ أحمر', array['red', 'winter']::text[], null, 249, null, 'draft', array['season']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(110,22,22,.85) 0 8px,transparent 8px 18px),repeating-linear-gradient(90deg,#6E1616 0 8px,#E8DFCF 8px 18px)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  14, 'شماغ-أبيض-14', 'شماغ أبيض', 'شماغ أبيض', array['white', 'classic']::text[], 'tags', 179, null, 'draft', array['new', 'feat']::text[],
  null, 'repeating-linear-gradient(0deg,rgba(210,205,195,.7) 0 6px,transparent 6px 14px),repeating-linear-gradient(90deg,#D2CDC3 0 6px,#FFFFFF 6px 14px)', './assets/v2/p14-1.jpg', null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  3, 'غترة-بيضاء-سويسرية-3', 'غترة بيضاء سويسرية', 'غترة بيضاء', array['ghutra', 'classic', 'formal']::text[], null, 145, 170, 'draft', array['best', 'feat']::text[],
  null, 'repeating-linear-gradient(45deg,#FFFFFF 0 12px,#F1ECE2 12px 24px)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  4, 'ثوب-رسمي-كلاسيكي-4', 'ثوب رسمي كلاسيكي', 'رسمي', array['formal', 'classic']::text[], null, 320, null, 'draft', array['new', 'feat']::text[],
  null, 'linear-gradient(180deg,#F4EFE6,#E3DACA)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  19, 'طقم-سبورت-قطني-19', 'طقم سبورت قطني', 'سبورت', array['sport']::text[], null, 210, 240, 'draft', array['new']::text[],
  null, 'linear-gradient(160deg,#3A4A5C,#1C2530)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  20, 'ثوب-شرقي-مطرز-20', 'ثوب شرقي مطرز', 'شرقي', array['eastern']::text[], null, 360, null, 'draft', array['feat']::text[],
  null, 'linear-gradient(180deg,#E9E1D0 0 70%,#C9A45C 70% 73%,#E9E1D0 73%)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  15, 'شال-شتوي-15', 'شال شتوي', 'الشتوي', array['winter']::text[], null, 160, 185, 'draft', array['season']::text[],
  null, 'repeating-linear-gradient(90deg,#4A3B2C 0 18px,#5E4C39 18px 36px)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  16, 'جاكيت-شتوي-16', 'جاكيت شتوي', 'الشتوي', array['winter']::text[], null, 340, null, 'draft', array['season', 'new']::text[],
  null, 'linear-gradient(160deg,#2C3440,#141A22)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  6, 'فروة-مطرزة-بالذهبي-6', 'فروة مطرزة بالذهبي', 'الشتوي', array['winter']::text[], null, 690, null, 'draft', array['season', 'feat']::text[],
  null, 'linear-gradient(160deg,#5A4632,#3A2C1F)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  17, 'حذاء-كاجول-17', 'حذاء كاجول', 'الأحذية', array['shoes']::text[], null, 260, null, 'draft', array['new']::text[],
  null, 'linear-gradient(160deg,#C8B9A2,#8C7A62)', null, null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  8, 'حذاء-شرقي-8', 'حذاء شرقي', 'الأحذية', array['shoes', 'eastern']::text[], null, 280, null, 'draft', array['feat']::text[],
  null, 'linear-gradient(160deg,#5C4330,#2E2118)', null, null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  18, 'حذاء-خليجي-18', 'حذاء خليجي', 'الأحذية', array['shoes', 'classic']::text[], null, 240, 275, 'draft', array['best']::text[],
  null, 'linear-gradient(160deg,#3B2A1E,#1E150F)', null, null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  7, 'عطر-عود-فاخر-100-مل-7', 'عطر عود فاخر 100 مل', 'العطور والإكسسوارات', array['perfume']::text[], null, 420, 480, 'draft', array['best', 'feat']::text[],
  null, 'radial-gradient(circle at 50% 40%,#C9A45C 0 18%,#2A2116 19% 100%)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  9, 'محفظة-جلد-طبيعي-9', 'محفظة جلد طبيعي', 'العطور والإكسسوارات', array['perfume']::text[], null, 165, 195, 'draft', array['best']::text[],
  null, 'linear-gradient(160deg,#2B2B2B,#141414)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  11, 'طقم-هدية-الراقي-11', 'طقم هدية الراقي', 'أطقم الهدايا', array['gifts']::text[], null, 590, 690, 'draft', array['feat', 'best']::text[],
  null, 'linear-gradient(90deg,#141414 0 46%,#C9A45C 46% 54%,#141414 54%)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  13, 'طقم-ملابس-داخلية-قطن-13', 'طقم ملابس داخلية قطن', 'ملابس داخلية', array['under']::text[], null, 99, 120, 'draft', array['best']::text[],
  null, 'linear-gradient(180deg,#FFFFFF,#ECE6DA)', null, null, '{}'::text[], '{}'::text[], null)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  101, 'شماغ-أحمر-بعلبة-هدية-101', 'شماغ أحمر بعلبة هدية', 'شماغ أحمر', array['red', 'classic']::text[], 'mariovalentino', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p101-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":39}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  102, 'شماغ-أحمر-ملكي-102', 'شماغ أحمر ملكي', 'شماغ أحمر', array['red', 'classic']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p102-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":35}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  103, 'شماغ-أحمر-فاخر-103', 'شماغ أحمر فاخر', 'شماغ أحمر', array['red', 'classic']::text[], 'dooc', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p103-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":36}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  104, 'شماغ-أحمر-ناعم-104', 'شماغ أحمر ناعم', 'شماغ أحمر', array['red', 'classic']::text[], 'tags', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p104-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":37}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  105, 'شماغ-أحمر-بخيط-أسود-105', 'شماغ أحمر بخيط أسود', 'شماغ أحمر', array['red', 'classic']::text[], 'tags', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p105-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":38}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  106, 'شماغ-أبيض-سادة-106', 'شماغ أبيض سادة', 'شماغ أبيض', array['white', 'classic']::text[], 'tags', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p106-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":33}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  107, 'شماغ-أبيض-فاخر-107', 'شماغ أبيض فاخر', 'شماغ أبيض', array['white', 'classic']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p107-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":34}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  108, 'حذاء-رياضي-بني-108', 'حذاء رياضي بني', 'الأحذية', array['shoes', 'sport']::text[], 'dooc', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p108-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":23}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  109, 'حذاء-رياضي-أسود-109', 'حذاء رياضي أسود', 'الأحذية', array['shoes', 'sport']::text[], 'dooc', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p109-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":24}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  110, 'حذاء-رياضي-رمادي-110', 'حذاء رياضي رمادي', 'الأحذية', array['shoes', 'sport']::text[], 'dooc', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p110-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":25}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  111, 'حذاء-رياضي-كحلي-111', 'حذاء رياضي كحلي', 'الأحذية', array['shoes', 'sport']::text[], 'dooc', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p111-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":26}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  112, 'حذاء-سليب-أون-رمادي-112', 'حذاء سليب أون رمادي', 'الأحذية', array['shoes', 'sport']::text[], 'dooc', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p112-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":27}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  113, 'حذاء-كاجول-بيج-113', 'حذاء كاجول بيج', 'الأحذية', array['shoes', 'sport']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p113-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":28}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  114, 'حذاء-كاجول-رمادي-114', 'حذاء كاجول رمادي', 'الأحذية', array['shoes', 'sport']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p114-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":29}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  115, 'حذاء-لوفر-بيج-115', 'حذاء لوفر بيج', 'الأحذية', array['shoes', 'classic']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p115-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":30}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  116, 'حذاء-لوفر-أسود-116', 'حذاء لوفر أسود', 'الأحذية', array['shoes', 'classic']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p116-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":31}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  117, 'حذاء-لوفر-رمادي-117', 'حذاء لوفر رمادي', 'الأحذية', array['shoes', 'classic']::text[], 'dazzle', null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p117-1.jpg', null, '{}'::text[], array['40', '41', '42', '43', '44', '45']::text[], '{"canvas_id":32}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  118, 'طقم-أقلام-أزرق-مخطط-118', 'طقم أقلام أزرق مخطط', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p118-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":70}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  119, 'قلم-أخضر-منقوش-119', 'قلم أخضر منقوش', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p119-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":71}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  120, 'قلم-فضي-مصقول-بمشبك-النمر-120', 'قلم فضي مصقول بمشبك النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p120-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":72}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  121, 'قلم-فضي-مخطط-برأس-النمر-121', 'قلم فضي مخطط برأس النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p121-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":73}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  122, 'قلم-أسود-لامع-بمشبك-النمر-122', 'قلم أسود لامع بمشبك النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p122-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":74}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  123, 'قلم-رمادي-داكن-برأس-النمر-123', 'قلم رمادي داكن برأس النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p123-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":75}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  124, 'قلم-فضي-شبكي-برأس-النمر-124', 'قلم فضي شبكي برأس النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p124-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":76}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  125, 'قلم-عنابي-بمشبك-النمر-125', 'قلم عنابي بمشبك النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p125-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":77}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  126, 'قلم-فضي-محفور-برأس-النمر-126', 'قلم فضي محفور برأس النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p126-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":78}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  127, 'قلم-أسود-بمشبك-ذهبي-127', 'قلم أسود بمشبك ذهبي', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p127-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":79}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  128, 'قلم-أسود-وفضي-برأس-النمر-128', 'قلم أسود وفضي برأس النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p128-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":80}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  129, 'طقم-أقلام-أخضر-وفضي-محفور-129', 'طقم أقلام أخضر وفضي محفور', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p129-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":81}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  130, 'طقم-أقلام-أخضر-بغطاء-مزخرف-130', 'طقم أقلام أخضر بغطاء مزخرف', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p130-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":82}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  131, 'طقم-أقلام-أزرق-وفضي-محفور-131', 'طقم أقلام أزرق وفضي محفور', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p131-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":83}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  132, 'قلم-أخضر-لامع-بمشبك-النمر-132', 'قلم أخضر لامع بمشبك النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p132-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":84}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  133, 'قلم-أخضر-مطفي-منقوش-133', 'قلم أخضر مطفي منقوش', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p133-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":85}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  134, 'طقم-أقلام-كحلي-منقوش-134', 'طقم أقلام كحلي منقوش', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p134-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":86}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  135, 'قلم-أسود-برأس-مضيء-135', 'قلم أسود برأس مضيء', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p135-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":87}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
insert into public.products (id, slug, name, cat, k, brand_id, price, old_price, status, flags, tagline, bg, img, img2, gallery, sizes, source) values (
  136, 'قلم-فضي-منقوش-بمشبك-النمر-136', 'قلم فضي منقوش بمشبك النمر', 'الأقلام', array['pens']::text[], null, null, null, 'draft', array['new']::text[],
  null, '#F2EEE8', './assets/v2/p136-1.jpg', null, '{}'::text[], '{}'::text[], '{"canvas_id":88}'::jsonb)
  on conflict (id) do update set slug = excluded.slug, name = excluded.name, cat = excluded.cat, k = excluded.k, brand_id = excluded.brand_id,
    price = excluded.price, old_price = excluded.old_price, status = excluded.status, flags = excluded.flags, tagline = excluded.tagline, bg = excluded.bg,
    img = excluded.img, img2 = excluded.img2, gallery = excluded.gallery, sizes = excluded.sizes, source = excluded.source;
select setval('public.products_id_seq', greatest((select max(id) from public.products), 1));

-- الإعدادات (القيم الحالية من products.json)
insert into public.store_settings (key, value, is_public) values ('whatsapp', '966504563984', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('email', '', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('address', '', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('cr', '', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('vat', '', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('maroof', '', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('freeShipOver', '', true) on conflict (key) do update set value = excluded.value;
insert into public.store_settings (key, value, is_public) values ('returnDays', '', true) on conflict (key) do update set value = excluded.value;

-- طرق الشحن والدفع كما في صفحة إتمام الطلب الحالية
insert into public.shipping_methods (key, label, fee, sort) values ('std', 'شحن عادي (3–5 أيام عمل)', 25, 0) on conflict (key) do nothing;
insert into public.shipping_methods (key, label, fee, sort) values ('fast', 'شحن سريع (1–2 يوم عمل)', 45, 1) on conflict (key) do nothing;
insert into public.shipping_methods (key, label, fee, sort) values ('pickup', 'استلام من المتجر / يُتفق عليه', 0, 2) on conflict (key) do nothing;
insert into public.payment_methods (key, label, sort) values ('transfer', 'تحويل بنكي', 0) on conflict (key) do nothing;
insert into public.payment_methods (key, label, sort) values ('cod', 'الدفع عند الاستلام', 1) on conflict (key) do nothing;
insert into public.payment_methods (key, label, sort) values ('link', 'رابط دفع إلكتروني', 2) on conflict (key) do nothing;
insert into public.payment_methods (key, label, sort) values ('agree', 'يُتفق عليها', 3) on conflict (key) do nothing;

-- كود الخصم الموجود في المتجر الحالي (RAQI10 = 10%). يُعطَّل أو يُغيَّر من لوحة التحكم.
insert into public.coupons (code, pct, active) values ('RAQI10', 10, true) on conflict (code) do nothing;

commit;

-- مطابقة الترحيل: يجب أن تكون كل القيم true
select (select count(*) from public.products) = 112 as products_ok,
       (select count(*) from public.products where status = 'active') = 60 as active_ok,
       (select count(*) from public.brands) = 15 as brands_ok,
       (select count(*) from public.products where price is not null) = 19 as prices_ok;
