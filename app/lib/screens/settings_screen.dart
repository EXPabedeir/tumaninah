import 'package:flutter/material.dart';
import '../services/share_service.dart';
import '../services/update_service.dart';
import '../services/widget_sync_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/reciter_picker_sheet.dart';
import '../widgets/tuma_toast.dart';
import '../widgets/update_sheet.dart';

class SettingsScreen extends StatelessWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(ar ? 'الإعدادات' : 'Settings', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: c.textPrimary)),
              const SizedBox(height: 16),

              // Theme Switcher
              _card(
                c,
                title: ar ? 'مظهر التطبيق' : 'Appearance',
                child: SegmentedButton<ThemeMode>(
                  segments: [
                    ButtonSegment(value: ThemeMode.light, label: Text(ar ? 'فاتح' : 'Light')),
                    ButtonSegment(value: ThemeMode.dark, label: Text(ar ? 'داكن' : 'Dark')),
                    ButtonSegment(value: ThemeMode.system, label: Text(ar ? 'تلقائي' : 'Auto')),
                  ],
                  selected: {state.themeMode},
                  onSelectionChanged: (s) => state.setThemeMode(s.first),
                ),
              ),
              const SizedBox(height: 12),

              // Language Switcher
              _card(
                c,
                title: ar ? 'اللغة (عربي / إنجليزي)' : 'App Language',
                child: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'ar', label: Text('العربية (RTL)')),
                    ButtonSegment(value: 'en', label: Text('English (LTR)')),
                  ],
                  selected: {state.languageCode},
                  onSelectionChanged: (s) => state.setLanguage(s.first),
                ),
              ),
              const SizedBox(height: 12),

              // Adaptive Persona Mode Switcher
              _card(
                c,
                title: ar ? 'وضع الاستخدام الذكي (طفل / شباب / كبار السن)' : 'Adaptive UX Mode',
                child: SegmentedButton<PersonaMode>(
                  segments: [
                    ButtonSegment(value: PersonaMode.kids, label: Text(ar ? 'طفل 🌟' : 'Kids')),
                    ButtonSegment(value: PersonaMode.youth, label: Text(ar ? 'شباب' : 'Standard')),
                    ButtonSegment(value: PersonaMode.seniors, label: Text(ar ? 'كبار السن' : 'Seniors')),
                  ],
                  selected: {state.persona},
                  onSelectionChanged: (s) => state.setPersona(s.first),
                ),
              ),
              const SizedBox(height: 12),

              // Mushaf Reading, Font & Tajweed Settings (unified here from Mushaf floating menu!)
              _card(
                c,
                title: ar ? 'إعدادات القراءة والتجويد' : 'Reading & Tajweed Settings',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 6 Font Size Presets + Live Preview
                    Text(
                      ar ? 'حجم خط المصحف' : 'Mushaf Font Size',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        (label: ar ? 'مصحف ١٠٠٪' : 'Mushaf', val: 24.0),
                        (label: ar ? 'صغير' : 'Small', val: 20.0),
                        (label: ar ? 'كبير' : 'Large', val: 28.0),
                        (label: ar ? 'ضخم' : 'XL', val: 34.0),
                        (label: ar ? 'كبير جداً' : '2XL', val: 40.0),
                        (label: ar ? 'عملاق' : '3XL', val: 46.0),
                      ].map((p) {
                        final sel = (state.fontSize - p.val).abs() < 1.5;
                        return InkWell(
                          onTap: () => state.setFontSize(p.val),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 100,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
                            decoration: BoxDecoration(
                              color: sel ? c.primary : c.canvas,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: sel ? c.primary : c.borderSubtle),
                            ),
                            child: Text(
                              p.label,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: sel ? c.textOnPrimary : c.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                      decoration: BoxDecoration(
                        color: c.canvas,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.borderSubtle),
                      ),
                      child: Text(
                        'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: 'UthmanicHafs',
                          fontSize: state.fontSize.clamp(20.0, 34.0),
                          fontWeight: FontWeight.w700,
                          color: c.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Mushaf View Mode
                    Text(
                      ar ? 'طريقة عرض المصحف' : 'Mushaf Display Mode',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<MushafViewMode>(
                      segments: [
                        ButtonSegment(value: MushafViewMode.fullPage, label: Text(ar ? 'صفحة كاملة' : 'Full Page')),
                        ButtonSegment(value: MushafViewMode.verseByVerse, label: Text(ar ? 'آية بآية (للترديد)' : 'Verse by Verse')),
                      ],
                      selected: {state.mushafViewMode},
                      onSelectionChanged: (s) => state.setMushafViewMode(s.first),
                    ),
                    const SizedBox(height: 14),

                    // 3-Mode Tajweed Selector + Color Legend
                    Text(
                      ar ? 'طريقة عرض أحكام التجويد' : 'Tajweed Display Mode',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<TajweedDisplayMode>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(
                          value: TajweedDisplayMode.coloredOnly,
                          label: Text(ar ? 'ملوّن فقط' : 'Colored', style: const TextStyle(fontSize: 11.5)),
                        ),
                        ButtonSegment(
                          value: TajweedDisplayMode.textOnly,
                          label: Text(ar ? 'مكتوب فقط' : 'Text Only', style: const TextStyle(fontSize: 11.5)),
                        ),
                        ButtonSegment(
                          value: TajweedDisplayMode.coloredAndText,
                          label: Text(ar ? 'ملوّن ومكتوب' : 'Both', style: const TextStyle(fontSize: 11.5)),
                        ),
                      ],
                      selected: {state.tajweedMode},
                      onSelectionChanged: (s) => state.setTajweedMode(s.first),
                    ),
                    if (state.tajweedMode != TajweedDisplayMode.textOnly) ...[
                      const SizedBox(height: 10),
                      _tajweedLegendRow(c, ar),
                    ],
                    const SizedBox(height: 10),
                    Divider(height: 1, color: c.borderSubtle),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ar ? 'إطار مزخرف لصفحات المصحف' : 'Ornate Page Border'),
                      subtitle: Text(
                        ar ? 'إطار إسلامي مزخرف حول الصفحات (إيقافه يوسّع عرض النص)' : 'Islamic border around pages (turn off for max width)',
                        style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                      ),
                      value: state.showOrnateBorder,
                      activeThumbColor: c.primary,
                      onChanged: (v) => state.setShowOrnateBorder(v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ar ? 'تذكرة المتشابهات' : 'Similar Ayahs (Mutashabihat)'),
                      subtitle: Text(
                        ar ? 'إشارة لطيفة عند الآيات متشابهة البداية مع موضع الاختلاف' : 'Subtle badge on similar openings with point of difference',
                        style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                      ),
                      value: state.showMutashabihat,
                      activeThumbColor: c.primary,
                      onChanged: (v) => state.setShowMutashabihat(v),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ar ? 'إظهار الملاحظات اللاصقة' : 'Show Sticky Notes'),
                      subtitle: Text(
                        ar ? 'إظهار علامة 📌 فوق الآيات التي سجّلت عليها ملاحظات' : 'Show 📌 markers on ayahs with saved personal notes',
                        style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                      ),
                      value: state.showNotes,
                      activeThumbColor: c.primary,
                      onChanged: (v) => state.setShowNotes(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Reciter, Repeat Count, Playback Speed & Adhkar Auto-Advance
              _card(
                c,
                title: ar ? 'القارئ والتكرار وسرعة التلاوة' : 'Reciter, Repeat & Playback Speed',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReciterSelectorTile(state: state),
                    const SizedBox(height: 12),
                    Text(
                      ar ? 'تكرار الآية' : 'Ayah Repeat',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [0, 1, 3, 5].map((cnt) {
                        final sel = state.repeatCount == cnt;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: InkWell(
                              onTap: () => state.setRepeatCount(cnt),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: sel ? c.surfaceGold : c.canvas,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: sel ? c.accentGold : c.borderSubtle, width: sel ? 1.5 : 1),
                                ),
                                child: Text(
                                  cnt == 0 ? (ar ? 'بدون' : 'Off') : (ar ? '${TajweedParser.toArabicDigits(cnt)}×' : '$cnt×'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: sel ? c.primary : c.textSecondary),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      ar ? 'سرعة التلاوة (تبطيء للحفظ)' : 'Recitation Speed (Slow-Down)',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [0.25, 0.50, 0.75, 1.0].map((spd) {
                        final sel = (state.playbackSpeed - spd).abs() < 0.01;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: InkWell(
                              onTap: () => state.setPlaybackSpeed(spd),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 9),
                                decoration: BoxDecoration(
                                  color: sel ? c.primary : c.canvas,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: sel ? c.primary : c.borderSubtle),
                                ),
                                child: Text(
                                  spd == 1.0 ? (ar ? '١× (عادي)' : '1.0×') : '$spd×',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: sel ? c.textOnPrimary : c.textSecondary),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ar ? 'الانتقال التلقائي في عدّاد الأذكار' : 'Auto-Advance Adhkar Counter'),
                      value: state.autoAdvance,
                      activeThumbColor: c.primary,
                      onChanged: (v) => state.setAutoAdvance(v),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Home Screen Widgets (1-Tap Pin on Android / Xiaomi MIUI)
              _card(
                c,
                title: ar ? 'ويدجت الشاشة الرئيسية (أندرويد)' : 'Home Screen Widgets (Android)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ar
                          ? 'أضف ويدجت المصحف أو عدّاد التسبيح التفاعلي مباشرة لشاشتك الرئيسية بلمسة واحدة:'
                          : 'Pin the Quick Mushaf or Interactive Tasbih widget right to your Home Screen:',
                      style: TextStyle(fontSize: 12, color: c.textSecondary, height: 1.45),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                              side: BorderSide(color: c.primary.withValues(alpha: 0.4)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () async {
                              final ok = await WidgetSyncService.pinWidget('mushaf');
                              if (!context.mounted) return;
                              TumaToast.show(
                                context,
                                ok
                                    ? (ar ? 'اختر "إضافة" لتثبيت ويدجت المصحف ✓' : 'Tap Add to pin Mushaf widget ✓')
                                    : (ar ? 'افتح أدوات الشاشة ← أدوات Android ← طمأنينة' : 'Open Home Widgets → Android Widgets → Tuma’ninah'),
                                icon: Icons.menu_book_rounded,
                              );
                            },
                            icon: Icon(Icons.menu_book_rounded, size: 17, color: c.primary),
                            label: Text(ar ? 'ويدجت المصحف' : 'Mushaf Widget', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.primary)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 10),
                              side: BorderSide(color: c.accentGold.withValues(alpha: 0.55)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () async {
                              final ok = await WidgetSyncService.pinWidget('tasbih');
                              if (!context.mounted) return;
                              TumaToast.show(
                                context,
                                ok
                                    ? (ar ? 'اختر "إضافة" لتثبيت ويدجت التسبيح ✓' : 'Tap Add to pin Tasbih widget ✓')
                                    : (ar ? 'افتح أدوات الشاشة ← أدوات Android ← طمأنينة' : 'Open Home Widgets → Android Widgets → Tuma’ninah'),
                                icon: Icons.auto_awesome_rounded,
                              );
                            },
                            icon: Icon(Icons.auto_awesome_rounded, size: 17, color: c.accentGold),
                            label: Text(ar ? 'ويدجت التسبيح' : 'Tasbih Widget', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.accentGold)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: c.textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      ),
                      onPressed: () => WidgetSyncService.openWidgetPermissions(),
                      icon: const Icon(Icons.security_rounded, size: 15),
                      label: Text(
                        ar ? 'لم تظهر في شاومي؟ فعّل "اختصارات الشاشة الرئيسية" من هنا' : 'Not appearing on Xiaomi? Enable Home Screen Shortcuts',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Share App Download Link (GitHub Releases)
              _card(
                c,
                title: ar ? 'شارك التطبيق (صدقة جارية)' : 'Share App (Download Link)',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ar
                          ? 'الدالّ على الخير كفاعله — شارك رابط تحميل أحدث نسخة من «طمأنينة» مباشرة مع أهلك وأصدقائك:'
                          : 'Share the direct GitHub download link for the latest version of Tuma’ninah with family and friends:',
                      style: TextStyle(fontSize: 12.5, color: c.textSecondary, height: 1.45),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: c.surfaceSubtle,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.borderSubtle),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.link_rounded, size: 16, color: c.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ShareService.downloadUrl,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textDirection: TextDirection.ltr,
                              style: TextStyle(fontSize: 11.5, color: c.textSecondary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.primary,
                              foregroundColor: c.textOnPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => ShareService.shareApp(context, isAr: ar),
                            icon: const Icon(Icons.share_rounded, size: 17),
                            label: Text(
                              ar ? 'مشاركة رابط التحميل' : 'Share Download Link',
                              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                              side: BorderSide(color: c.primary.withValues(alpha: 0.4)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: () => ShareService.copyDownloadLink(context, isAr: ar),
                            icon: Icon(Icons.copy_rounded, size: 16, color: c.primary),
                            label: Text(
                              ar ? 'نسخ الرابط' : 'Copy Link',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.primary),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Quran Text Verification, Reciters Attribution & Open-Source Rights
              _card(
                c,
                title: ar ? 'المصادر ومراجعة الآيات وحقوق الملكية' : 'Sources, Verification & Attribution',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _sourceRow(
                      c,
                      icon: Icons.verified_rounded,
                      title: ar ? 'النص القرآني وأحكام التجويد' : 'Quran Text & Tajweed Rules',
                      body: ar
                          ? 'نص القرآن الكريم برواية حفص عن عاصم بالرسم العثماني مأخوذ من مشروع AlQuran Cloud (quran-tajweed) و Tanzil.net ومشروع التجويد المفتوح cpfair/quran-tajweed — مُراجع آلياً باكتمال ١١٤ سورة و ٦٬٢٣٦ آية و ٦٠٤ صفحة.'
                          : 'Uthmani Hafs Quran text with Tajweed markup sourced from AlQuran Cloud (quran-tajweed), Tanzil.net, and cpfair/quran-tajweed — verified complete across all 114 Surahs, 6,236 Ayahs, and 604 pages.',
                    ),
                    const SizedBox(height: 12),
                    _sourceRow(
                      c,
                      icon: Icons.record_voice_over_rounded,
                      title: ar ? 'تلاوات القراء وحقوق الملكية' : 'Audio Recitations & Rights',
                      body: ar
                          ? 'تُبث التلاوات الصوتية آية بآية من المشروع الإسلامي المفتوح EveryAyah.com (الحصري، المنشاوي، عبد الباسط، العفاسي، المعيقلي، الدوسري، الغامدي). جميع حقوق التلاوات محفوظة لأصحابها ومصادرها الأصلية.'
                          : 'Verse-by-verse audio recitations are streamed from the open EveryAyah.com project (Al-Husary, Al-Minshawi, Abdul Basit, Alafasy, Al-Muaiqly, Al-Dosari, Al-Ghamdi). All rights remain with the original reciters and publishers.',
                    ),
                    const SizedBox(height: 12),
                    _sourceRow(
                      c,
                      icon: Icons.code_rounded,
                      title: ar ? 'الخطوط والترخيص المفتوح' : 'Fonts & Open-Source License',
                      body: ar
                          ? 'خط مصحف الحرم المكي والمدينة (KFGQPC Uthmanic Script HAFS v20) من مجمع الملك فهد لطباعة المصحف الشريف، مع خط Cairo بترخيص SIL OFL. تطبيق «طمأنينة» مفتوح المصدر برخصة MIT (github.com/EXPabedeir/tumaninah).'
                          : 'Official King Fahd Complex Uthmanic Hafs v20 font (KFGQPC) & Cairo font (SIL OFL). Tuma’ninah is 100% open-source under the MIT License (github.com/EXPabedeir/tumaninah).',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: () async {
                  TumaToast.show(context, ar ? 'جاري التحقق من وجود تحديث...' : 'Checking for updates...', icon: Icons.sync_rounded);
                  final info = await UpdateService.checkForUpdate();
                  if (!context.mounted) return;
                  if (info != null) {
                    showUpdateAvailableSheet(context, info, isAr: ar);
                  } else {
                    TumaToast.show(context, ar ? 'أنت على أحدث إصدار بالفعل ✓' : 'You are on the latest version ✓', icon: Icons.check_circle_rounded);
                  }
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surfaceSubtle,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(ar ? 'طمأنينة • الإصدار ١.٧.٠' : 'Tuma’ninah v1.7.0', style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                          Text(ar ? 'المصحف والأذكار Offline ✓' : '100% Offline Ready ✓', style: TextStyle(fontSize: 11.5, color: c.success, fontWeight: FontWeight.w600)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(999)),
                        child: Text(ar ? 'تحقق من التحديثات' : 'Check Updates', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.primary)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tajweedLegendRow(TumaColors c, bool ar) {
    final items = [
      (ar ? 'إدغام' : 'Idgham', c.tajweedIdgham),
      (ar ? 'إخفاء' : 'Ikhfa', c.tajweedIkhfa),
      (ar ? 'إقلاب' : 'Iqlab', c.tajweedIqlab),
      (ar ? 'قلقلة' : 'Qalqalah', c.tajweedQalqalah),
      (ar ? 'مدّ' : 'Madd', c.tajweedMadd),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: c.surfaceSubtle, borderRadius: BorderRadius.circular(12)),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 6,
        children: items
            .map((e) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: e.$2, shape: BoxShape.circle)),
                    const SizedBox(width: 4),
                    Text(e.$1, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: e.$2)),
                  ],
                ))
            .toList(),
      ),
    );
  }

  Widget _sourceRow(TumaColors c, {required IconData icon, required String title, required String body}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, size: 18, color: c.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textPrimary)),
              const SizedBox(height: 2),
              Text(body, style: TextStyle(fontSize: 11.5, color: c.textSecondary, height: 1.5)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card(TumaColors c, {required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
