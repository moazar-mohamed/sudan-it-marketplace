# رفع التطبيق على Google Play

اسم الحزمة: `net.sictm.app` (لا يمكن تغييره بعد أول رفع).

## الملفات

| الملف | ما فيه |
|---|---|
| `listing.md` | اسم التطبيق والوصف بالعربي والإنجليزي |
| `icon-512.png` | أيقونة المتجر (بدون كلمة vmware) |
| `feature-graphic-1024x500.png` | صورة الغلاف |
| `screenshots/` | ست لقطات من التطبيق (1080×1920) |
| `data-safety.md` | إجابات «أمان البيانات» |
| `content-rating.md` | إجابات تصنيف المحتوى |
| `reviewer-access.md` | حسابات المراجعة والنص المرفق |

## الترتيب

1. **إنشاء مفتاح التوقيع** (أنت، مرة واحدة): في PowerShell من مجلد المشروع:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\create-upload-key.ps1
   ```

   المفتاح يُحفظ في `%USERPROFILE%\sictm-keys`. انسخ الملف وكلمة المرور إلى مكان ثانٍ.
2. **تسجيل بصمة المفتاح** في Firebase وفي قيد مفتاح أندرويد (البصمات في `sictm-upload-fingerprints.txt` بنفس المجلد).
3. **بناء ملف المتجر:**

   ```powershell
   flutter build appbundle --release --dart-define=PUSH_RELAY_URL=https://sudan-it-push.moazermohamed528.workers.dev
   ```

   الناتج: `build\app\outputs\bundle\release\app-release.aab`
4. **رفعه** في Play Console.
5. **بعد أول رفع (مهم):** من **Test and release ← App integrity ← App signing** انسخ بصمتي SHA-1 وSHA-256 لمفتاح قوقل، وأضفهما في Firebase وفي قيد مفتاح أندرويد. بدون هذه الخطوة لا يعمل تسجيل الدخول في النسخة المنزّلة من المتجر.

كل رفع جديد يحتاج رقم إصدار أكبر في `pubspec.yaml`.
