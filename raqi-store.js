/* raqi-store.js — بيانات مشتركة بين صفحات متجر الرجل الراقي
 * (العلامات التجارية، ربط المنتجات بالعلامات، السلة، إعدادات واتساب)
 * تُحفظ في localStorage في هذه النسخة، وتُستبدل بواجهة الخادم عند تشغيل المتجر فعلياً.
 */
(function () {
  var K = { brands: 'raqi.brands.v1', links: 'raqi.brandLinks.v1', cart: 'raqi.cart.v1', coupon: 'raqi.coupon.v1', settings: 'raqi.settings.v1', prices: 'raqi.prices.v1', favs: 'raqi.favs.v1', orders: 'raqi.myOrders.v1' };

  // العلامات المؤكدة من بيانات المتجر. الشعارات من الملفات التي زوّدنا بها صاحب المتجر (assets/logos)، والبقية تُرفع من لوحة الإدارة.
  var DEFAULT_BRANDS = [
    { id: 'florra', name: 'FLORRA', logo: '', ticker: true, visible: true },
    { id: 'mayfair', name: 'MAYFAIR', logo: '', ticker: true, visible: true },
    { id: 'johnlean', name: 'JOHN LEAN', logo: '', ticker: true, visible: true },
    { id: 'albassam', name: 'شماغ البسام', logo: './assets/logos/albassam.png', ticker: true, visible: true },
    { id: 'mariovalentino', name: 'MARIO VALENTINO', logo: './assets/logos/mariovalentino.png', ticker: true, visible: true },
    { id: 'desar', name: 'DESAR دسار', logo: './assets/logos/desar.png', ticker: true, visible: true },
    { id: 'alfanoos', name: 'AL FANOOS', logo: '', ticker: true, visible: true },
    { id: 'dunhill', name: 'DUNHILL', logo: './assets/logos/dunhill.png', ticker: true, visible: true },
    { id: 'givenchy', name: 'GIVENCHY', logo: './assets/logos/givenchy.png', ticker: true, visible: true },
    { id: 'gazzaz', name: 'GAZZAZ قزاز', logo: './assets/logos/gazzaz.png', ticker: true, visible: true },
    { id: 'ajlan', name: 'عجلان وإخوانه', logo: './assets/logos/ajlan.png', ticker: true, visible: true },
    { id: 'dazzle', name: 'DAZZLE', logo: '', ticker: true, visible: true },
    { id: 'brugge', name: 'شماغ بروجيه', logo: '', ticker: true, visible: true },
    // V2: علامتان أكدهما صاحب المتجر. تُرفع شعاراتهما من لوحة الإدارة.
    { id: 'dooc', name: 'DOOC', logo: '', ticker: true, visible: true },
    { id: 'tags', name: 'TAGS', logo: '', ticker: true, visible: true }
  ];

  // ربط مؤكد من أسماء المنتجات نفسها فقط: «شماغ ماي فير أحمر» و«شماغ جون لين أحمر».
  // بقية المنتجات بلا علامة حتى يربطها المدير من لوحة التحكم.
  // 30 و31: شماغ ماريو فالنتينو (من صور المنتج المعتمدة، العلامة مطبوعة على الشماغ والعلبة).
  var DEFAULT_LINKS = { '1': 'mayfair', '21': 'johnlean', '30': 'mariovalentino', '31': 'mariovalentino',
    // دسار: الاسم مطبوع على العلبة والشماغ. فلورا: نفس الموديلات معروضة على ستاند FLORRA في المحل. الفانوس: من بطاقة المنتج.
    '40': 'desar', '41': 'desar', '42': 'desar', '43': 'desar',
    '50': 'florra', '51': 'florra', '52': 'florra', '53': 'florra',
    '57': 'alfanoos', '66': 'alfanoos',
    // دازل: الاسم محفور على الشعار المعدني للحذاء في صور المنتج.
    '67': 'dazzle', '68': 'dazzle',
    // نعال فلورا: اسم FLORRA محفور على الإبزيم أو مطبوع على النعل الداخلي في صور المنتج.
    '84': 'florra', '85': 'florra', '86': 'florra', '88': 'florra', '90': 'florra', '92': 'florra',
    '60': 'florra', '61': 'florra', '62': 'florra', '63': 'florra',
    // V2: DAZZLE على الصنادل الشرقية التي لم تكن لها علامة (طلب صاحب المتجر).
    '55': 'dazzle', '64': 'dazzle', '65': 'dazzle', '69': 'dazzle', '70': 'dazzle', '71': 'dazzle', '72': 'dazzle', '73': 'dazzle', '74': 'dazzle',
    '75': 'dazzle', '76': 'dazzle', '77': 'dazzle', '78': 'dazzle', '79': 'dazzle', '80': 'dazzle', '81': 'dazzle', '82': 'dazzle', '14': 'tags' };

  // نسخة مرجعية من منتجات الواجهة (المعرّف والاسم) لاستخدامها في شاشة الربط بلوحة الإدارة.
  var CATALOG = [
    [40, 'شماغ دسار شبابي'], [41, 'شماغ دسار ملكي'], [42, 'شماغ دسار الشيوخ 2026'], [43, 'شماغ دسار أبيض'],
    [50, 'حذاء شرقي فلورا كريمي بنعل بني'], [51, 'حذاء شرقي فلورا بيج'], [52, 'حذاء شرقي فلورا رمادي'], [53, 'حذاء شرقي فلورا كريمي'],
    [54, 'حذاء رسمي أسود'], [55, 'حذاء شرقي بنقشة التمساح'], [56, 'صندل بأشرطة متقاطعة بني فاتح'], [58, 'صندل بأشرطة متقاطعة رمادي فاتح'], [59, 'صندل بأشرطة متقاطعة أسود'],
    [57, 'حذاء شرقي الفانوس رمادي'], [66, 'حذاء شرقي الفانوس بيج مثقّب'],
    [60, 'حذاء شرقي فلورا كاكي بنعل مريح'], [61, 'حذاء شرقي فلورا أسود بنعل مريح'], [62, 'حذاء شرقي فلورا أسود بنعل بني'], [63, 'حذاء شرقي فلورا كحلي'],
    [67, 'حذاء شرقي دازل عسلي منقوش'], [68, 'حذاء شرقي دازل رمادي'],
    [69, 'حذاء شرقي كحلي بخياطة عسلية'], [70, 'حذاء شرقي بيج بخياطة زيتية'], [71, 'حذاء شرقي عسلي بخياطة كحلية'],
    [72, 'حذاء شرقي أسود بنعل رمادي'], [73, 'حذاء شرقي كحلي بنعل بيج'], [74, 'حذاء شرقي رمادي بنعل أسود'], [75, 'حذاء شرقي مطرز أخضر زيتي'],
    [76, 'حذاء شرقي مطرز بيج'], [77, 'حذاء شرقي مطرز أسود'], [78, 'حذاء شرقي مطرز بني'], [79, 'حذاء شرقي مطرز كحلي'], [80, 'حذاء شرقي شمواه أسود'], [81, 'حذاء شرقي شمواه كحلي'], [82, 'حذاء شرقي شمواه عسلي'], [83, 'نعال مريح زيتي'], [84, 'نعال أبيض بإبزيم'], 
    [85, 'نعال فلورا زيتي رمادي بإبزيم'], [86, 'نعال فلورا زيتي بنعل عسلي'], [88, 'نعال فلورا زيتي بإبزيم بارز'], [90, 'نعال فلورا بيج بإبزيم ذهبي'], [92, 'نعال فلورا بيج بأشرطة متقاطعة'], [87, 'نعال بيج بنقشة الزهور'], [89, 'نعال بني رمادي بإبزيم'], [91, 'صندل بأشرطة متقاطعة بيج'], [93, 'صندل بأشرطة متقاطعة زيتي'], [94, 'صندل بأشرطة متقاطعة أسود بشعار ذهبي'], [95, 'حذاء رسمي أسود بنقشة جلد التمساح'], [96, 'حذاء موكاسين أسود بحزام معدني'], [97, 'حذاء موكاسين رمادي بحزام معدني'], [98, 'حذاء موكاسين عسلي بحزام معدني'], [99, 'حذاء موكاسين أسود بشعار معدني'], [100, 'حذاء موكاسين أسود بحلية معدنية'], 
    [64, 'حذاء شرقي أبيض بنعل بني'], [65, 'حذاء شرقي رمادي فاتح'],
    [30, 'شماغ ماريو فالنتينو أحمر'], [31, 'شماغ ماريو فالنتينو أبيض'], [1, 'شماغ ماي فير أحمر'], [21, 'شماغ جون لين أحمر'], [22, 'شماغ أحمر كلاسيكي'], [2, 'شماغ أحمر صوف شتوي'],
    [14, 'شماغ أبيض'], [3, 'غترة بيضاء سويسرية'], [4, 'ثوب رسمي كلاسيكي'], [19, 'طقم سبورت قطني'],
    [20, 'ثوب شرقي مطرز'], [15, 'شال شتوي'], [16, 'جاكيت شتوي'], [6, 'فروة مطرزة بالذهبي'],
    [17, 'حذاء كاجول'], [8, 'حذاء شرقي'], [18, 'حذاء خليجي'], [7, 'عطر عود فاخر 100 مل'],
    [9, 'محفظة جلد طبيعي'], [11, 'طقم هدية الراقي'], [13, 'طقم ملابس داخلية قطن']
  ].map(function (r) { return { id: r[0], name: r[1], soon: r[0] >= 30 }; }); // المعرّفات من 30 فأعلى منتجات «قريباً» بلا سعر بعد

  // رقم واتساب الأعمال للمتجر. يمكن تغييره من لوحة الإدارة ← إعدادات واتساب.
  // بقية بيانات المتجر (البريد، العنوان، السجل التجاري...) تُعبأ من لوحة الإدارة، ولا يظهر في الواجهة إلا ما عُبّئ منها.
  var DEFAULT_SHIPPING = [{ key: 'std', label: 'شحن عادي (3–5 أيام عمل)', fee: 25 }, { key: 'fast', label: 'شحن سريع (1–2 يوم عمل)', fee: 45 }, { key: 'pickup', label: 'استلام من المتجر / يُتفق عليه', fee: 0 }];
  var DEFAULT_PAYMENTS = [{ key: 'transfer', label: 'تحويل بنكي' }, { key: 'cod', label: 'الدفع عند الاستلام' }, { key: 'link', label: 'رابط دفع إلكتروني' }, { key: 'agree', label: 'يُتفق عليها' }];
  var couponCache = {};
  var DEFAULT_SETTINGS = { whatsapp: '966504563984', email: '', address: '', cr: '', vat: '', maroof: '', freeShipOver: '', returnDays: '' };

  function read(key, fallback) {
    try { var v = window.localStorage.getItem(key); return v ? JSON.parse(v) : fallback; } catch (e) { return fallback; }
  }
  var listeners = [];
  function emit() { listeners.forEach(function (fn) { try { fn(); } catch (e) {} }); }
  function write(key, value) {
    try { window.localStorage.setItem(key, JSON.stringify(value)); } catch (e) {
      emit(); return false; // مثلاً: تجاوز سعة التخزين بسبب شعار كبير
    }
    emit(); return true;
  }
  window.addEventListener('storage', function (e) { if (e.key && e.key.indexOf('raqi.') === 0) emit(); });

  function clone(x) { return JSON.parse(JSON.stringify(x)); }

  // إضافة العلامات والروابط الافتراضية الجديدة مرة واحدة لمن حفظ بيانات سابقة، دون المساس بتعديلات المدير.
  (function seed() {
    var done = read('raqi.seeds.v1', []);
    var brands = read(K.brands, null), links = read(K.links, null), changed = false;
    DEFAULT_BRANDS.forEach(function (b) {
      if (done.indexOf('b:' + b.id) >= 0) return;
      done.push('b:' + b.id);
      if (Array.isArray(brands) && !brands.some(function (x) { return x.id === b.id; })) { brands.push(clone(b)); changed = true; }
    });
    DEFAULT_BRANDS.forEach(function (b) {
      if (!b.logo || done.indexOf('logo:' + b.id) >= 0) return;
      done.push('logo:' + b.id);
      var cur = Array.isArray(brands) && brands.filter(function (x) { return x.id === b.id; })[0];
      if (cur && !cur.logo) { cur.logo = b.logo; changed = true; }
    });
    Object.keys(DEFAULT_LINKS).forEach(function (pid) {
      if (done.indexOf('l:' + pid) >= 0) return;
      done.push('l:' + pid);
      if (links && !links[pid]) { links[pid] = DEFAULT_LINKS[pid]; changed = true; }
    });
    try {
      if (changed && Array.isArray(brands)) localStorage.setItem(K.brands, JSON.stringify(brands));
      if (changed && links) localStorage.setItem(K.links, JSON.stringify(links));
      localStorage.setItem('raqi.seeds.v1', JSON.stringify(done));
    } catch (e) {}
  })();

  // كتالوج المتجر: من Supabase (rpc/get_catalog) إن ضُبط js/config.js. قاعدة البيانات هي المصدر الوحيد للأسعار:
  // إن تعذّر الاتصال لا يُستخدم products.json ولا البيانات المضمّنة (أسعارها قديمة)، فتعرض الصفحات رسالة
  // «تعذّر تحميل المنتجات والأسعار» ويتوقف الشراء (catalogDown). products.json للتطوير المحلي فقط (بدون config).
  var catalog = null;
  var catalogSource = null;
  function supabaseConfig() {
    var c = window.RAQI_CONFIG || {};
    var url = String(c.supabaseUrl || '').replace(/\/+$/, '');
    var key = String(c.supabaseAnonKey || '');
    return /^https:\/\/[^\s]+$/.test(url) && key ? { url: url, key: key } : null;
  }
  // المفتاح العام الجديد (sb_publishable_...) يُرسل في apikey فقط، والقديم (anon JWT) في apikey وAuthorization.
  function sbHeaders(sb) {
    var h = { apikey: sb.key, 'Content-Type': 'application/json' };
    if (/^eyJ/.test(sb.key)) h.Authorization = 'Bearer ' + sb.key;
    return h;
  }
  function syncJson(method, url, headers, body) {
    var x = new XMLHttpRequest();
    x.open(method, url, false);
    Object.keys(headers || {}).forEach(function (h) { x.setRequestHeader(h, headers[h]); });
    x.send(body == null ? null : body);
    if (x.status >= 200 && x.status < 300 || (x.status === 0 && x.responseText)) return JSON.parse(x.responseText);
    return null;
  }
  (function loadCatalog() {
    var sb = supabaseConfig();
    if (sb) {
      try {
        var r = syncJson('POST', sb.url + '/rest/v1/rpc/get_catalog',
          sbHeaders(sb), '{}');
        if (r && Array.isArray(r.products)) { catalog = r; catalogSource = 'supabase'; }
      } catch (e) {}
      return; // لا احتياط بأسعار قديمة
    }
    try {
      var j = syncJson('GET', 'products.json?t=' + Date.now());
      if (j && Array.isArray(j.products)) { catalog = j; catalogSource = 'file'; }
    } catch (e) { catalog = null; }
  })();
  // عند القراءة من قاعدة البيانات تكون هي المرجع الوحيد: تُتجاهل نسخ المتصفح القديمة (من اللوحة القديمة)
  // للعلامات والروابط والإعدادات والأسعار، حتى لا يرى صاحب المتصفح بيانات قديمة تخالف ما في لوحة الإدارة.
  function serverIsSource() { return catalogSource === 'supabase'; }
  function catalogLinks() {
    var m = {};
    catalog.products.forEach(function (p) { if (p.brand) m[String(p.id)] = p.brand; });
    return m;
  }

  /** يحوّل رقم الجوال السعودي إلى الصيغة الدولية المطلوبة لرابط واتساب (أرقام فقط). */
  function waNumber(raw) {
    var d = String(raw || '').replace(/[^\d]/g, '');
    if (d.indexOf('00') === 0) d = d.slice(2);
    if (/^05\d{8}$/.test(d)) d = '966' + d.slice(1);
    if (/^5\d{8}$/.test(d)) d = '966' + d;
    return d;
  }

  // المنتجات التجريبية بلا صور: مخفية عن الزوار حتى يعتمدها المدير (تُستخدم أيضاً إن تعذّر تحميل products.json).
  var DRAFT_IDS = [2, 14, 3, 4, 19, 20, 15, 16, 6, 17, 8, 18, 7, 9, 11, 13];
  function isPublic(p) { return p && (p.status ? p.status === 'active' : DRAFT_IDS.indexOf(Number(p.id)) < 0); }

  // مقاسات الأحذية المتوفرة (حسب صاحب المتجر): من 40 إلى 45 لكل الأحذية.
  var SHOE_SIZES = ['40', '41', '42', '43', '44', '45'];

  window.RaqiStore = {
    CATALOG: CATALOG,
    /** مصدر الكتالوج: 'supabase' أو 'file' أو null (البيانات المضمّنة). */
    catalogSource: function () { return catalogSource; },
    /** تعذّر تحميل الكتالوج والأسعار الصحيحة: تُخفى الأسعار ويتوقف الشراء. */
    catalogDown: function () { return !catalog; },
    /** إعدادات Supabase العامة (الرابط ومفتاح anon) أو null إن لم تُضبط. */
    supabase: supabaseConfig,
    SHOE_SIZES: SHOE_SIZES,
    /** منتجات الكتالوج الظاهرة للزوار (بدون المسودات)، أو null إن تعذّر التحميل (catalogDown). */
    catalogProducts: function () { return catalog ? clone(catalog.products.filter(isPublic)) : null; },
    /** كل المنتجات بما فيها المسودات (للوحة الإدارة فقط). */
    catalogAll: function () { return catalog ? clone(catalog.products) : null; },
    isPublic: isPublic,
    DRAFT_IDS: DRAFT_IDS,
    /** صور المنتج بالترتيب: الرئيسية، الثانية، ثم معرض الصور، بلا تكرار. */
    images: function (p) {
      var out = [];
      [p && p.img, p && p.img2].concat((p && p.gallery) || []).forEach(function (u) { if (u && out.indexOf(u) < 0) out.push(u); });
      return out;
    },
    subscribe: function (fn) { listeners.push(fn); return function () { listeners = listeners.filter(function (f) { return f !== fn; }); }; },

    getBrands: function () { var b = serverIsSource() ? null : read(K.brands, null); return Array.isArray(b) ? b : catalog && Array.isArray(catalog.brands) ? clone(catalog.brands) : clone(DEFAULT_BRANDS); },
    setBrands: function (list) { return write(K.brands, list); },
    getLinks: function () { var l = serverIsSource() ? null : read(K.links, null); return l && typeof l === 'object' ? l : catalog ? catalogLinks() : clone(DEFAULT_LINKS); },
    setLinks: function (map) { return write(K.links, map); },
    brandOf: function (productId, brands, links) {
      var id = (links || this.getLinks())[String(productId)];
      if (!id) return null;
      return (brands || this.getBrands()).filter(function (b) { return b.id === id; })[0] || null;
    },

    /** المفضلة: تُحفظ في هذا المتصفح { معرّف: true }. */
    getFavs: function () { var f = read(K.favs, {}); return f && typeof f === 'object' && !Array.isArray(f) ? f : {}; },
    toggleFav: function (id) { var f = this.getFavs(); var k = String(id); if (f[k]) delete f[k]; else f[k] = true; write(K.favs, f); return !!f[k]; },
    /** أرقام الطلبات المرسلة من هذا المتصفح (للعرض في «حسابي» فقط؛ الحالة الفعلية لدى المتجر). */
    getMyOrders: function () { var o = read(K.orders, []); return Array.isArray(o) ? o : []; },
    addMyOrder: function (o) { var l = this.getMyOrders().filter(function (x) { return x.number !== o.number; }); l.unshift(o); return write(K.orders, l.slice(0, 20)); },
    /** هل للمتجر رقم ضريبي مسجّل؟ (سطر الضريبة لا يظهر بدونه) */
    hasVat: function () { return !!String(this.getSettings().vat || '').trim(); },

    getCart: function () { var c = read(K.cart, {}); return c && typeof c === 'object' ? c : {}; },
    setCart: function (cart) { return write(K.cart, cart); },
    lineKey: function (id, size, color) { return [id, size || '', color || ''].join('|'); },
    getCoupon: function () { return read(K.coupon, ''); },
    setCoupon: function (code) { return write(K.coupon, code || ''); },
    /** نسبة خصم الكوبون. مع Supabase: من الخادم (check_coupon) مع ذاكرة مؤقتة. بدونه: RAQI10 فقط كما كان. */
    couponPct: function (code) {
      var c = String(code || '').trim().toUpperCase();
      if (!c) return 0;
      var sb = supabaseConfig();
      if (!sb) return c === 'RAQI10' ? 10 : 0;
      if (Object.prototype.hasOwnProperty.call(couponCache, c)) return couponCache[c];
      var r;
      try { r = syncJson('POST', sb.url + '/rest/v1/rpc/check_coupon', sbHeaders(sb), JSON.stringify({ code: c })); } catch (e) { return 0; }
      if (r == null) return 0; // خطأ اتصال: لا يُحفظ، فيُعاد التحقق في المحاولة التالية
      couponCache[c] = Number(r) || 0;
      return couponCache[c];
    },

    /** طرق الشحن والدفع المفعّلة من قاعدة البيانات، وإلا القيم الافتراضية. */
    shippingMethods: function () {
      var l = catalog && Array.isArray(catalog.shipping) && catalog.shipping.length ? catalog.shipping : DEFAULT_SHIPPING;
      return l.map(function (m) { return { key: m.key, label: m.label, fee: Number(m.fee) || 0 }; });
    },
    paymentMethods: function () {
      var l = catalog && Array.isArray(catalog.payments) && catalog.payments.length ? catalog.payments : DEFAULT_PAYMENTS;
      return l.map(function (m) { return { key: m.key, label: m.label }; });
    },
    /** حد الشحن المجاني (0 = غير مفعّل). القاعدة نفسها في create_order: إذا (المجموع − الخصم) ≥ الحد فالشحن مجاني. */
    freeShipOver: function () { var n = parseFloat(String(this.getSettings().freeShipOver || '').replace(/[^\d.]/g, '')); return n > 0 ? n : 0; },
    /** السعر الحالي للمنتج من الكتالوج المنشور (null إن لم يعد متاحاً أو بلا سعر). */
    currentPrice: function (id) {
      if (!catalog) return undefined;
      var p = catalog.products.filter(function (x) { return Number(x.id) === Number(id) && isPublic(x); })[0];
      return p && p.price != null && Number(p.price) > 0 ? Number(p.price) : null;
    },
    /** هل يُسجَّل الطلب على الخادم (Supabase مضبوط)؟ */
    serverOrders: function () { return !!supabaseConfig(); },
    /**
     * يسجّل الطلب على الخادم ويعيد رقمه الفريد والمبالغ المحسوبة هناك.
     * payload: { name, phone, city, street, nat, note, ship, pay, coupon, items: [{ id, size, qty }] }
     */
    createOrder: function (payload) {
      var sb = supabaseConfig();
      if (!sb) return Promise.reject(new Error('no_server'));
      return fetch(sb.url + '/rest/v1/rpc/create_order', { method: 'POST', headers: sbHeaders(sb), body: JSON.stringify({ payload: payload }) })
        .then(function (r) {
          return r.json().catch(function () { return {}; }).then(function (j) {
            if (r.ok && j && j.number) return j;
            var e = new Error((j && j.message) || ('http_' + r.status)); e.code = (j && j.message) || ''; throw e;
          });
        });
    },
    /** رسالة عربية لرمز خطأ الخادم. */
    orderError: function (e) {
      var m = String((e && (e.code || e.message)) || '');
      var k = m.split(':')[0];
      var map = {
        invalid_name: 'اكتب الاسم الكامل بالحروف فقط (حرفان على الأقل، بلا أرقام أو رموز).',
        invalid_phone: 'رقم الجوال غير صحيح. اكتبه بصيغة 05XXXXXXXX.',
        invalid_city: 'اختر المدينة من القائمة.',
        field_too_long: 'أحد الحقول أطول من المسموح. اختصر العنوان أو الملاحظات.',
        too_many_orders: 'أُرسلت عدة طلبات من هذا الرقم خلال دقائق. انتظر قليلاً ثم أعد المحاولة، أو تواصل معنا عبر واتساب.',
        invalid_shipping: 'طريقة الشحن المختارة غير متاحة الآن. اختر طريقة أخرى.',
        invalid_payment: 'طريقة الدفع المختارة غير متاحة الآن. اختر طريقة أخرى.',
        invalid_items: 'السلة فارغة أو فيها عدد كبير من المنتجات.',
        product_unavailable: 'أحد المنتجات في سلتك لم يعد متاحاً. احذفه من السلة ثم أعد المحاولة.',
        product_not_priced: 'أحد المنتجات في سلتك لم يُحدَّد سعره بعد. احذفه من السلة أو استفسر عنه عبر واتساب.',
        invalid_qty: 'الكمية غير مقبولة (من 1 إلى 20 لكل منتج).',
        invalid_size: 'اختر مقاساً صحيحاً لكل منتج في السلة.',
        invalid_coupon: 'الكوبون غير صالح. أزله من السلة ثم أعد المحاولة.',
        // المرحلة D: رسائل التحقق والحماية الجديدة على الخادم
        out_of_stock: 'الكمية المطلوبة من أحد المنتجات غير متوفرة الآن. قلّل الكمية أو تواصل معنا عبر واتساب.',
        duplicate_order: 'وصلنا هذا الطلب نفسه قبل قليل. تحقّق من رسائل واتساب، أو انتظر دقائق ثم أعد المحاولة.',
        coupon_rate_limited: 'محاولات كثيرة بكوبونات غير صحيحة. أزل الكوبون من السلة أو حاول بعد عشر دقائق.',
        store_busy: 'المتجر يستقبل طلبات كثيرة الآن. حاول بعد دقيقة، أو تواصل معنا عبر واتساب.',
        invalid_payload: 'تعذّر قراءة الطلب. حدّث الصفحة ثم أعد المحاولة.',
        invalid_text: 'لا يمكن إضافة روابط أو رموز برمجية في العنوان أو الملاحظات.',
        invalid_national_address: 'العنوان الوطني المختصر غير صحيح (مثال: RRRD2929). يمكنك تركه فارغاً.'
      };
      return map[k] || 'تعذّر تسجيل الطلب الآن بسبب مشكلة في الاتصال. حاول مرة أخرى، أو تواصل معنا عبر واتساب.';
    },

    /** أسعار يحددها المدير لمنتجات «قريباً»: { معرّف: { price, old } }. المنتج بلا سعر محفوظ يبقى «قريباً». */
    getPrices: function () { var m = serverIsSource() ? {} : read(K.prices, {}); return m && typeof m === 'object' ? m : {}; },
    setPrices: function (map) { return write(K.prices, map); },
    applyPrice: function (p, map) {
      var o = (map || this.getPrices())[String(p.id)];
      var price = o ? Number(o.price) : 0;
      if (!(price > 0)) return p;
      var old = Number(o.old) > price ? Number(o.old) : null;
      var r = {}; for (var k in p) r[k] = p[k];
      r.price = price; r.old = old; r.soon = false;
      return r;
    },

    getSettings: function () { var s = serverIsSource() ? null : read(K.settings, null); var o = clone(DEFAULT_SETTINGS); var c = catalog && catalog.settings; if (c) for (var q in c) o[q] = c[q]; if (s) for (var k in s) o[k] = s[k]; return o; },
    setSettings: function (s) { return write(K.settings, s); },
    waNumber: waNumber,
    /** رابط فتح محادثة مع المتجر. بدون رقم محفوظ يفتح واتساب ليختار العميل جهة الاتصال. */
    waUrl: function (text) {
      var n = waNumber(this.getSettings().whatsapp);
      return 'https://wa.me/' + (n || '') + (text ? '?text=' + encodeURIComponent(text) : '');
    },
    hasStoreNumber: function () { return waNumber(this.getSettings().whatsapp).length >= 11; },

    /** نص رسالة الطلب. لا يذكر أن الدفع تم: الدفع والتوصيل يُتفق عليهما في المحادثة. */
    orderMessage: function (o) {
      var L = [];
      L.push('السلام عليكم، أرغب بتأكيد طلب من متجر الرجل الراقي');
      L.push((o.server ? 'رقم الطلب: ' : 'رقم الطلب المرجعي: ') + o.ref);
      L.push('');
      L.push('المنتجات:');
      o.items.forEach(function (i, n) {
        L.push((n + 1) + ') ' + i.name);
        L.push('   المقاس: ' + (i.size || 'غير محدد') + ' | اللون: ' + (i.color || 'غير محدد'));
        L.push('   الكمية: ' + i.qty + ' × ' + i.price + ' ر.س = ' + (i.qty * i.price) + ' ر.س');
      });
      L.push('');
      L.push('المجموع الفرعي: ' + o.subtotal + ' ر.س');
      if (o.discount) L.push('الخصم (' + o.coupon + '): −' + o.discount + ' ر.س');
      L.push('الشحن (' + o.shipLabel + '): ' + o.shipFee + ' ر.س');
      L.push((o.server ? 'الإجمالي: ' : 'الإجمالي التقديري: ') + o.total + ' ر.س');
      L.push('');
      L.push('بيانات العميل:');
      L.push('الاسم: ' + o.name);
      L.push('الجوال: ' + o.phone);
      L.push('المدينة: ' + o.city);
      if (o.street) L.push('العنوان: ' + o.street);
      if (o.nat) L.push('العنوان الوطني المختصر: ' + o.nat);
      L.push('طريقة الدفع المفضلة: ' + o.payLabel);
      if (o.note) L.push('ملاحظات: ' + o.note);
      L.push('');
      L.push('حالة الدفع: لم يتم الدفع بعد — بانتظار تأكيد الطلب والاتفاق على الدفع والتوصيل.');
      return L.join('\n');
    }
  };
})();
