# استبيان «أمان البيانات» (Data safety)

**Play Console ← Policy and programs ← App content ← Data safety**

الإجابات مبنية على سياسة الخصوصية المنشورة (sictm.net/privacy). إن تغيّر ما يجمعه التطبيق، تتغير الإجابات والسياسة معًا.

## الأسئلة العامة

| السؤال | الإجابة |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** |
| Is all of the user data collected encrypted in transit? | **Yes** |
| Which methods of account creation does your app support? | **Username and password** و **OAuth** (Google) |
| Delete account URL | `https://sictm.net/delete-account` |
| Can users request that some or all of their data is deleted without deleting the account? | **No** |

## المشاركة (Shared)

اختر **لا شيء مُشارَك** لكل الأنواع. السبب حسب تعريف قوقل:
- إرسال بياناتك إلى الشركة التي تطلب منها هو فعل يقوم به المستخدم نفسه ويتوقعه.
- Firebase وCloudflare مزوّدو خدمة يعملون لحسابنا.

## البيانات المجموعة (Collected)

في كل الأنواع: **Processed ephemerally = No**.

| النوع في الاستبيان | ما هو عندنا | إجباري أم اختياري | الأغراض |
|---|---|---|---|
| Personal info → Name | الاسم | Required | App functionality, Account management |
| Personal info → Email address | البريد | Required | App functionality, Account management |
| Personal info → User IDs | رقم الحساب | Required | App functionality, Account management |
| Personal info → Phone number | الهاتف | Optional | App functionality |
| Personal info → Address | عنوان التوصيل أو الخدمة، والمدينة | Optional | App functionality |
| Financial info → Purchase history | الطلبات وطلبات الخدمة | Optional | App functionality, Fraud prevention |
| Financial info → Other financial info | صورة إيصال التحويل | Optional | App functionality, Fraud prevention |
| Location → Approximate location | الموقع على الخريطة | Optional | App functionality |
| Location → Precise location | عند ضغط زر «موقعي» فقط | Optional | App functionality |
| Messages → Other in-app messages | المحادثات | Optional | App functionality, Fraud prevention |
| Photos and videos → Photos | صور المحادثة والإيصال والملف الشخصي | Optional | App functionality |
| App activity → App interactions | أيام فتح التطبيق والمنتجات المفتوحة | Required | Analytics |
| App activity → Other user-generated content | التقييمات والبلاغات | Optional | App functionality |
| App info and performance → Diagnostics | قياس السرعة | Required | Analytics |
| Device or other IDs → Device or other IDs | رمز الإشعارات ومعرّف التثبيت | Required | App functionality |

لا نجمع: أرقام البطاقات أو الحسابات البنكية للعميل، ولا جهات الاتصال، ولا الملفات، ولا الصوت، ولا سجل التصفح.

## أسئلة أخرى في صفحة App content

| القسم | الإجابة |
|---|---|
| Ads | **No, my app does not contain ads** |
| Target audience and content | **18 and over** فقط |
| Government apps | No |
| Financial features | My app doesn't provide any financial features |
| Health | My app does not have any health features |
| Advertising ID | **No** |
