# Atheer Radio (أثير) — Handoff Guide

## 1. المشروع ده بيعمل إيه؟
تطبيق أندرويد مبني بـ **Flutter** يجمع بين:
- **راديو مباشر**: محطات مصرية وعربية شهيرة (قرآن كريم، أخبار، موسيقى، رياضة) مع جلب مباشر لآلاف الإذاعات من **Radio Browser API** وتصفية حسب الدولة والتصنيف.
- **قنوات تلفزيونية مفتوحة (HLS / M3U8)**: بث مباشر بوضع ملء الشاشة العرضي، كتم الصوت، إعادة المحاولة، والتنقل السريع بين القنوات.
- **بودكاستات عربية وعالمية**: بحث مباشر عبر **iTunes Search API**، قراءة قوائم **RSS**، متابعة البرامج، تتبّع تقدّم الحلقات والإكمال، وتحميل الحلقات للاستماع بدون إنترنت (أوفلاين).
- **إضافة محتوى يدوي**: إضافة إذاعات راديو، قنوات تلفزيون، استيراد قوائم **M3U / IPTV** (من رابط أو نص مباشر)، وإضافة بودكاست عبر **RSS**.
- **واجهة ثنائية اللغة**: عربي (**RTL**) وإنجليزي (**LTR**) مع تبديل فوري من التطبيق، وثيم داكن افتراضي (استوديو بث) + ثيم فاتح، مع خط `Cairo`.
- **تشغيل بالخلفية**: تحكم من الإشعارات وشاشة القفل وأزرار البلوتوث عبر `audio_service`.

---

## 2. إزاي تشغّل المشروع؟

### المتطلبات
- **Flutter** `3.50.0` أو أحدث (أو متوافق مع `Dart 3.14.0` — تم البناء عليه بنجاح).
- **Android SDK** (مع Build-Tools `36` وNDK `r28c` وCMake `3.22.1` — Gradle يحملهم تلقائياً عند الحاجة).
- **Java 17**.

### خطوات التشغيل
```bash
cd atheer_radio
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter run
```

### بناء ملف APK
```bash
# نسخة شاملة (كل المعماريات)
flutter build apk --release

# أو نسخ مقسّمة أصغر حجماً (الأفضل للتوزيع)
flutter build apk --release --split-per-abi
```
المخرجات تكون داخل:
`build/app/outputs/flutter-apk/`

> **ملاحظة:** لا يوجد أي ملف `.env` أو API Keys مطلوبة لتشغيل التطبيق؛ كل الواجهات الخارجية المستخدمة عامة ومجانية (Radio Browser API، iTunes Search API، روابط RSS/HLS).

---

## 3. إيه اللي خلص (مكتمل وتم التحقق منه)

### البنية الأساسية
- `lib/main.dart`: نقطة الدخول، تهيئة `StorageService` و`AudioService` (مع fallback آمن)، وتفعيل `RTL/LTR` الديناميكي.
- `lib/core/app_theme.dart`: ثيم داكن وفاتح باستخدام `GoogleFonts.cairo().fontFamily`.
- `lib/core/l10n.dart`: قاموس ترجمة عربي/إنجليزي بدون codegen يغطي كل الشاشات والتصنيفات والدول.
- `lib/models/media_models.dart`: نماذج البيانات (`RadioStation`, `TvChannel`, `PodcastShow`, `PodcastEpisode`, `RecentItem`, `DownloadedEpisode`).
- `lib/data/seed_data.dart`: بيانات ابتدائية منتقاة للإذاعات المصرية والعربية، القنوات التلفزيونية، والبودكاستات.

