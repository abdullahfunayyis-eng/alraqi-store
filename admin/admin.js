/*
 * لوحة إدارة متجر الرجل الراقي — V2
 *
 * - الدخول عبر Supabase Auth (بريد + كلمة مرور). كلمة المرور لا تُحفظ أبداً؛ يحفظ المتصفح
 *   رمز الجلسة فقط وفي sessionStorage (يُمسح بإغلاق المتصفح).
 * - كل الصلاحيات يتحقق منها الخادم: سياسات RLS ودالة is_admin(). هذه الواجهة لا تمنح أي صلاحية بنفسها.
 * - كل نص قادم من القاعدة (خصوصاً بيانات العملاء) يُعرض عبر textContent لا innerHTML.
 */
(function () {
  'use strict';

  var cfg = window.RAQI_CONFIG || {};
  var $ = function (s, r) { return (r || document).querySelector(s); };
  var $$ = function (s, r) { return Array.prototype.slice.call((r || document).querySelectorAll(s)); };

  if (!cfg.supabaseUrl || !cfg.supabaseAnonKey || !window.supabase) {
    $('#cfgMissing').hidden = false;
    return;
  }

  var sb = window.supabase.createClient(cfg.supabaseUrl, cfg.supabaseAnonKey, {
    auth: { storage: window.sessionStorage, persistSession: true, autoRefreshToken: true, storageKey: 'raqi.admin.session' }
  });

  // إزالة أي بقايا من اللوحة القديمة (رمز GitHub)
  try { localStorage.removeItem('raqi.admin.token'); } catch (e) {}

  /* ---------- أدوات ---------- */
  function h(tag, attrs) {
    var el = document.createElement(tag);
    if (attrs) Object.keys(attrs).forEach(function (k) {
      var v = attrs[k];
      if (v == null || v === false) return;
      if (k === 'text') el.textContent = v;
      else if (k === 'class') el.className = v;
      else if (k.slice(0, 2) === 'on') el.addEventListener(k.slice(2), v);
      else if (k === 'value') el.value = v;
      else if (k === 'checked' || k === 'selected' || k === 'disabled' || k === 'required' || k === 'multiple') el[k] = !!v;
      else el.setAttribute(k, v === true ? '' : v);
    });
    for (var i = 2; i < arguments.length; i++) {
      var c = arguments[i];
      if (c == null || c === false) continue;
      if (Array.isArray(c)) c.forEach(function (x) { if (x != null && x !== false) el.appendChild(typeof x === 'string' ? document.createTextNode(x) : x); });
      else el.appendChild(typeof c === 'string' || typeof c === 'number' ? document.createTextNode(String(c)) : c);
    }
    return el;
  }
  function clear(el) { while (el.firstChild) el.removeChild(el.firstChild); return el; }
  function money(n) { return n == null ? '—' : Number(n).toLocaleString('ar-SA', { maximumFractionDigits: 2 }) + ' ر.س'; }
  function dt(s) { try { return new Date(s).toLocaleString('ar-SA', { dateStyle: 'medium', timeStyle: 'short' }); } catch (e) { return s; } }
  function imgUrl(u) { if (!u) return ''; return /^(https?:|data:|blob:)/.test(u) ? u : '../' + String(u).replace(/^\.?\//, ''); }
  function slugOf(name, id) { return String(name).trim().replace(/[^\p{L}\p{N}]+/gu, '-').replace(/^-|-$/g, '') + '-' + id; }
  function list(s) { return String(s || '').split(/[,،\n]/).map(function (x) { return x.trim(); }).filter(Boolean); }
  var toastT;
  function toast(msg, err) {
    var t = $('#toast'); t.textContent = msg; t.className = 'toast show' + (err ? ' err' : '');
    clearTimeout(toastT); toastT = setTimeout(function () { t.className = 'toast'; }, 3200);
  }
  function errText(e) {
    var m = (e && (e.message || e.error_description)) || String(e);
    if (/Invalid login credentials/i.test(m)) return 'البريد أو كلمة المرور غير صحيحة.';
    if (/permission denied|row-level security|42501/i.test(m)) return 'لا تملك صلاحية لهذه العملية.';
    if (/duplicate key/i.test(m)) return 'القيمة مستخدمة من قبل (مكررة).';
    if (/out_of_stock/i.test(m)) return 'لا يكفي المخزون لإعادة فتح هذا الطلب. عدّل المخزون أولاً.';
    if (/products_stock_nonneg/i.test(m)) return 'المخزون لا يكون أقل من صفر.';
    if (/exceeded the maximum allowed size|Payload too large|413/i.test(m)) return 'حجم الصورة أكبر من الحد المسموح (8 ميجابايت).';
    if (/mime type|invalid_mime_type|not supported/i.test(m)) return 'نوع الملف غير مسموح. المقبول: JPG أو PNG أو WEBP.';
    if (/violates check constraint/i.test(m)) return 'قيمة غير مقبولة: ' + m;
    return m;
  }
  function must(res) { if (res.error) throw res.error; return res.data; }

  var STATUS_P = { active: 'ظاهر', draft: 'مسودة', archived: 'مؤرشف' };
  var STATUS_O = { pending: 'بانتظار التأكيد', confirmed: 'مؤكد', paid: 'مدفوع', shipped: 'تم الشحن', delivered: 'تم التسليم', cancelled: 'ملغي' };
  var FLAGS = { 'new': 'جديد', feat: 'مميز', best: 'الأكثر مبيعاً', season: 'موسمي' };
  var SETTINGS = [
    ['whatsapp', 'رقم واتساب المتجر (دولي، أرقام فقط)'], ['email', 'البريد'], ['address', 'العنوان'],
    ['cr', 'السجل التجاري'], ['vat', 'الرقم الضريبي'], ['maroof', 'رابط معروف'],
    ['freeShipOver', 'شحن مجاني للطلبات فوق (ر.س) — فارغ = بدون'], ['returnDays', 'مدة الاسترجاع (أيام)']
  ];
  function pill(map, s) { return h('span', { class: 'pill st-' + s, text: map[s] || s }); }

  /* ---------- نافذة الحوار ---------- */
  var dlg = $('#dlg');
  $('#dlgClose').addEventListener('click', function () { dlg.close(); });
  function openDialog(title, body, actions) {
    $('#dlgTitle').textContent = title;
    clear($('#dlgBody')).appendChild(body);
    $('#dlgMsg').textContent = ''; $('#dlgMsg').className = 'msg';
    var foot = clear($('#dlgFoot'));
    actions.forEach(function (a) {
      foot.appendChild(h('button', { type: 'button', class: 'btn ' + (a.cls || ''), text: a.label, onclick: function (ev) {
        var b = ev.currentTarget; b.disabled = true; $('#dlgMsg').textContent = '';
        Promise.resolve().then(a.run).then(function (keep) { if (!keep) dlg.close(); })
          .catch(function (e) { $('#dlgMsg').textContent = errText(e); })
          .then(function () { b.disabled = false; });
      } }));
    });
    foot.appendChild(h('button', { type: 'button', class: 'btn ghost', text: 'إلغاء', onclick: function () { dlg.close(); } }));
    if (!dlg.open) dlg.showModal();
  }
  function field(label, input, cls) { return h('label', { class: cls || '' }, label, input); }

  /* ---------- الدخول والجلسة ---------- */
  var me = null;
  function show(view) {
    $('#loginView').hidden = view !== 'login';
    $('#appView').hidden = view !== 'app';
    $('#who').hidden = view !== 'app';
  }
  async function enter(session) {
    if (!session) { me = null; show('login'); return; }
    var ok = await sb.rpc('is_admin');
    if (ok.error || ok.data !== true) {
      await sb.auth.signOut();
      show('login');
      $('#loginMsg').textContent = 'هذا الحساب ليس من مشرفي المتجر.';
      return;
    }
    me = session.user;
    $('#whoEmail').textContent = me.email || '';
    show('app');
    loadRefs().then(function () { openTab(currentTab); });
  }
  $('#loginForm').addEventListener('submit', async function (ev) {
    ev.preventDefault();
    var f = ev.target, btn = f.querySelector('button');
    $('#loginMsg').textContent = ''; btn.disabled = true;
    try {
      var r = await sb.auth.signInWithPassword({ email: f.email.value.trim(), password: f.password.value });
      f.password.value = '';
      if (r.error) throw r.error;
      await enter(r.data.session);
    } catch (e) { $('#loginMsg').textContent = errText(e); }
    btn.disabled = false;
  });
  $('#logoutBtn').addEventListener('click', async function () { await sb.auth.signOut(); show('login'); });
  sb.auth.onAuthStateChange(function (event) { if (event === 'SIGNED_OUT') show('login'); });

  /* ---------- مراجع مشتركة ---------- */
  var refs = { brands: [], cats: [] };
  async function loadRefs() {
    refs.brands = must(await sb.from('brands').select('*').order('sort').order('id'));
    refs.cats = must(await sb.from('categories').select('*').order('sort'));
    var sel = $('#prdCat'); clear(sel).appendChild(h('option', { value: '', text: 'كل الأقسام' }));
    refs.cats.forEach(function (c) { sel.appendChild(h('option', { value: c.name, text: c.name })); });
  }

  /* ---------- التبويبات ---------- */
  var currentTab = 'orders';
  var loaders = {};
  function openTab(t) {
    currentTab = t;
    $$('.tabs button').forEach(function (b) { b.classList.toggle('on', b.dataset.tab === t); b.setAttribute('aria-selected', b.dataset.tab === t); });
    $$('.pane').forEach(function (p) { p.hidden = p.dataset.pane !== t; });
    if (loaders[t]) loaders[t]().catch(function (e) { toast(errText(e), true); });
  }
  $$('.tabs button').forEach(function (b) { b.addEventListener('click', function () { openTab(b.dataset.tab); }); });

  /* ================= الطلبات ================= */
  var orders = [];
  (function () {
    var s = $('#ordStatus');
    Object.keys(STATUS_O).forEach(function (k) { s.appendChild(h('option', { value: k, text: STATUS_O[k] })); });
  })();
  loaders.orders = async function () {
    var q = sb.from('orders').select('id,number,status,customer_name,phone,city,total,created_at').order('created_at', { ascending: false }).limit(500);
    if ($('#ordStatus').value) q = q.eq('status', $('#ordStatus').value);
    orders = must(await q);
    renderOrders();
  };
  function renderOrders() {
    var term = $('#ordQ').value.trim().toLowerCase();
    var rows = orders.filter(function (o) {
      return !term || [o.number, o.phone, o.customer_name].join(' ').toLowerCase().indexOf(term) >= 0;
    });
    var tb = clear($('#ordTbl tbody'));
    rows.forEach(function (o) {
      tb.appendChild(h('tr', null,
        h('td', null, h('b', { text: o.number })), h('td', { text: dt(o.created_at) }),
        h('td', { text: o.customer_name }), h('td', { text: o.city }), h('td', { text: money(o.total) }),
        h('td', null, pill(STATUS_O, o.status)),
        h('td', null, h('button', { type: 'button', class: 'btn ghost sm', text: 'التفاصيل', onclick: function () { openOrder(o.id); } }))));
    });
    $('#ordEmpty').hidden = rows.length > 0;
  }
  $('#ordQ').addEventListener('input', renderOrders);
  $('#ordStatus').addEventListener('change', function () { loaders.orders().catch(function (e) { toast(errText(e), true); }); });
  $('#ordReload').addEventListener('click', function () { loaders.orders().catch(function (e) { toast(errText(e), true); }); });

  async function openOrder(id) {
    var o = must(await sb.from('orders').select('*').eq('id', id).single());
    var items = must(await sb.from('order_items').select('*').eq('order_id', id).order('id'));
    var evs = must(await sb.from('order_events').select('*').eq('order_id', id).order('created_at'));
    var wa = 'https://wa.me/' + encodeURIComponent(o.phone) + '?text=' + encodeURIComponent('مرحباً ' + o.customer_name + '، بخصوص طلبك رقم ' + o.number + ' من متجر الرجل الراقي.');
    var st = h('select', null, Object.keys(STATUS_O).map(function (k) { return h('option', { value: k, text: STATUS_O[k], selected: k === o.status }); }));
    var note = h('textarea', { value: o.admin_note || '', maxlength: '1000' });
    var body = h('div', null,
      h('dl', { class: 'kv' },
        h('dt', { text: 'الحالة' }), h('dd', null, pill(STATUS_O, o.status)),
        h('dt', { text: 'التاريخ' }), h('dd', { text: dt(o.created_at) }),
        h('dt', { text: 'العميل' }), h('dd', { text: o.customer_name }),
        h('dt', { text: 'الجوال' }), h('dd', null, h('a', { href: wa, target: '_blank', rel: 'noopener noreferrer', dir: 'ltr', text: '+' + o.phone + ' (واتساب)' })),
        h('dt', { text: 'المدينة' }), h('dd', { text: o.city }),
        h('dt', { text: 'الشارع / الحي' }), h('dd', { text: o.street || '—' }),
        h('dt', { text: 'العنوان الوطني' }), h('dd', { text: o.national_address || '—' }),
        h('dt', { text: 'ملاحظة العميل' }), h('dd', { text: o.note || '—' }),
        h('dt', { text: 'الشحن' }), h('dd', { text: o.ship_label + ' — ' + money(o.ship_fee) }),
        h('dt', { text: 'الدفع' }), h('dd', { text: o.pay_label }),
        h('dt', { text: 'الكوبون' }), h('dd', { text: o.coupon || '—' })),
      h('div', { class: 'tbl-wrap' }, h('table', { class: 'tbl' },
        h('thead', null, h('tr', null, h('th', { text: 'المنتج' }), h('th', { text: 'المقاس' }), h('th', { text: 'السعر' }), h('th', { text: 'الكمية' }), h('th', { text: 'المجموع' }))),
        h('tbody', null, items.map(function (it) {
          return h('tr', null, h('td', { class: 'wrap', text: (it.product_id ? '#' + it.product_id + ' ' : '') + it.name }), h('td', { text: it.size || '—' }),
            h('td', { text: money(it.price) }), h('td', { text: it.qty }), h('td', { text: money(it.price * it.qty) }));
        })))),
      h('dl', { class: 'kv', style: 'margin-top:12px' },
        h('dt', { text: 'المجموع' }), h('dd', { text: money(o.subtotal) }),
        h('dt', { text: 'الخصم' }), h('dd', { text: money(o.discount) }),
        h('dt', { text: 'الشحن' }), h('dd', { text: money(o.ship_fee) }),
        h('dt', null, h('b', { text: 'الإجمالي' })), h('dd', null, h('b', { text: money(o.total) }))),
      h('div', { class: 'f2' }, field('تغيير الحالة', st), field('ملاحظة داخلية (لا يراها العميل)', note, 'full')),
      h('p', { class: 'hint', text: 'سجل الحالات:' }),
      h('ul', { class: 'events' }, evs.map(function (e) { return h('li', { text: dt(e.created_at) + ' — ' + (STATUS_O[e.status] || e.status) }); })));
    openDialog('الطلب ' + o.number, body, [{ label: 'حفظ', run: async function () {
      must(await sb.from('orders').update({ status: st.value, admin_note: note.value.trim() }).eq('id', id));
      toast('تم حفظ الطلب');
      await loaders.orders();
    } }]);
  }

  /* ================= المنتجات ================= */
  var products = [];
  loaders.products = async function () {
    products = must(await sb.from('products').select('*').order('id'));
    renderProducts();
  };
  function brandName(id) { var b = refs.brands.filter(function (x) { return x.id === id; })[0]; return b ? b.name : '—'; }
  function renderProducts() {
    var term = $('#prdQ').value.trim().toLowerCase(), st = $('#prdStatus').value, cat = $('#prdCat').value;
    var rows = products.filter(function (p) {
      return (!st || p.status === st) && (!cat || p.cat === cat) && (!term || (p.id + ' ' + p.name).toLowerCase().indexOf(term) >= 0);
    });
    $('#prdCount').textContent = rows.length + ' من ' + products.length + ' منتج — الظاهر للزوار: ' + products.filter(function (p) { return p.status === 'active'; }).length;
    var tb = clear($('#prdTbl tbody'));
    rows.forEach(function (p) {
      tb.appendChild(h('tr', null,
        h('td', null, p.img ? h('img', { class: 'th', src: imgUrl(p.img), alt: '', loading: 'lazy' }) : null),
        h('td', { text: p.id }), h('td', { class: 'wrap', text: p.name }), h('td', { text: p.cat }),
        h('td', { text: brandName(p.brand_id) }),
        h('td', null, p.price == null ? h('span', { class: 'hint', text: 'قريباً' }) : money(p.price), p.old_price ? h('s', { class: 'hint', text: ' ' + money(p.old_price) }) : null),
        h('td', null, pill(STATUS_P, p.status)),
        h('td', null, h('button', { type: 'button', class: 'btn ghost sm', text: 'تعديل', onclick: function () { editProduct(p); } }))));
    });
  }
  ['#prdQ', '#prdStatus', '#prdCat'].forEach(function (s) { $(s).addEventListener(s === '#prdQ' ? 'input' : 'change', renderProducts); });
  $('#prdNew').addEventListener('click', function () { editProduct(null); });

  // نوع الصورة الحقيقي من أول بايتات الملف (التوقيع)، لا من اسمه أو النوع الذي يعلنه المتصفح.
  async function sniffImage(file) {
    var b = new Uint8Array(await file.slice(0, 12).arrayBuffer());
    var at = function (i, bytes) { return bytes.every(function (x, j) { return b[i + j] === x; }); };
    if (at(0, [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (at(0, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) return 'image/png';
    if (at(0, [0x52, 0x49, 0x46, 0x46]) && at(8, [0x57, 0x45, 0x42, 0x50])) return 'image/webp';
    return '';
  }

  async function uploadImage(file, pid) {
    if (!/^image\/(jpeg|png|webp)$/.test(file.type)) throw new Error('الصيغ المقبولة: JPG أو PNG أو WEBP');
    if (file.size > 8 * 1024 * 1024) throw new Error('حجم الصورة أكبر من 8 ميجابايت');
    if (file.size < 64) throw new Error('الملف فارغ أو تالف');
    var real = await sniffImage(file);
    if (!real) throw new Error('الملف ليس صورة JPG أو PNG أو WEBP حقيقية (تم فحص محتواه)');
    if (real !== file.type) throw new Error('امتداد الملف لا يطابق محتواه. احفظ الصورة من جديد ثم ارفعها');
    var ext = { 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp' }[real];
    var folder = String(pid || 'new').toLowerCase().replace(/[^a-z0-9-]/g, '').slice(0, 40) || 'new';
    var path = 'p' + folder + '/' + Date.now() + '-' + Math.random().toString(36).slice(2, 8) + '.' + ext;
    // تُرفع الصورة كما هي دون أي تعديل على ألوانها.
    must(await sb.storage.from('products').upload(path, file, { contentType: real, cacheControl: '31536000', upsert: false }));
    return sb.storage.from('products').getPublicUrl(path).data.publicUrl;
  }

  function editProduct(p) {
    var isNew = !p;
    p = p || { name: '', cat: '', k: [], brand_id: null, price: null, old_price: null, status: 'draft', flags: [], tagline: '', img: '', img2: '', gallery: [], sizes: [] };
    var imgs = [p.img, p.img2].concat(p.gallery || []).filter(function (u, i, a) { return u && a.indexOf(u) === i; });

    var f = {
      name: h('input', { value: p.name, required: true, maxlength: '160' }),
      cat: h('select', null, h('option', { value: '', text: '— اختر —' }), refs.cats.map(function (c) { return h('option', { value: c.name, text: c.name, selected: c.name === p.cat }); }),
        p.cat && !refs.cats.some(function (c) { return c.name === p.cat; }) ? h('option', { value: p.cat, text: p.cat, selected: true }) : null),
      k: h('input', { value: (p.k || []).join(', '), dir: 'ltr', placeholder: 'shoes, easternshoes' }),
      brand: h('select', null, h('option', { value: '', text: 'بدون علامة' }), refs.brands.map(function (b) { return h('option', { value: b.id, text: b.name, selected: b.id === p.brand_id }); })),
      price: h('input', { type: 'number', min: '0', step: '0.01', value: p.price == null ? '' : p.price, placeholder: 'فارغ = قريباً' }),
      old: h('input', { type: 'number', min: '0', step: '0.01', value: p.old_price == null ? '' : p.old_price, placeholder: 'السعر قبل الخصم (اختياري)' }),
      status: h('select', null, Object.keys(STATUS_P).map(function (k) { return h('option', { value: k, text: STATUS_P[k], selected: k === p.status }); })),
      tagline: h('input', { value: p.tagline || '', maxlength: '200' }),
      sizes: h('input', { value: (p.sizes || []).join(', '), placeholder: 'مثال: 40, 41, 42 — فارغ = بلا مقاسات' }),
      flags: Object.keys(FLAGS).map(function (k) { return h('label', { class: 'inline' }, h('input', { type: 'checkbox', value: k, checked: (p.flags || []).indexOf(k) >= 0 }), FLAGS[k]); }),
      file: h('input', { type: 'file', accept: 'image/jpeg,image/png,image/webp', multiple: true })
    };
    var imgBox = h('div', { class: 'imgs' });
    function drawImgs() {
      clear(imgBox);
      imgs.forEach(function (u, i) {
        imgBox.appendChild(h('figure', null, h('img', { src: imgUrl(u), alt: '' }),
          h('figcaption', { text: i === 0 ? 'الرئيسية' : i === 1 ? 'الثانية' : 'معرض' }),
          h('div', { class: 'acts' },
            i > 0 ? h('button', { type: 'button', text: '→', title: 'تقديم', onclick: function () { imgs.splice(i - 1, 0, imgs.splice(i, 1)[0]); drawImgs(); } }) : null,
            h('button', { type: 'button', text: 'حذف', onclick: function () { imgs.splice(i, 1); drawImgs(); } }))));
      });
      if (!imgs.length) imgBox.appendChild(h('p', { class: 'hint', text: 'لا توجد صور.' }));
    }
    drawImgs();
    f.file.addEventListener('change', async function () {
      var files = Array.prototype.slice.call(f.file.files);
      $('#dlgMsg').className = 'msg ok'; $('#dlgMsg').textContent = 'جارٍ رفع ' + files.length + ' صورة…';
      try {
        for (var i = 0; i < files.length; i++) imgs.push(await uploadImage(files[i], p.id));
        $('#dlgMsg').textContent = 'تم الرفع. اضغط «حفظ» لاعتماد الصور.';
      } catch (e) { $('#dlgMsg').className = 'msg'; $('#dlgMsg').textContent = errText(e); }
      f.file.value = ''; drawImgs();
    });

    var body = h('div', { class: 'f2' },
      field('اسم المنتج', f.name, 'full'),
      field('القسم', f.cat), field('العلامة التجارية', f.brand),
      field('السعر (ر.س)', f.price), field('السعر السابق', f.old),
      field('الحالة', f.status), field('المقاسات', f.sizes),
      field('العبارة المختصرة', f.tagline, 'full'),
      field('مفاتيح الأقسام الإضافية (للمطورين)', f.k, 'full'),
      h('div', { class: 'full' }, h('p', { class: 'hint', text: 'الشارات:' }), h('div', { class: 'row' }, f.flags)),
      h('div', { class: 'full' }, h('p', { class: 'hint', text: 'الصور (الأولى هي الرئيسية). تُرفع كما هي دون تعديل ألوانها.' }), imgBox, f.file));

    var actions = [{ label: 'حفظ', run: async function () {
      var name = f.name.value.trim();
      if (!name) throw new Error('اكتب اسم المنتج');
      if (!f.cat.value) throw new Error('اختر القسم');
      var price = f.price.value === '' ? null : Number(f.price.value);
      var old = f.old.value === '' ? null : Number(f.old.value);
      if (price != null && !(price > 0)) throw new Error('السعر يجب أن يكون أكبر من صفر أو فارغاً');
      if (old != null && (price == null || !(old > price))) throw new Error('السعر السابق يجب أن يكون أكبر من السعر الحالي');
      if (f.status.value === 'active' && !imgs.length) throw new Error('لا يمكن إظهار منتج بلا صور');
      var cat = refs.cats.filter(function (c) { return c.name === f.cat.value; })[0];
      var k = list(f.k.value); if (cat && k.indexOf(cat.key) < 0) k.unshift(cat.key);
      var row = {
        name: name, cat: f.cat.value, k: k, brand_id: f.brand.value || null,
        price: price, old_price: old, status: f.status.value,
        flags: f.flags.map(function (l) { return l.querySelector('input'); }).filter(function (i) { return i.checked; }).map(function (i) { return i.value; }),
        tagline: f.tagline.value.trim() || null, sizes: list(f.sizes.value),
        img: imgs[0] || null, img2: imgs[1] || null, gallery: imgs.slice(2)
      };
      if (isNew) {
        var created = must(await sb.from('products').insert(Object.assign({ slug: 'tmp-' + Date.now() }, row)).select('id').single());
        must(await sb.from('products').update({ slug: slugOf(name, created.id) }).eq('id', created.id));
        toast('تمت إضافة المنتج #' + created.id);
      } else {
        must(await sb.from('products').update(row).eq('id', p.id));
        toast('تم حفظ المنتج #' + p.id);
      }
      await loaders.products();
    } }];
    if (!isNew && p.status !== 'archived') actions.push({ label: 'أرشفة (إخفاء دون حذف)', cls: 'danger', run: async function () {
      if (!confirm('أرشفة المنتج #' + p.id + '؟ سيختفي من المتجر ويبقى محفوظاً.')) return true;
      must(await sb.from('products').update({ status: 'archived' }).eq('id', p.id));
      toast('تمت الأرشفة'); await loaders.products();
    } });
    openDialog(isNew ? 'منتج جديد' : 'تعديل المنتج #' + p.id, body, actions);
  }

  /* ================= العلامات ================= */
  loaders.brands = async function () {
    await loadRefs();
    var tb = clear($('#brTbl tbody'));
    refs.brands.forEach(function (b) {
      tb.appendChild(h('tr', null,
        h('td', null, b.logo ? h('img', { class: 'th', src: imgUrl(b.logo), alt: b.name, style: 'object-fit:contain' }) : h('span', { class: 'hint', text: '—' })),
        h('td', { dir: 'ltr', text: b.id }), h('td', { text: b.name }),
        h('td', { text: b.ticker ? 'نعم' : 'لا' }), h('td', { text: b.visible ? 'نعم' : 'لا' }), h('td', { text: b.sort }),
        h('td', null, h('button', { type: 'button', class: 'btn ghost sm', text: 'تعديل', onclick: function () { editBrand(b); } }))));
    });
  };
  $('#brNew').addEventListener('click', function () { editBrand(null); });
  function editBrand(b) {
    var isNew = !b; b = b || { id: '', name: '', logo: '', ticker: true, visible: true, sort: refs.brands.length };
    var logo = b.logo;
    var f = {
      id: h('input', { value: b.id, dir: 'ltr', disabled: !isNew, placeholder: 'حروف إنجليزية صغيرة وأرقام و-' }),
      name: h('input', { value: b.name }), sort: h('input', { type: 'number', value: b.sort }),
      ticker: h('input', { type: 'checkbox', checked: b.ticker }), visible: h('input', { type: 'checkbox', checked: b.visible }),
      file: h('input', { type: 'file', accept: 'image/png,image/webp,image/jpeg' })
    };
    var prev = h('div', { class: 'imgs' });
    function draw() { clear(prev); if (logo) prev.appendChild(h('figure', null, h('img', { src: imgUrl(logo), alt: '', style: 'object-fit:contain' }), h('div', { class: 'acts' }, h('button', { type: 'button', text: 'إزالة', onclick: function () { logo = ''; draw(); } })))); }
    draw();
    f.file.addEventListener('change', async function () {
      try { logo = await uploadImage(f.file.files[0], 'brand-' + (f.id.value || 'new')); draw(); } catch (e) { $('#dlgMsg').textContent = errText(e); }
      f.file.value = '';
    });
    var body = h('div', { class: 'f2' }, field('المعرّف', f.id), field('الاسم', f.name), field('الترتيب', f.sort),
      h('div', null, h('label', { class: 'inline' }, f.ticker, 'تظهر في شريط العلامات'), h('label', { class: 'inline' }, f.visible, 'ظاهرة للزوار')),
      h('div', { class: 'full' }, h('p', { class: 'hint', text: 'الشعار (الأصل المعتمد فقط):' }), prev, f.file));
    openDialog(isNew ? 'علامة جديدة' : 'تعديل ' + b.name, body, [{ label: 'حفظ', run: async function () {
      var row = { name: f.name.value.trim(), logo: logo || '', ticker: f.ticker.checked, visible: f.visible.checked, sort: Number(f.sort.value) || 0 };
      if (!row.name) throw new Error('اكتب الاسم');
      if (isNew) {
        row.id = f.id.value.trim().toLowerCase();
        if (!/^[a-z0-9-]+$/.test(row.id)) throw new Error('المعرّف: حروف إنجليزية صغيرة وأرقام و- فقط');
        must(await sb.from('brands').insert(row));
      } else must(await sb.from('brands').update(row).eq('id', b.id));
      toast('تم الحفظ'); await loaders.brands();
    } }]);
  }

  /* ================= الإعدادات والشحن والدفع ================= */
  loaders.settings = async function () {
    var rows = must(await sb.from('store_settings').select('*'));
    var map = {}; rows.forEach(function (r) { map[r.key] = r.value; });
    var form = clear($('#setForm'));
    SETTINGS.forEach(function (s) { form.appendChild(field(s[1], h('input', { name: s[0], value: map[s[0]] || '', dir: /whatsapp|email|maroof|cr|vat/.test(s[0]) ? 'ltr' : null }))); });
    form.appendChild(h('button', { type: 'submit', class: 'btn', text: 'حفظ الإعدادات' }));

    var ships = must(await sb.from('shipping_methods').select('*').order('sort'));
    var pays = must(await sb.from('payment_methods').select('*').order('sort'));
    drawMethods($('#shipList'), 'shipping_methods', ships, true);
    drawMethods($('#payList'), 'payment_methods', pays, false);
  };
  $('#setForm').addEventListener('submit', async function (ev) {
    ev.preventDefault();
    try {
      var wa = ev.target.whatsapp.value.replace(/\D/g, '').replace(/^00/, '').replace(/^0(5\d{8})$/, '966$1').replace(/^(5\d{8})$/, '966$1');
      if (wa && !/^9665\d{8}$/.test(wa)) throw new Error('رقم واتساب بالصيغة الدولية: 9665xxxxxxxx');
      var fs = ev.target.freeShipOver.value.trim();
      if (fs && !(Number(fs) > 0)) throw new Error('حد الشحن المجاني يجب أن يكون رقماً موجباً أو فارغاً');
      var rows = SETTINGS.map(function (s) { var v = ev.target[s[0]].value.trim(); return { key: s[0], value: s[0] === 'whatsapp' ? wa : v, is_public: true }; });
      must(await sb.from('store_settings').upsert(rows));
      toast('تم حفظ الإعدادات');
    } catch (e) { toast(errText(e), true); }
  });
  function drawMethods(box, table, rows, withFee) {
    clear(box);
    rows.forEach(function (m) {
      var label = h('input', { value: m.label }), fee = withFee ? h('input', { type: 'number', min: '0', step: '0.01', value: m.fee }) : null;
      var act = h('input', { type: 'checkbox', checked: m.active });
      box.appendChild(h('div', { class: 'row' },
        field(m.key, label), withFee ? field('الرسوم', fee) : null,
        h('label', { class: 'inline' }, act, 'مفعّل'),
        h('button', { type: 'button', class: 'btn ghost sm', text: 'حفظ', onclick: async function () {
          try {
            var row = { label: label.value.trim(), active: act.checked };
            if (withFee) row.fee = Number(fee.value) || 0;
            must(await sb.from(table).update(row).eq('key', m.key)); toast('تم الحفظ');
          } catch (e) { toast(errText(e), true); }
        } })));
    });
  }
  function newMethod(table, withFee) {
    var key = h('input', { dir: 'ltr', placeholder: 'مثال: express' }), label = h('input'), fee = h('input', { type: 'number', min: '0', step: '0.01', value: '0' });
    openDialog(withFee ? 'طريقة شحن جديدة' : 'طريقة دفع جديدة', h('div', { class: 'f2' }, field('المعرّف', key), field('الاسم الظاهر', label), withFee ? field('الرسوم', fee) : null),
      [{ label: 'إضافة', run: async function () {
        var row = { key: key.value.trim().toLowerCase(), label: label.value.trim(), sort: 99 };
        if (!/^[a-z0-9_-]+$/.test(row.key) || !row.label) throw new Error('أكمل المعرّف (إنجليزي) والاسم');
        if (withFee) row.fee = Number(fee.value) || 0;
        must(await sb.from(table).insert(row)); toast('تمت الإضافة'); await loaders.settings();
      } }]);
  }
  $('#shipNew').addEventListener('click', function () { newMethod('shipping_methods', true); });
  $('#payNew').addEventListener('click', function () { newMethod('payment_methods', false); });

  /* ================= الكوبونات ================= */
  loaders.coupons = async function () {
    var rows = must(await sb.from('coupons').select('*').order('code'));
    var tb = clear($('#cpTbl tbody'));
    rows.forEach(function (c) {
      var pct = h('input', { type: 'number', min: '1', max: '90', value: c.pct, style: 'width:90px' });
      var act = h('input', { type: 'checkbox', checked: c.active });
      tb.appendChild(h('tr', null, h('td', { dir: 'ltr', text: c.code }), h('td', null, pct), h('td', null, act),
        h('td', null, h('button', { type: 'button', class: 'btn ghost sm', text: 'حفظ', onclick: async function () {
          try { must(await sb.from('coupons').update({ pct: Number(pct.value), active: act.checked }).eq('code', c.code)); toast('تم الحفظ'); }
          catch (e) { toast(errText(e), true); }
        } }))));
    });
  };
  $('#cpNew').addEventListener('click', function () {
    var code = h('input', { dir: 'ltr' }), pct = h('input', { type: 'number', min: '1', max: '90', value: '10' });
    openDialog('كوبون جديد', h('div', { class: 'f2' }, field('الرمز', code), field('نسبة الخصم %', pct)), [{ label: 'إضافة', run: async function () {
      var row = { code: code.value.trim().toUpperCase(), pct: Number(pct.value) };
      if (!/^[A-Z0-9_-]{3,30}$/.test(row.code)) throw new Error('الرمز: 3–30 حرفاً إنجليزياً أو رقماً');
      if (!(row.pct >= 1 && row.pct <= 90)) throw new Error('النسبة بين 1 و90');
      must(await sb.from('coupons').insert(row)); toast('تمت الإضافة'); await loaders.coupons();
    } }]);
  });

  /* ---------- البدء ---------- */
  sb.auth.getSession().then(function (r) { enter(r.data && r.data.session); });
})();
