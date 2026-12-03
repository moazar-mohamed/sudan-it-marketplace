// The privacy policy (Google Play asks for this page). What it says must stay
// true: the 90 days are wipeDeleted.ts in the admin panel and the security rules.

/** A section: its lines are paragraphs; `- ` makes a list item, `a | b` a row of a table. */
export interface PolicySection {
  title: string;
  lines: string[];
}

export const POLICY_UPDATED = new Date(2026, 11, 3);
export const POLICY_EMAIL = 'sudanict2@gmail.com';

const ar: PolicySection[] = [
  {
    title: '',
    lines: [
      'تشرح هذه السياسة ما نجمعه في سوق السودان للتقنية (موقع sictm.net وتطبيق أندرويد)، ولماذا، ومن يراه، ومتى نحذفه.',
      'يمكنك التصفّح بدون حساب. نطلب الحساب فقط عند الشراء أو طلب خدمة أو مراسلة شركة أو حفظ المفضلة.',
    ],
  },
  {
    title: '1. ما نجمعه',
    lines: [
      'الاسم والبريد الإلكتروني | عند إنشاء الحساب، للدخول والتعريف بك عند الشركة',
      'رقم الهاتف | إن كتبته في ملفك أو عند الطلب، ليتواصل معك البائع أو الفني',
      'المدينة | عند إنشاء الحساب، لإظهار الشركات التي تخدم مدينتك أولًا',
      'العنوان أو الموقع على الخريطة | عند طلب توصيل أو خدمة، للوصول إليك. لا نقرأ موقع جهازك إلا إذا ضغطت زر الموقع',
      'صورة إيصال التحويل | عند الطلب، لتتأكد الشركة من الدفع',
      'الطلبات وطلبات الخدمات والتقييمات | عند استخدامها، لتنفيذ الطلب وعرض تقييمك',
      'المحادثات والصور المرسلة فيها | عند المراسلة، للتواصل بينك وبين الشركة أو الفني',
      'البلاغات | عند إرسالها، لحل المشكلة',
      'من حظرته في المحادثات | عند الحظر، لمنع المراسلة بينكما',
      'صورة الملف الشخصي | إن أضفتها، لعرضها في حسابك',
      'بيانات طلب انضمام شركة | إن سجّلت شركتك، لمراجعة الطلب',
      'عنوان الإشعارات في جهازك | إن فعّلت الإشعارات، لإرسالها إليك',
      'الأيام التي فتحت فيها التطبيق أو الموقع، والمنتجات التي فتحتها | أثناء الاستخدام بحساب، لمعرفة حجم الاستخدام والمنتجات الأكثر مشاهدة',
      'قياسات سرعة التطبيق والموقع | تلقائيًا، لتحسين الأداء',
      'لا نجمع بيانات بطاقات بنكية. الدفع تحويل بنكي تقوم به خارج التطبيق إلى حساب الشركة.',
    ],
  },
  {
    title: '2. من يرى بياناتك',
    lines: [
      '- الشركة التي طلبت منها: اسمك ورقمك وعنوانك وطلبك وإيصالك ومحادثتك معها، ومحادثتك مع فنيها.',
      '- الفني المعيّن لطلبك: اسمك ورقمك وعنوانك والمطلوب. لا يرى الإيصال.',
      '- فريق المنصة: حسابك وطلباتك وإيصالاتك وبلاغاتك، لحل المشاكل ومنع الاحتيال. لا يستطيع الفريق فتح محادثاتك. يرى فقط نص الرسالة في البلاغ إن بلّغ عنها أحد الطرفين، ويمكنه مراجعة النص القديم لرسالة عُدّلت أو حُذفت عند النزاع.',
      '- كل الزوار: تقييمك واسمك الأول وأول حرف من اسمك الثاني فقط.',
      'لا نبيع بياناتك، ولا نعطيها لأحد لأغراض الإعلانات.',
    ],
  },
  {
    title: '3. خدمات نعتمد عليها',
    lines: [
      '- Google Firebase: تسجيل الدخول وحفظ البيانات والإشعارات وقياس الأداء، والحماية (reCAPTCHA في الموقع وPlay Integrity في التطبيق). وإن دخلت بحساب Google فنستلم منه اسمك وبريدك.',
      '- Cloudflare: تمرير الإشعارات، ومنها نص رسالة المحادثة التي تصلك كإشعار.',
      '- OpenStreetMap: عرض الخرائط. يصلها عنوان الإنترنت الخاص بك عند فتح الخريطة.',
      '- GitHub: تنزيل ملف التطبيق، إن نزّلته من الموقع.',
      'قد تكون خوادم هذه الخدمات خارج السودان. لكل خدمة سياسة خصوصية خاصة بها.',
    ],
  },
  {
    title: '4. ما يُحفظ في جهازك',
    lines: [
      'نحفظ في متصفحك أو هاتفك: اللغة والمظهر وآخر عمليات البحث وقائمة المقارنة، وعلامة أنك رأيت الإرشادات. ويحفظ الجهاز أيضًا نسخة من البيانات التي فتحتها لتظهر أسرع. لا نستخدم ملفات تتبّع إعلانية.',
    ],
  },
  {
    title: '5. الحماية',
    lines: ['تنتقل بياناتك مشفّرة، وتمنع قواعد الحماية أي شخص من قراءة ما لا يخصه. لا توجد حماية كاملة على الإنترنت، لكننا نراجع حمايتنا باستمرار.'],
  },
  {
    title: '6. مدة الحفظ وحذف الحساب',
    lines: [
      'نحفظ بياناتك ما دام حسابك موجودًا. يمكنك حذف حسابك في أي وقت من «حسابي» ثم «حذف حسابي»، أو من صفحة sictm.net/delete-account.',
      '- يُحذف فورًا: حسابك وبريدك وملفك والمفضلة والإشعارات، واسمك من تقييماتك.',
      '- بعد 90 يومًا: اسمك ورقمك وعنوانك في الطلبات السابقة، وصور الإيصالات، والمحادثات، والبلاغات، ومن حظرتهم، وسجل الأيام والمنتجات التي فتحتها. نحتفظ بها هذه المدة لمتابعة الضمان ومنع الاحتيال. ينفّذ فريق المنصة هذا الحذف، فقد يتأخر أيامًا قليلة.',
      '- يبقى: رقم الطلب والمنتج والسعر والتاريخ بدون اسمك، ورموز تقنية لا يظهر فيها اسمك. وقد تبقى في سجلات الفريق الداخلية ملاحظات لازمة لمنع الاحتيال.',
      'إن كان عندك طلب لم يكتمل، فيجب إكماله أو إلغاؤه قبل الحذف.',
    ],
  },
  {
    title: '7. حقوقك',
    lines: ['يمكنك الاطلاع على بياناتك وتعديلها من «حسابي»، وإيقاف الإشعارات من «الإعدادات»، وحذف حسابك. ويمكنك مراسلتنا لأي طلب آخر يخص بياناتك.'],
  },
  { title: '8. الأطفال', lines: ['الخدمة موجّهة لمن عمرهم 18 سنة فأكثر. إن علمنا بحساب لمن هو أصغر فسنحذفه.'] },
  { title: '9. تغيير السياسة', lines: ['إن غيّرنا السياسة فسننشر النسخة الجديدة هنا مع تاريخها.'] },
];

