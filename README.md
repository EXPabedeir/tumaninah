<div align="center">

<img src="app/assets/icon/app_icon.png" alt="طمأنينة — Tuma'ninah Logo" width="116" height="116" />

# طمأنينة — Tuma’ninah

**تطبيق مفتوح المصدر للقرآن الكريم بالتجويد الملوّن والأذكار الذكية**  
*A calm, luxury, offline-first open-source Flutter app for color-coded Tajweed Mushaf, Listen & Repeat, Smart Auto-Advance Adhkar, and Liquid Glass UX.*

[![Latest Release](https://img.shields.io/github/v/release/EXPabedeir/tumaninah?label=Download%20Latest&color=1F5642&style=for-the-badge)](https://github.com/EXPabedeir/tumaninah/releases/latest)
[![Build Status](https://img.shields.io/github/actions/workflow/status/EXPabedeir/tumaninah/release-apk.yml?label=CI%20Build&style=for-the-badge)](https://github.com/EXPabedeir/tumaninah/actions)
[![License: MIT](https://img.shields.io/badge/License-MIT-C4A46B.svg?style=for-the-badge)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B.svg?logo=flutter&style=for-the-badge)](https://flutter.dev)

<br/>

**`Android APK (Silent Auto-Update)` • `iOS IPA (Sideloadly / AltStore)` • `iPad` • `Web` • `Windows` • `العربية RTL & English LTR`**

[📥 التحميل المباشر](#-التحميل-والتثبيت-download--install) • [📸 لقطات التطبيق](#-لقطات-من-التطبيق-app-screenshots) • [✨ المميزات](#-أبرز-المميزات-key-features) • [🎨 ملف Figma](#-نظام-التصميم-وملف-figma-included-figma-plugin) • [🚀 التطوير المحلي](#-التشغيل-والتطوير-المحلي-getting-started)

</div>

---

## 📸 لقطات من التطبيق (App Screenshots)

### 🌙 الوضع الفاتح والداكن + المصحف بالتجويد الملوّن
<div align="center">
<table>
  <tr>
    <td align="center" width="25%">
      <img src="docs/screenshots/01_home_light.jpg" alt="الشاشة الرئيسية — الوضع الفاتح" width="200" /><br/>
      <sub><b>الرئيسية • الوضع الفاتح</b><br/>متابعة القراءة + الأذكار + وقفة طمأنينة</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/02_home_dark.jpg" alt="الشاشة الرئيسية — الوضع الداكن" width="200" /><br/>
      <sub><b>الرئيسية • الوضع الداكن</b><br/>ألوان زمردية وذهبية مريحة للعين</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/03_mushaf_glass_dock.jpg" alt="المصحف بالتجويد الملوّن" width="200" /><br/>
      <sub><b>المصحف + Liquid Glass Dock</b><br/>تجويد ملوّن كامل Offline بـ 0ms تحميل</sub>
    </td>
    <td align="center" width="25%">
      <img src="docs/screenshots/04_mushaf_orb_mode.jpg" alt="قراءة صافية بزر عائم" width="200" /><br/>
      <sub><b>قراءة صافية • زر عائم</b><br/>ينكمش الشريط بانسيابية لزر زجاجي</sub>
    </td>
  </tr>
</table>
</div>

### 📱 الوضع الأفقي (Landscape Bento & Immersive Reading) + التحديث التلقائي الداخلي
<div align="center">
<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/06_home_landscape_bento.jpg" alt="الهوم في الوضع الأفقي" width="420" /><br/>
      <sub><b>الرئيسية في الوضع الأفقي (2-Column Bento)</b><br/>توزيع ذكي من عمودين بدون أي مساحة مهدرة</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/07_mushaf_landscape_rail.jpg" alt="القائمة الجانبية الزجاجية" width="420" /><br/>
      <sub><b>قائمة تنقّل جانبية زجاجية عائمة</b><br/>تفتح وتقفل بنعومة مع عنوان سورة متمركز 100%</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/08_mushaf_landscape_immersive.jpg" alt="قراءة كاملة في الوضع الأفقي" width="420" /><br/>
      <sub><b>وضع القراءة الكاملة (Immersive Landscape)</b><br/>مساحة قراءة 100% بضغطة واحدة على الصفحة</sub>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/05_in_app_auto_updater.jpg" alt="التحديث التلقائي الداخلي" width="190" /><br/>
      <sub><b>التحديث التلقائي الداخلي (Silent Background Pre-Download)</b><br/>يفحص GitHub كل 4 ساعات ويحمّل الـ APK بصمت بالخلفية لتثبيت فوري ⚡</sub>
    </td>
  </tr>
</table>
</div>

---

## 📥 التحميل والتثبيت (Download & Install)

جميع الإصدارات الجاهزة (Android + iOS) تُبنى وتُنشر تلقائياً عبر GitHub Actions في صفحة **[GitHub Releases](https://github.com/EXPabedeir/tumaninah/releases/latest)**:

### 🤖 أندرويد (Android — مع التحديث التلقائي الصامت)
اختر النسخة الأنسب لجهازك من [آخر إصدار](https://github.com/EXPabedeir/tumaninah/releases/latest):
- **`tumaninah-v*-android-arm64.apk`** *(الأخف ~19 MB — للهواتف الحديثة)*
- **`tumaninah-v*-android-armeabi-v7a.apk`** *(الأخف ~18 MB — للهواتف الأقدم 32-bit)*
- **`tumaninah-v*-android-universal.apk`** *(شاملة لكل الهواتف والمحاكيات `x86_64`)*

**التحديث التلقائي الداخلي:** بعد التثبيت، يتعرّف التطبيق تلقائياً على معالج هاتفك ويحمّل **أصغر نسخة متوافقة بصمت في الخلفية**، ثم يعرض لك زر **«تثبيت التحديث فوراً ⚡»** بدون فتح متصفح.

### 🍎 آيفون وآيباد (iOS — مجاناً عبر Sideloadly أو AltStore)
1. حمّل ملف **`tumaninah-v*-ios-unsigned.ipa`** من [آخر إصدار](https://github.com/EXPabedeir/tumaninah/releases/latest).
2. وصّل الآيفون بالكمبيوتر (Windows أو Mac) وافتح **[Sideloadly](https://sideloadly.io/)** أو **[AltStore](https://altstore.io/)**.
3. اسحب ملف الـ `.ipa`، سجّل بحساب Apple عادي، واضغط **Start** — ثم من الآيفون: `Settings → General → VPN & Device Management` وفعّل **Trust**.

---

## ✨ أبرز المميزات (Key Features)

صُمّم **«طمأنينة»** ليكون تطبيقاً قرآنياً بسيطاً، هادئاً، وفخماً — **بدون تسجيل حساب إجباري** ويعمل **100% بدون إنترنت** لقراءة المصحف والأذكار:

### 📖 المصحف التفاعلي بالتجويد الملوّن (Interactive Tajweed Mushaf)
- **المصحف كاملاً Offline بـ 0ms تحميل:** جميع الـ **114 سورة (6,236 آية)** مدمجة محلياً بوسوم التجويد الدقيقة وأرقام الصفحات (`1–604`) والأجزاء (`1–30`)، مع **خطوط `Amiri` و `Cairo` المدمجة محلياً** داخل التطبيق.
- **تلوين أحكام التجويد:** تلوين تلقائي قابل للتشغيل/الإيقاف لـ **الإدغام، الإخفاء، الإقلاب، القلقلة، المدّ، والحروف الصامتة** بألوان متوافقة مع الوضعين الفاتح والداكن.
- **تفاعل ذكي مع الآيات + تظليل دقيق:** الضغط على أي آية يظلّلها بدقة بدون التداخل مع الآيات المجاورة أو الحركات، ويظهر شريطاً زجاجياً عائمة لاختيار **تشغيل التلاوة** أو **نسخ الآية** بدون تشغيل مفاجئ للصوت.
- **شريط تحكم Liquid Glass (مستوحى من iOS 27):** قائمة سفلية زجاجية تنكمش وتنفتح بحركة انسيابية متصلة إلى زر عائم صغير على الجنب مع شريط قراءة متزامن.
- **تجربة Landscape و Tablet احترافية:** قائمة تنقّل جانبية زجاجية مقفولة افتراضياً في الوضع الأفقي، لوحة رئيسية من عمودين (`Bento Grid`)، و**صفحتين متقابلتين تلقائياً على التابلت والآيباد**.
- **8 قرّاء عالميين + ترديد ذكي:** الحصري (المعلّم والمرتل)، المنشاوي، عبد الباسط، العفاسي، المعيقلي، الدوسري، والغامدي — مع **تكرار افتراضي `0` (تلاوة متواصلة)** وسؤال لمرة واحدة عند أول تشغيل لتحديد تفضيلك، و**تكرار `٣×` تلقائي لوضع الطفل**.
- **فهرس مطوّر:** 3 تبويبات (**السور**، **الأجزاء الـ 30**، **المحفوظات**) + انتقال مباشر برقم الصفحة (`1 – 604`).

### 📿 الأذكار الذكية بالانتقال التلقائي (Smart Auto-Advance Adhkar)
- **شريط باقات عصري + نافذة كل الأذكار (`•••`):** انتقال سلس بين أذكار بعد الصلاة، الصباح، المساء، أذكاري المخصصة، وأذكار البطل، مع إمكانية **كتابة أي ذكر خاص وتحديد أي عدد مستهدف**.
- **العدّاد التلقائي:** بمجرد اكتمال العدد ينتقل العداد **أوتوماتيكياً** للذكر التالي بحركة انزلاق ناعمة واهتزاز لطيف وتنبيه عائم عصري (`TumaToast`).
- **سجل أذكار آخر اليوم:** حفظ تلقائي لعدد تسبيحاتك اليومية وتفصيل كل ذكر، مع **تصميم Split-View على التابلت**.

### 👨‍👩‍👧‍👦 أوضاع استخدام ذكية لكل أفراد الأسرة (Adaptive Personas)
- **وضع الطفل (`Kids Mode`):** شريط «سور البطل السريعة»، خط كبير، ترديد تلقائي `٣×`، نظام **نجوم ونقاط**، و**متجر هدايا بسيط** (شوكولاتة، كيكة، كاندي، لعبة بطل خارق / عروسة) مع **لوحة موافقة وتسليم لولي الأمر**.
- **وضع الشباب والبالغين (`Standard Mode`):** الواجهة المتوازنة الفاخرة بـ Light & Dark Mode.
- **وضع كبار السن (`Seniors Mode`):** خط ضخم عالي التباين (`32px+`)، أزرار كبيرة وواضحة، وتحكم مباشر **`أ- / أ+`**.

### 📱 ويدجت الشاشة الرئيسية (Android Native Widgets & iOS WidgetKit)
- **ويدجت المصحف السريع (`4×2`):** تعرض آخر سورة وصفحة وعداد اليوم وتفتح المصحف مباشرة بلمسة واحدة.
- **ويدجت التسبيح السريع التفاعلي (`4×2`):** تسبّح منها مباشرة من برة التطبيق مع تبديل تلقائي للذكر بعد ٣٣ ومزامنة تلقائية مع سجل اليوم داخل التطبيق.
- **iOS WidgetKit:** جاهزة في [`app/ios/TumaninahWidget/`](app/ios/TumaninahWidget/TumaninahWidget.swift) (Small, Medium, Lock Screen).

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
│   ├── android/                      # Android Native Widgets (Mushaf & Tasbih) + Auto-Updater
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
├── docs/screenshots/            # 8 لقطات حقيقية من التطبيق (Light, Dark, Landscape, Auto-Update)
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
# 1. حدّث رقم الإصدار في app/pubspec.yaml (مثلاً 1.0.8+9)
# 2. ارفع Tag جديد وسيقوم GitHub Actions ببناء ونشر الـ APK والـ IPA تلقائياً:
git tag -a v1.0.8 -m "Release v1.0.8"
git push origin v1.0.8
```

---

## 🙏 شكر ومصادر مفتوحة (Open-Source Credits)
- **نص القرآن الكريم ووسوم التجويد الملوّن:** [AlQuran Cloud API (`quran-tajweed`)](https://alquran.cloud/api) وبيانات التجويد المفتوحة (`cpfair/quran-tajweed`).
- **تلاوات الشيوخ آية بآية:** [EveryAyah.com](https://everyayah.com).
- **الخطوط:** `Amiri` و `Cairo` (مرخّصة تحت SIL Open Font License).

---

## 🤝 المساهمة والترخيص (Contributing & License)
المشروع مفتوح المصدر بالكامل تحت رخصة **[MIT License](LICENSE)** — نرحب بكل المساهمات والأفكار! راجع [`CONTRIBUTING.md`](CONTRIBUTING.md) للبدء.