### الخدمات وإدارة الحالة
- `lib/services/storage_service.dart`: تخزين محلي عبر `SharedPreferences` (اللغة، الثيم، المفضلة، المضاف يدوياً، السجل، تقدّم الحلقات، التنزيلات) + **تصدير/استعادة JSON**.
- `lib/services/api_service.dart`: Radio Browser API مع سيرفرات بديلة، iTunes Search API، محلّل XML/RSS للبودكاست، ومحلّل قوائم M3U/IPTV.
- `lib/services/background_audio_handler.dart`: تكامل `just_audio` مع `audio_service` للإشعارات وشاشة القفل وأزرار الوسائط.
- `lib/services/audio_controller.dart`: مشغّل موحّد للراديو والبودكاست (تشغيل/إيقاف، تقديم/ترجيع، سرعة `0.75x–2.0x`، مؤقت نوم، دعم تشغيل ملفات أوفلاين).
- `lib/services/download_service.dart`: تحميل حلقات البودكاست محلياً مع نسبة التقدّم، معرفة الحجم، والحذف.
- `lib/providers/app_provider.dart`: `ChangeNotifier` مركزي يربط الصوت والتنزيلات والتخزين بالواجهة.

### الشاشات والويدجتس
- `lib/screens/home_shell.dart` + `lib/widgets/mini_player.dart` + `lib/widgets/equalizer_bars.dart` + `lib/widgets/media_artwork.dart`.
- `lib/screens/home_screen.dart`: الرئيسية مع زر البحث الشامل وزر تبديل اللغة وبانر ترحيبي والمفضلة وأقسام الراديو/التلفزيون/البودكاست.
- `lib/screens/radio_screen.dart`: تبويب المميزة + الدليل العالمي مع بحث وتصفية حسب التصنيف والدولة.
- `lib/screens/tv_screen.dart` + `lib/screens/tv_player_screen.dart`: شبكة القنوات ومشغّل HLS بوضع ملء الشاشة العرضي.
- `lib/screens/podcasts_screen.dart` + `lib/screens/podcast_detail_screen.dart`: بحث البودكاست، المتابعة، قائمة الحلقات، والتحميل أوفلاين.
- `lib/screens/library_screen.dart`: المفضلة، التنزيلات أوفلاين، السجل، النسخ الاحتياطي/الاستعادة JSON، والإعدادات.
- `lib/screens/global_search_screen.dart`: بحث موحّد عبر كل الإذاعات والقنوات والبودكاست.
- `lib/screens/full_player_sheet.dart`: المشغّل الكامل مع مؤقت النوم، معادل بصري، شريط التقدّم، والتحكم بالسرعة.
- `lib/widgets/add_media_sheet.dart`: نافذة من 4 تبويبات لإضافة راديو، قناة تلفزيون، استيراد M3U، أو بودكاست RSS.

### إعدادات الأندرويد والتحقق
- `android/app/src/main/AndroidManifest.xml`: صلاحيات الإنترنت والتشغيل بالخلفية، `usesCleartextTraffic="true"` لدعم روابط `http://`، `supportsRtl="true"`، وتسجيل `AudioService` و`MediaButtonReceiver`.
- `android/app/src/main/kotlin/com/atheer/radio/atheer_radio/MainActivity.kt`: يرث من `AudioServiceActivity`.
- أيقونة تطبيق تكيفية مخصصة (`android/app/src/main/res/drawable/ic_launcher_*.xml` و`mipmap-anydpi-v26/ic_launcher.xml`).
- `flutter analyze --no-fatal-infos`: **0 أخطاء، 0 تحذيرات**.
- `flutter test`: **`3/3` اختبارات ناجحة** (محلّل M3U، تبديل اللغة، وتسلسل `DownloadedEpisode`).
- تم بناء نسخ APK بنجاح:
  - `app-release.apk` (`57.2 MB` — شاملة)
  - `app-arm64-v8a-release.apk` (`20.4 MB`)
  - `app-armeabi-v7a-release.apk` (`18.2 MB`)
  - `app-x86_64-release.apk` (`21.7 MB`)

---

