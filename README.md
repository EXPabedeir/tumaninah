<div align="center">

# طمأنينة — Tuma’ninah

**تطبيق مفتوح المصدر للقرآن الكريم بالتجويد الملوّن والأذكار الذكية**  
*An open-source, offline-first Flutter app for calm Quran reading with color-coded Tajweed, Listen & Repeat, and Smart Auto-Advance Adhkar.*

[![License: MIT](https://img.shields.io/badge/License-MIT-1F5642.svg)](LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B.svg?logo=flutter)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20iPad%20%7C%20Web%20%7C%20Windows-C4A46B.svg)](#getting-started)
[![RTL & LTR](https://img.shields.io/badge/Languages-العربية%20RTL%20%7C%20English%20LTR-1F5642.svg)](#features)

</div>

---

## ✨ الفكرة والمميزات (Features)

صُمّم **«طمأنينة»** ليكون تطبيقاً قرآنياً بسيطاً، فخماً، ومباشراً — **بدون تسجيل حساب إجباري** ويعمل **100% بدون إنترنت** لقراءة المصحف والأذكار:

### 📖 المصحف التفاعلي بالتجويد الملوّن (Interactive Tajweed Mushaf)
- **المصحف كاملاً Offline:** جميع الـ **114 سورة (6,236 آية)** مدمجة محلياً بوسوم التجويد الدقيقة وأرقام الصفحات (`1–604`) والأجزاء.
- **تلوين أحكام التجويد:** تلوين تلقائي قابل للتشغيل/الإيقاف لـ **الإدغام، الإخفاء، الإقلاب، القلقلة، المدّ، والحروف الصامتة** بألوان متوافقة مع الوضعين الفاتح والداكن.
- **عرضان للقراءة:**
  - **وضع الصفحة الكاملة (Adaptive Full Page):** تدفّق متصل للآيات (`TextAlign.justify`) بحجم خط تكيّفي يملأ الشاشة بتوازن، و**صفحتين متقابلتين تلقائياً على التابلت والآيباد**.
  - **وضع آية بآية (Verse-by-Verse):** مثالي للتركيز والحفظ وتكبير الخط بحرية (`18px – 40px`).
- **الاستماع والترديد وراء الشيخ (Listen & Repeat):** تشغيل صوت الشيخ آية بآية (الحصري المعلّم، المنشاوي، العفاسي) مع **تظليل متزامن للآية** ومهلة بصرية للترديد (`١× / ٣× / ٥×`).
- **تنقل سلس:** تقليب طبيعي من اليمين لليسار (RTL Swipe)، فهرس وبحث فوري في السور، وعلامات مرجعية بلمسة واحدة.

### 📿 الأذكار الذكية بالانتقال التلقائي (Smart Auto-Advance Adhkar)
- **أذكار جاهزة + أذكار مخصصة:** أذكار الصباح، المساء، بعد الصلاة، أذكار الأطفال، مع إمكانية **كتابة أي ذكر خاص وتحديد أي عدد مستهدف**.
- **العدّاد التلقائي:** بمجرد اكتمال العدد المستهدف ينتقل العداد **أوتوماتيكياً** للذكر التالي بحركة انزلاق ناعمة واهتزاز لطيف وتنبيه عائم عصري (`TumaToast`).
- **سجل أذكار آخر اليوم:** حفظ تلقائي لعدد تسبيحاتك وأذكارك اليومية وتفصيل كل ذكر.
- **تصميم Split-View على التابلت:** القائمة وسجل اليوم بجانب دائرة التسبيح الكبيرة.

### 👨‍👩‍👧‍👦 أوضاع استخدام ذكية لكل أفراد الأسرة (Adaptive Personas)
- **وضع الطفل (`Kids Mode`):** شريط «سور البطل السريعة»، خط كبير، ترديد تلقائي `٣×` مع الشيخ المنشاوي، نظام **نجوم ونقاط**، و**متجر هدايا بسيط** (شوكولاتة، كيكة، كاندي، لعبة بطل خارق / عروسة) مع **لوحة موافقة لولي الأمر**.
- **وضع الشباب والبالغين (`Standard Mode`):** الواجهة المتوازنة الفاخرة بـ Light & Dark Mode.
- **وضع كبار السن (`Seniors Mode`):** خط ضخم عالي التباين (`32px+`)، أزرار كبيرة وواضحة، وتحكم مباشر **`أ- / أ+`** على الشاشة الرئيسية.

---

## 🎨 نظام التصميم وملف Figma (Included Figma Plugin!)

يتضمن هذا المستودع **Figma Plugin مفتوح المصدر** في مجلد [`figma-plugin/`](figma-plugin/) يقوم ببناء **45 شاشة كاملة** (موبايل + تابلت iPad • عربي RTL + إنجليزي LTR • Light & Dark) ونظام الألوان والمكونات والشعار المعتمد (**القوس والهالة الهادئة**) داخل Figma بضغطة زر واحدة!

- راجع وثيقة التصميم الكاملة في [`PRODUCT_DESIGN_SPEC.md`](PRODUCT_DESIGN_SPEC.md).

---

## 📂 هيكل المشروع (Repository Structure)

```text
quraan/
├── app/                         # تطبيق Flutter (Android, iOS, iPad, Web, Windows)
│   ├── assets/data/
│   │   └── quran_tajweed.json   # القرآن كاملاً (114 سورة • 6,236 آية بالتجويد الملوّن Offline)
│   ├── lib/
│   │   ├── main.dart            # نقطة البداية والـ 4-Tab Shell
│   │   ├── theme/app_theme.dart # ألوان Light/Dark + خطوط Cairo & El Messiri & Amiri
│   │   ├── state/app_state.dart # إدارة الحالة والحفظ المحلي (SharedPreferences)
│   │   ├── models/              # نماذج القرآن والقراء والأذكار
│   │   ├── services/            # محمّل بيانات المصحف المحلي (QuranRepository)
│   │   ├── utils/               # محلّل وسوم التجويد الملوّن (TajweedParser)
│   │   ├── widgets/             # الشعار Vector ومؤشر التنفّس + TumaMotion + TumaToast
│   │   └── screens/             # Onboarding, Home, Mushaf, Adhkar, Kids Gift Store, Settings
│   └── test/widget_test.dart    # اختبارات الوحدة للتجويد والأوضاع التكيّفية والأذكار
├── figma-plugin/                # Figma Plugin لبناء الـ 45 شاشة ونظام التصميم
├── scripts/
│   └── fetch_quran_tajweed.js   # سكربت تحديث بيانات القرآن بالتجويد الملوّن
├── PRODUCT_DESIGN_SPEC.md       # وثيقة التصميم وتجربة المستخدم الشاملة
├── CONTRIBUTING.md              # دليل المساهمة في المشروع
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
git clone https://github.com/<your-username>/tumaninah.git
cd tumaninah/app

# 2. تثبيت الحزم
flutter pub get

# 3. التشغيل على Chrome أو Windows أو Android
flutter run -d chrome
# أو على موبايل أندرويد متصل عبر USB:
flutter run

# 4. بناء نسخة Android Release APK
flutter build apk --release --target-platform android-arm64
```

### تشغيل الاختبارات والفحص
```bash
cd app
flutter analyze
flutter test
```

---

## 🙏 شكر ومصادر مفتوحة (Open-Source Credits)
- **نص القرآن الكريم ووسوم التجويد الملوّن:** [AlQuran Cloud API (`quran-tajweed`)](https://alquran.cloud/api) وبيانات التجويد المفتوحة (`cpfair/quran-tajweed`).
- **تلاوات الشيوخ آية بآية:** [EveryAyah.com](https://everyayah.com) (الحصري المعلّم، المنشاوي المرتل، العفاسي).
- **الخطوط:** [Google Fonts](https://fonts.google.com) (`Amiri`, `Cairo`, `El Messiri`).

---

## 🤝 المساهمة والترخيص (Contributing & License)
المشروع مفتوح المصدر بالكامل تحت رخصة **[MIT License](LICENSE)** — نرحب بكل المساهمات والأفكار! راجع [`CONTRIBUTING.md`](CONTRIBUTING.md) للبدء.
