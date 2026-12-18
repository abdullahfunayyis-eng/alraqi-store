/*
 * إعدادات الاتصال العامة لمتجر الرجل الراقي.
 *
 * يوضع هنا فقط: رابط مشروع Supabase ومفتاح anon العام (مصمَّم ليكون في الواجهة،
 * والحماية الفعلية من سياسات RLS في قاعدة البيانات).
 *
 * ممنوع منعاً باتاً وضع مفتاح service_role أو أي مفتاح سري هنا.
 *
 * إن تُرك الحقلان فارغين يعمل المتجر من products.json كما هو.
 */
window.RAQI_CONFIG = {
  supabaseUrl: 'https://kxqtgcnbzwqepicjjjoh.supabase.co',
  supabaseAnonKey: 'sb_publishable_vRrayvuwFxmDkx6WclLveg_xUCcfjwf',   // المفتاح العام فقط: Publishable key (sb_publishable_...) أو anon القديم
  // نطاق الموقع الرسمي: يُستخدم في الروابط الأساسية (canonical) وبيانات جوجل المنظّمة. غيّره هنا وفي scripts/build-sitemap.mjs إن تغيّر النطاق.
  siteUrl: 'https://alrajul-alraqi.netlify.app'
};
