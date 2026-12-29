<div align="center">

<img src="app/assets/icon/app_icon.png" alt="طمأنينة — Tuma'ninah Logo" width="112" height="112" style="border-radius: 26px;" />

# طمأنينة — Tuma’ninah

**تطبيق مفتوح المصدر للقرآن الكريم بالتجويد الملوّن والأذكار الذكية**  
*An open-source, offline-first Flutter app for calm Quran reading with color-coded Tajweed, Listen & Repeat, Smart Auto-Advance Adhkar, and Liquid Glass UX.*

[![Latest Release](https://img.shields.io/github/v/release/EXPabedeir/tumaninah?label=Download%20Latest&color=1F5642&style=for-the-badge)](https://github.com/EXPabedeir/tumaninah/releases/latest)
[![Build Status](https://img.shields.io/github/actions/workflow/status/EXPabedeir/tumaninah/release-apk.yml?label=CI%20Build&style=for-the-badge)](https://github.com/EXPabedeir/tumaninah/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-C4A46B.svg?style=for-the-badge)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B.svg?logo=flutter&style=for-the-badge)](https://flutter.dev)

**`Android APK (Auto-Update)` • `iOS IPA (Sideloadly / AltStore)` • `iPad` • `Web` • `Windows` • `العربية RTL & English LTR`**

</div>

---

## 📸 لقطات من التطبيق (App Screenshots)

<div align="center">
<table>
  <tr>
    <td align="center" width="33%">
      <img src="docs/screenshots/home.jpg" alt="الشاشة الرئيسية" width="230" /><br/>
      <sub><b>الشاشة الرئيسية (Home)</b><br/>بطاقة متابعة القراءة والأذكار اليومية</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/mushaf_fullpage.jpg" alt="المصحف بالتجويد الملوّن" width="230" /><br/>
      <sub><b>المصحف بالتجويد الملوّن + Liquid Glass Dock</b><br/>تظليل ناعم يحفظ التشكيل + شريط صوتي هادئ</sub>
    </td>
    <td align="center" width="33%">
      <img src="docs/screenshots/mushaf_verse_mode.jpg" alt="وضع آية بآية والترديد" width="230" /><br/>
      <sub><b>وضع آية بآية والاستماع والترديد</b><br/>مفتاح ألوان التجويد وتكرار الحفظ</sub>
    </td>
  </tr>
</table>

<img src="docs/screenshots/mushaf_landscape.jpg" alt="وضع القراءة الأفقي Landscape" width="640" /><br/>
<sub><b>وضع القراءة الأفقي (Landscape Mode)</b> — قائمة جانبية زجاجية مقفولة افتراضياً لمساحة قراءة كاملة 100%</sub>
</div>

---

## 📥 التحميل والتثبيت (Download & Install)

جميع الإصدارات الجاهزة (Android + iOS) متاحة مباشرة من صفحة **[GitHub Releases](https://github.com/EXPabedeir/tumaninah/releases/latest)**:

### 🤖 أندرويد (Android — مع التحديث التلقائي الداخلي)
1. حمّل ملف **`tumaninah-v*-android-arm64.apk`** من [آخر إصدار](https://github.com/EXPabedeir/tumaninah/releases/latest) وثبّته على موبايلك.
2. **التحديث التلقائي الداخلي:** بعد التثبيت، أي إصدار جديد ينزل على GitHub هيظهرلك إشعار داخل التطبيق بوجود تحديث جديد، وتقدر تحمّله وتثبّته مباشرة من داخل «طمأنينة» بدون ما تفتح المتصفح!

### 🍎 آيفون وآيباد (iOS — عبر Sideloadly أو AltStore مجاناً)
1. حمّل ملف **`tumaninah-v*-ios-unsigned.ipa`** من [آخر إصدار](https://github.com/EXPabedeir/tumaninah/releases/latest).
2. وصّل الآيفون بالكمبيوتر (Windows أو Mac) وافتح **[Sideloadly](https://sideloadly.io/)** أو **[AltStore](https://altstore.io/)**.
3. اسحب ملف الـ `.ipa`، سجّل بحساب Apple عادي، واضغط **Start** (ثم من الآيفون: `Settings → General → VPN & Device Management` وفعّل Trust).

---

## ✨ أبرز المميزات (Key Features)

صُمّم **«طمأنينة»** ليكون تطبيقاً قرآنياً بسيطاً، هادئاً، وفخماً — **بدون تسجيل حساب إجباري** ويعمل **100% بدون إنترنت** لقراءة المصحف والأذكار:

### 📖 المصحف التفاعلي بالتجويد الملوّن (Interactive Tajweed Mushaf)
- **المصحف كاملاً Offline بـ 0ms تحميل:** جميع الـ **114 سورة (6,236 آية)** مدمجة محلياً بوسوم التجويد الدقيقة وأرقام الصفحات (`1–604`) والأجزاء (`1–30`)، مع **خطوط `Amiri` و `Cairo` مدمجة محلياً** داخل التطبيق لسرعة فورية من أول فتح.
- **تلوين أحكام التجويد:** تلوين تلقائي قابل للتشغيل/الإيقاف لـ **الإدغام، الإخفاء، الإقلاب، القلقلة، المدّ، والحروف الصامتة** بألوان مريحة في الوضعين الفاتح والداكن.
- **تظليل آية ناعم بلا حواف حادة:** تظليل دائري هادئ (`_RoundedAyahHighlightPainter`) يبرز الآية المقروءة بدون التأثير على الحركات والتشكيل.
- **شريط تحكم Liquid Glass (مستوحى من iOS 27):** قائمة سفلية زجاجية عائمة تنكمش وتنفتح بحركة انسيابية متصلة (`AnimatedAlign` + `AnimatedSize`) إلى زر عائم صغير على الجنب مع شريط قراءة متزامن.
- **وضع Landscape مريح:** قائمة تنقّل جانبية زجاجية مقفولة افتراضياً في الوضع الأفقي لتوفير كامل ارتفاع الشاشة للقراءة، و**صفحتين متقابلتين تلقائياً على التابلت والآيباد**.
- **8 قرّاء عالميين + ترديد ذكي:** الحصري (المعلّم والمرتل)، المنشاوي، عبد الباسط، العفاسي، المعيقلي، الدوسري، والغامدي — مع **تكرار افتراضي `0` (تلاوة متواصلة)** وسؤال لمرة واحدة عند أول تشغيل لتحديد التفضيل، و**تكرار `٣×` تلقائي لوضع الطفل**.
- **فهرس مطوّر:** 3 تبويبات (**السور**، **الأجزاء الـ 30**، **المحفوظات**) + انتقال مباشر برقم الصفحة (`1 – 604`).

### 📿 الأذكار الذكية بالانتقال التلقائي (Smart Auto-Advance Adhkar)
- **أذكار جاهزة + أذكار مخصصة:** أذكار الصباح، المساء، بعد الصلاة، وأذكار الأطفال، مع إمكانية **إضافة أي ذكر خاص وتحديد أي عدد مستهدف** أو حذفه.
- **العدّاد التلقائي:** بمجرد اكتمال العدد ينتقل العداد **أوتوماتيكياً** للذكر التالي بحركة انزلاق ناعمة واهتزاز لطيف وتنبيه عائم عصري (`TumaToast`).
- **سجل أذكار آخر اليوم:** حفظ تلقائي لعدد تسبيحاتك اليومية وتفصيل كل ذكر، مع **تصميم Split-View على التابلت**.

### 👨‍👩‍👧‍👦 أوضاع استخدام ذكية لكل أفراد الأسرة (Adaptive Personas)
- **وضع الطفل (`Kids Mode`):** شريط «سور البطل السريعة»، خط كبير، ترديد تلقائي `٣×`، نظام **نجوم ونقاط**، و**متجر هدايا بسيط** (شوكولاتة، كيكة، كاندي، لعبة بطل خارق / عروسة) مع **لوحة موافقة وتسليم لولي الأمر**.
- **وضع الشباب والبالغين (`Standard Mode`):** واجهة متوازنة فاخرة بـ Light & Dark Mode.
- **وضع كبار السن (`Seniors Mode`):** خط ضخم عالي التباين (`32px+`)، أزرار كبيرة وواضحة، وتحكم مباشر **`أ- / أ+`**.

### 📱 ويدجت الشاشة الرئيسية + التحديث التلقائي
- **Android Home Screen Widget:** ويدجت أصلية (Native Kotlin) تعرض آخر صفحة قرأتها وعداد أذكارك اليومي وتتحدث لحظياً مع التطبيق.
- **iOS WidgetKit:** جاهزة في [`app/ios/TumaninahWidget/`](app/ios/TumaninahWidget/TumaninahWidget.swift) (Small, Medium, Lock Screen).
- **In-App Auto-Updater:** فحص تلقائي لإصدارات GitHub وتحميل وتثبيت داخلي للـ APK بمؤشر نسبة مئوية عبر `FileProvider`.

---

## 🎨 نظام التصميم وملف Figma (Included Figma Plugin!)

يتضمن المستودع **Figma Plugin مفتوح المصدر** في مجلد [`figma-plugin/`](figma-plugin/) يقوم ببناء **45 شاشة كاملة** (موبايل + تابلت iPad • عربي RTL + إنجليزي LTR • Light & Dark) ونظام الألوان والمكونات والشعار المعتمد (**القوس والهالة الهادئة**) داخل Figma بضغطة زر واحدة!

- راجع وثيقة التصميم الكاملة في [`PRODUCT_DESIGN_SPEC.md`](PRODUCT_DESIGN_SPEC.md).

---

## 📂 هيكل المشروع (Repository Structure)

```text
tumaninah/
├── .github/workflows/
│   └── release-apk.yml          # CI/CD: بناء ونشر Android APK الموقّع + iOS IPA تلقائياً
├── app/                         # تطبيق Flutter (Android, iOS, iPad, Web, Windows)
│   ├── assets/
│   │   ├── data/quran_tajweed.json   # القرآن كاملاً (114 سورة • 6,236 آية بالتجويد Offline)
│   │   ├── fonts/                    # خطوط Amiri و Cairo المدمجة محلياً (0ms load)
│   │   └── icon/                     # أيقونة «طمأنينة» الرسمية
│   ├── android/                      # Android Native Widget + FileProvider Auto-Updater
│   ├── ios/TumaninahWidget/          # iOS WidgetKit Extension (SwiftUI)
│   ├── lib/
│   │   ├── main.dart                 # 4-Tab Shell + Collapsible Landscape Liquid Glass Rail
│   │   ├── theme/app_theme.dart      # Light/Dark Tokens + 6 Tajweed Colors
│   │   ├── state/app_state.dart      # الحالة والحفظ المحلي ومزامنة الويدجت
│   │   ├── services/                 # QuranRepository, WidgetSyncService, UpdateService
│   │   ├── utils/tajweed_parser.dart # محلّل وسوم التجويد وتنظيف العناوين العربية
│   │   ├── widgets/                  # TumaLogo, TumaMotion, TumaToast, ReciterPicker, UpdateSheet
│   │   └── screens/                  # Onboarding, Home, Mushaf, Adhkar, KidsGiftStore, Settings
│   └── test/widget_test.dart         # اختبارات الوحدة (5/5 passing)
├── docs/screenshots/            # لقطات حقيقية من التطبيق
├── figma-plugin/                # Figma Plugin لبناء الـ 45 شاشة ونظام التصميم
├── scripts/                     # سكربتات جلب بيانات التجويد والخطوط وتوليد الأيقونة
├── PRODUCT_DESIGN_SPEC.md       # وثيقة التصميم وتجربة المستخدم الشاملة
├── CONTRIBUTING.md              # دليل المساهمة
└── LICENSE                      # رخصة MIT المفتوحة
```

---

## 🚀 التشغيل والتطوير المحلي (Getting Started)

### المتطلبات (Prerequisites)
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`3.x` أو أحدث)
- Dart SDK (`3.12+`)

### خطوات التشغيل
```bash
# 1. استنساخ المستودع
git clone https://github.com/EXPabedeir/tumaninah.git
cd tumaninah/app

# 2. تثبيت الحزم
flutter pub get

# 3. التشغيل على موبايل متصل أو Chrome أو Windows
flutter run

# 4. الفحص والاختبارات
flutter analyze
flutter test

# 5. بناء نسخة Android Release APK
flutter build apk --release --target-platform android-arm64
```

### إصدار تحديث جديد تلقائياً (Publishing a New Release)
```bash
# 1. حدّث رقم الإصدار في app/pubspec.yaml (مثلاً 1.0.3+4)
# 2. ارفع Tag جديد وسيقوم GitHub Actions ببناء ونشر الـ APK والـ IPA تلقائياً:
git tag -a v1.0.3 -m "Release v1.0.3"
git push origin v1.0.3
```

---

## 🙏 شكر ومصادر مفتوحة (Open-Source Credits)
- **نص القرآن الكريم ووسوم التجويد الملوّن:** [AlQuran Cloud API (`quran-tajweed`)](https://alquran.cloud/api) وبيانات التجويد المفتوحة (`cpfair/quran-tajweed`).
- **تلاوات الشيوخ آية بآية:** [EveryAyah.com](https://everyayah.com).
- **الخطوط:** `Amiri` و `Cairo` (مرخّصة تحت SIL Open Font License).

---

## 🤝 المساهمة والترخيص (Contributing & License)
المشروع مفتوح المصدر بالكامل تحت رخصة **[MIT License](LICENSE)** — نرحب بكل المساهمات والأفكار! راجع [`CONTRIBUTING.md`](CONTRIBUTING.md) للبدء.
