import { PATHS } from '../components/Icon';
import { t } from '../i18n';

/*
 * «كيف يعمل الموقع»: the steps of buying on the site and of selling on it, and
 * the questions a newcomer has. /how-it-works shows everything. The app shows the same words.
 */

export interface HowStep {
  icon: string;
  title: string;
  text: string;
}

export interface HowQuestion {
  title: string;
  text: string;
  link?: { to: string; label: string };
}

export const customerSteps = (): HowStep[] => [
  { icon: PATHS.search, title: t('اختر ما تحتاجه'), text: t('تصفّح منتجات وخدمات الشركات التقنية، وقارن الأسعار والضمان.') },
  { icon: PATHS.box, title: t('اطلب وادفع بالتحويل'), text: t('حوّل المبلغ إلى حساب الشركة البنكي، وارفع صورة الإيصال مع الطلب.') },
  { icon: PATHS.chat, title: t('الشركة تؤكد وتجهّز'), text: t('تراجع الشركة الإيصال وتجهّز طلبك، وتتابع معها في المحادثة.') },
  { icon: PATHS.pin, title: t('استلم طلبك'), text: t('استلمه من الشركة أو بالتوصيل، ومعه التركيب إن طلبته.') },
];

export const customerQuestions = (): HowQuestion[] => [
  {
    title: t('الدفع والإيصال'),
    text: t('تدفع بتحويل بنكي إلى حساب الشركة مباشرة، ثم ترفع صورة الإيصال. يبقى الدفع «بانتظار التأكيد» حتى تراجعه الشركة.'),
  },
  {
    title: t('الخدمات والفنيون'),
    text: t('اطلب خدمة مثل التركيب أو الصيانة من صفحة الخدمة، ثم تتفق معك الشركة على السعر وموعد الزيارة وترسل لك فنيًا. تدفع بإيصال تحويل قبل الزيارة أو بعد إكمال العمل، حسب الاتفاق.'),
    link: { to: '/browse?kind=services', label: t('تصفّح الخدمات') },
  },
  {
    title: t('إلغاء الطلب'),
    text: t('قبل خروج الطلب للتوصيل يمكنك طلب إلغائه مع ذكر السبب، والشركة تقرر. إذا قبلت تعيد لك المبلغ.'),
  },
  {
    title: t('الضمان وحالة المنتج'),
    text: t('تظهر حالة المنتج (جديد أو مستعمل أو مجدّد) ومدة الضمان في صفحته قبل أن تطلب.'),
  },
  {
    title: t('إذا واجهتك مشكلة'),
    text: t('راسل الشركة من المحادثة، أو أرسل بلاغًا لإدارة المنصة وتابع الرد عليه.'),
    link: { to: '/reports/new', label: t('الإبلاغ عن مشكلة') },
  },
];

export const companySteps = (): HowStep[] => [
  { icon: PATHS.building, title: t('سجّل شركتك'), text: t('أرسل طلب انضمام من sictm.net، ويراجعه فريق المنصة ويتواصل معك.') },
  { icon: PATHS.grid, title: t('جهّز متجرك'), text: t('ادخل لوحة الشركة، وأضف منتجاتك وخدماتك وأسعارك وحسابك البنكي.') },
  { icon: PATHS.bell, title: t('استقبل الطلبات'), text: t('يصلك كل طلب مع إيصال التحويل وتنبيه فوري. راجع الإيصال وأكّد الدفع.') },
  { icon: PATHS.wrench, title: t('جهّز وسلّم'), text: t('حدّث حالة الطلب حتى التسليم، وأرسل فنيًا للتركيب إن طلبه العميل.') },
];