const en: PolicySection[] = [
  {
    title: '',
    lines: [
      'This policy explains what Sudan ICT Marketplace (sictm.net and the Android app) collects, why, who sees it and when it is deleted.',
      'You can browse without an account. We ask for one only to buy, request a service, message a company or save favorites.',
    ],
  },
  {
    title: '1. What we collect',
    lines: [
      'Name and email | When you make an account, to sign in and so the company knows you',
      'Phone number | If you write it in your profile or on an order, so the seller or technician can reach you',
      'City | When you make an account, to show the companies that serve your city first',
      'Address or map location | When you ask for delivery or a service, to reach you. We read your device location only if you press the location button',
      'Picture of the transfer receipt | When you order, so the company can check the payment',
      'Orders, service requests and reviews | When you use them, to carry out the order and show your review',
      'Conversations and the pictures in them | When you message, for contact between you and the company or technician',
      'Reports | When you send one, to solve the problem',
      'Who you blocked in conversations | When you block someone, to stop messages between you',
      'Profile picture | If you add one, to show it in your account',
      'Company join request | If you register your company, to review the request',
      "Your device's notification address | If you turn notifications on, to send them to you",
      'The days you opened the app or the site, and the products you opened | While using an account, to know how much the service is used and which products are viewed most',
      'Speed measurements of the app and the site | Automatically, to improve performance',
      'We do not collect bank card details. You pay by bank transfer, outside the app, to the company’s account.',
    ],
  },
  {
    title: '2. Who sees your data',
    lines: [
      '- The company you order from: your name, phone, address, order, receipt and your conversation with it, and your conversation with its technician.',
      '- The technician assigned to your order: your name, phone, address and what is needed. Not the receipt.',
      '- The platform team: your account, orders, receipts and reports, to solve problems and prevent fraud. The team cannot open your conversations. It sees only the text of a message in a report made by one of the two sides, and may review the earlier text of a message that was edited or deleted when there is a dispute.',
      '- Every visitor: your review, with your first name and the first letter of your second name only.',
      'We do not sell your data, and we give it to nobody for advertising.',
    ],
  },
  {
    title: '3. Services we rely on',
    lines: [
      '- Google Firebase: sign-in, data storage, notifications, performance measurement, and protection (reCAPTCHA on the site and Play Integrity in the app). If you sign in with Google, we receive your name and email from it.',
      '- Cloudflare: passing notifications on, including the text of a chat message that reaches you as a notification.',
      '- OpenStreetMap: showing maps. It receives your internet address when you open a map.',
      '- GitHub: downloading the app file, if you download it from the site.',
      'The servers of these services may be outside Sudan. Each has its own privacy policy.',
    ],
  },
  {
    title: '4. What is kept on your device',
    lines: [
      'Your browser or phone keeps: language, appearance, recent searches, the comparison list, and a mark that you saw the guide. It also keeps a copy of data you opened so it shows faster. We use no advertising trackers.',
    ],
  },
  {
    title: '5. Protection',
    lines: ['Your data travels encrypted, and security rules stop anyone from reading what is not theirs. No protection on the internet is complete, but we review ours continually.'],
  },
  {
    title: '6. How long we keep it, and deleting your account',
    lines: [
      'We keep your data while your account exists. You can delete your account at any time from "My account", then "Delete my account", or at sictm.net/delete-account.',
      '- At once: your account, email, profile, favorites and notifications, and your name on your reviews.',
      '- After 90 days: your name, phone and address on past orders, receipt pictures, conversations, reports, who you blocked, and the record of the days and products you opened. We keep them this long to follow up on warranty and prevent fraud. The platform team carries this out, so it may take a few days more.',
      '- What stays: the order number, product, price and date without your name, and technical identifiers that do not show your name. Notes needed to prevent fraud may stay in the team’s internal records.',
      'If you have an order that is not finished, it must be finished or cancelled before deleting.',
    ],
  },
  {
    title: '7. Your rights',
    lines: ['You can see and edit your data in "My account", turn notifications off in "Settings", and delete your account. You can write to us with any other request about your data.'],
  },
  { title: '8. Children', lines: ['The service is for people aged 18 and over. If we learn of an account of someone younger, we will delete it.'] },
  { title: '9. Changes', lines: ['If we change this policy, the new version will be published here with its date.'] },
];

export const privacyPolicy = (language: 'ar' | 'en'): PolicySection[] => (language === 'en' ? en : ar);