## 4. إيه اللي لسه ناقص / مقترح للتطوير
- **توقيع الإصدار (Release Signing)**: حالياً `buildTypes.release` في `android/app/build.gradle.kts` يوقّع بمفتاح `debug` افتراضي. للنشر على Google Play يلزم إعداد `keystore` حقيقي و`key.properties`.
- **اختبار فعلي على جهاز أندرويد حقيقي**: التحقق من استقرار كل روابط البث في `seed_data.dart` (بعض الإذاعات/القنوات الخارجية قد تتغير روابطها أو تفرض قيود جغرافية مع الوقت) والتحقق من إشعار شاشة القفل على إصدارات أندرويد المختلفة.
- **ملاحظات `package:flutter/material.dart` في Flutter 3.50**: توجد رسائل `info` فقط تشير إلى الترقية مستقبلاً إلى `package:material_ui/material_ui.dart` (لا تمنع البناء حالياً).
- **مميزات إضافية مقترحة**:
  - معادل صوت فعلي (Equalizer / Bass Boost).
  - منبّه لتشغيل إذاعة محددة في وقت معين.
  - تسجيل البث المباشر للراديو وحفظه محلياً.
  - وضع الصورة داخل الصورة (PiP) لقنوات التلفزيون.
  - شاشة Splash مخصصة بشعار أثير.
  - تحسين أيقونة `ic_launcher` لإصدارات أندرويد الأقدم من API 26 (حالياً الـ Adaptive Icon مخصّص لـ API 26+).
  - إمكانية مشاركة ملف النسخة الاحتياطية JSON مباشرة عبر `share_plus` بدلاً من النسخ للحافظة فقط.
  - دعم iOS (حالياً المشروع مهيّأ لـ Android فقط).

---

## 5. قرارات تقنية ومعمارية مهمة
1. **اختيار Flutter بدلاً من Native Android**: لتسريع التطوير مع دعم ممتاز للصوت المباشر (`just_audio`) والفيديو HLS (`video_player`) وسهولة التوسع لاحقاً لـ iOS.
2. **إدارة الحالة عبر `Provider` + `ChangeNotifier`**: بسيطة وخفيفة ومناسبة لحجم التطبيق، مع تمرير إشعارات `AudioController` و`DownloadService` داخل `AppProvider` لضمان تحديث الـ MiniPlayer والـ FullPlayer لحظياً.
3. **ترجمة يدوية (`AppStrings` في `lib/core/l10n.dart`)**: بدون تعقيد `arb`/`gen-l10n` لتسهيل التعديل السريع ودعم التبديل الفوري بين RTL وLTR.
4. **استخدام `GoogleFonts.cairo().fontFamily`**: تم تطبيقه على `base.textTheme.apply(fontFamily: ...)` بدلاً من `GoogleFonts.cairoTextTheme(...)` لتجنّب تعارض نوع `TextTheme` بين `google_fonts: 9.0.0` و`Flutter 3.50`.
5. **تفعيل `usesCleartextTraffic="true"`**: قرار مقصود لأن كثيراً من روابط الراديو وIPTV الحقيقية ما زالت تستخدم `http://` وليس `https://`.
6. **توفير نسخ APK مقسّمة (`--split-per-abi`)**: لتقليص الحجم من `57.2 MB` إلى نحو `20.4 MB` لمعظم الهواتف الحديثة (`arm64-v8a`).
7. **تهيئة `AudioService` مع `try/catch` fallback**: حتى لا يتعطل فتح التطبيق على أي بيئة أو جهاز لا تكتمل فيه تهيئة الخدمة الخلفية.
8. **عدم تعديل ملفات المشروع لإصلاح Rate Limit من Maven Central**: أثناء البناء السحابي واجه `repo.maven.apache.org` خطأ `HTTP 429`، وتم تجاوزه عبر سكربت Gradle init خارجي على الجهاز دون تلويث `settings.gradle.kts` الخاص بالمشروع.
