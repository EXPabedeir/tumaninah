import 'package:flutter/material.dart';
import '../services/quran_repository.dart';
import '../services/share_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/kids_illustrations.dart';
import '../widgets/tuma_logo.dart';
import '../widgets/tuma_motion.dart';
import 'kids_gift_store_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenMushaf;
  final VoidCallback onOpenAdhkar;
  final void Function(String categoryId)? onOpenAdhkarCategory;
  final VoidCallback? onOpenBookmarks;
  final VoidCallback onOpenSettings;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenMushaf,
    required this.onOpenAdhkar,
    this.onOpenAdhkarCategory,
    this.onOpenBookmarks,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    if (state.persona == PersonaMode.seniors) {
      return _buildSeniorsHome(context);
    }
    if (state.persona == PersonaMode.kids) {
      return _buildKidsHome(context);
    }
    return _buildYouthHome(context);
  }

  Widget _buildYouthHome(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageAyahs = QuranRepository.instance.ayahsForPage(state.lastPage);
    final surahName = pageAyahs.isNotEmpty
        ? (ar ? TajweedParser.cleanArabicTitle(pageAyahs.first.surahNameAr) : pageAyahs.first.surahNameEn)
        : (ar ? 'سورة الفاتحة' : 'Surah Al-Fatiha');
    final juzNum = pageAyahs.isNotEmpty ? pageAyahs.first.juz : 1;
    final progress = (state.totalAdhkarToday / state.dailyAdhkarGoal).clamp(0.0, 1.0);

    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape || MediaQuery.of(context).size.width >= 720;

    final heroCard = TumaFadeSlide(
      delayMs: 50,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: isDark
                ? const [Color(0xFF19352A), Color(0xFF12241D)]
                : const [Color(0xFF1F5642), Color(0xFF143B2D)],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1F5642).withValues(alpha: isDark ? 0.25 : 0.22),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    ar ? 'أكمل القراءة • تجويد ملوّن' : 'Continue Reading • Tajweed',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Color(0xFFE8CFA0)),
                  ),
                ),
                Text(
                  ar
                      ? 'ص ${TajweedParser.toArabicDigits(state.lastPage)} • جزء ${TajweedParser.toArabicDigits(juzNum)}'
                      : 'p. ${state.lastPage} • Juz $juzNum',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFCDE5D9)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              surahName,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white, height: 1.25),
            ),
            const SizedBox(height: 4),
            Text(
              ar ? 'استمع وردّد وراء الشيخ أو اقرأ بوضع الصفحة الكاملة' : 'Listen & repeat with Sheikh or read in full-page mode',
              style: TextStyle(fontSize: 12.5, color: Colors.white.withValues(alpha: 0.78)),
            ),
            const SizedBox(height: 18),
            TumaPressable(
              onTap: onOpenMushaf,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF8F4),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.menu_book_rounded, size: 19, color: Color(0xFF1F5642)),
                    const SizedBox(width: 8),
                    Text(
                      ar ? 'افتح المصحف الآن' : 'Open Mushaf Now',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF1F5642)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final adhkarCard = TumaFadeSlide(
      delayMs: 120,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(11)),
                      child: Icon(Icons.auto_awesome_rounded, size: 18, color: c.accentGold),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ar ? 'أذكارك اليوم' : 'Today’s Adhkar', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold, color: c.textPrimary)),
                        Text(ar ? 'العدّاد ينتقل تلقائياً للذكر التالي' : 'Auto-advances smoothly to next Dhikr', style: TextStyle(fontSize: 11, color: c.textSecondary)),
                      ],
                    ),
                  ],
                ),
                TumaAnimatedCounter(
                  text: ar
                      ? '${TajweedParser.toArabicDigits(state.totalAdhkarToday)} / ${TajweedParser.toArabicDigits(state.dailyAdhkarGoal)}'
                      : '${state.totalAdhkarToday} / ${state.dailyAdhkarGoal}',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (_, val, _) => LinearProgressIndicator(
                  value: val,
                  minHeight: 8,
                  backgroundColor: c.surfaceSubtle,
                  color: c.accentGold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TumaPressable(
              onTap: onOpenAdhkar,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app_rounded, size: 18, color: c.primary),
                    const SizedBox(width: 8),
                    Text(ar ? 'ابدأ التسبيح التلقائي' : 'Start Auto-Counter', style: TextStyle(fontWeight: FontWeight.bold, color: c.primary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );

    final shortcutsGrid = TumaFadeSlide(
      delayMs: 180,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _shortcutCard(
                  c,
                  icon: Icons.wb_sunny_outlined,
                  title: ar ? 'أذكار الصباح' : 'Morning Adhkar',
                  sub: ar ? 'بداية هادئة' : 'Calm start',
                  onTap: () => onOpenAdhkarCategory != null ? onOpenAdhkarCategory!('morning') : onOpenAdhkar(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _shortcutCard(
                  c,
                  icon: Icons.nights_stay_outlined,
                  title: ar ? 'أذكار المساء' : 'Evening Adhkar',
                  sub: ar ? 'سكينة المساء' : 'Evening peace',
                  onTap: () => onOpenAdhkarCategory != null ? onOpenAdhkarCategory!('evening') : onOpenAdhkar(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _shortcutCard(
                  c,
                  icon: Icons.mosque_outlined,
                  title: ar ? 'بعد الصلاة' : 'After Prayer',
                  sub: ar ? 'تسبيح تلقائي' : 'Auto tasbih',
                  onTap: () => onOpenAdhkarCategory != null ? onOpenAdhkarCategory!('after_prayer') : onOpenAdhkar(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _shortcutCard(
                  c,
                  icon: Icons.bookmark_outline_rounded,
                  title: ar ? 'المحفوظات' : 'Bookmarks',
                  sub: ar ? '${TajweedParser.toArabicDigits(state.bookmarkedPages.length)} صفحات' : '${state.bookmarkedPages.length} saved',
                  onTap: () => onOpenBookmarks != null ? onOpenBookmarks!() : onOpenMushaf(),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final ayahCard = TumaFadeSlide(
      delayMs: 240,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.surfaceGold,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Text(
              ar ? '❁  وقفة طمأنينة  ❁' : '❁  Verse of Tranquility  ❁',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.accentGold),
            ),
            const SizedBox(height: 8),
            Text(
              'أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'UthmanicHafs',
                fontSize: 23,
                fontWeight: FontWeight.bold,
                color: c.primary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ar ? 'سورة الرعد • آية ٢٨' : 'Surah Ar-Ra’d • Ayah 28',
              style: TextStyle(fontSize: 11.5, color: c.textSecondary),
            ),
          ],
        ),
      ),
    );

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isLandscape ? 1100 : 720),
          child: ListView(
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsetsDirectional.fromSTEB(
              isLandscape ? 44 : 20,
              isLandscape ? 10 : 14,
              20,
              20,
            ),
            children: [
              // Modern Top Greeting Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar ? 'السلام عليكم' : 'As-salamu alaykum',
                        style: TextStyle(fontSize: isLandscape ? 22 : 25, fontWeight: FontWeight.bold, color: c.textPrimary, height: 1.2),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        ar ? 'يومك مبارك ومليء بالطمأنينة' : 'May your day be filled with tranquility',
                        style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Tooltip(
                        message: ar ? 'مشاركة رابط التحميل' : 'Share Download Link',
                        child: InkWell(
                          onTap: () => ShareService.shareApp(context, isAr: ar),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.borderSubtle),
                            ),
                            child: Icon(Icons.share_rounded, size: 20, color: c.primary),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: const TumaLogo(size: 34),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: isLandscape ? 12 : 18),

              // Landscape / Tablet: Rich 2-Column Bento Dashboard (fills tablet height cleanly!)
              if (isLandscape)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 11,
                      child: Column(
                        children: [
                          heroCard,
                          const SizedBox(height: 12),
                          ayahCard,
                          const SizedBox(height: 12),
                          // Khatmah Progress & Saved Study Annotations Card (fills tablet space purposefully!)
                          TumaFadeSlide(
                            delayMs: 280,
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: c.surface,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ar ? 'تقدّم الختمة الحالية' : 'Khatmah Progress',
                                          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          ar
                                              ? 'صفحة ${TajweedParser.toArabicDigits(state.lastPage)} من ٦٠٤ (${TajweedParser.toArabicDigits(((state.lastPage / 604) * 100).round())}٪)'
                                              : 'Page ${state.lastPage} of 604 (${((state.lastPage / 604) * 100).round()}%)',
                                          style: TextStyle(fontSize: 11.5, color: c.primary, fontWeight: FontWeight.w600),
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(99),
                                          child: LinearProgressIndicator(
                                            value: (state.lastPage / 604).clamp(0.0, 1.0),
                                            minHeight: 7,
                                            backgroundColor: c.surfaceSubtle,
                                            color: c.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  InkWell(
                                    onTap: onOpenMushaf,
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(14)),
                                      child: Column(
                                        children: [
                                          Text(
                                            ar
                                                ? '📌 ${TajweedParser.toArabicDigits(state.ayahNotes.length)} • ✏️ ${TajweedParser.toArabicDigits(state.ayahHighlights.length + state.pageInkStrokes.length)}'
                                                : '📌 ${state.ayahNotes.length} • ✏️ ${state.ayahHighlights.length + state.pageInkStrokes.length}',
                                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.primary),
                                          ),
                                          Text(
                                            ar ? 'ملاحظات وتحديدات' : 'Notes & Ink',
                                            style: TextStyle(fontSize: 10.5, color: c.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 10,
                      child: Column(
                        children: [
                          adhkarCard,
                          const SizedBox(height: 12),
                          shortcutsGrid,
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                heroCard,
                const SizedBox(height: 14),
                adhkarCard,
                const SizedBox(height: 14),
                shortcutsGrid,
                const SizedBox(height: 14),
                ayahCard,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKidsHome(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape || MediaQuery.of(context).size.width >= 720;
    final pageAyahs = QuranRepository.instance.ayahsForPage(state.lastPage);
    final surahName = pageAyahs.isNotEmpty
        ? (ar ? TajweedParser.cleanArabicTitle(pageAyahs.first.surahNameAr) : pageAyahs.first.surahNameEn)
        : (ar ? 'سورة الفاتحة' : 'Surah Al-Fatiha');
    final dailyWirdProgress = (state.totalAdhkarToday / 50).clamp(0.0, 1.0);

    final kidsHeroCard = TumaFadeSlide(
      delayMs: 50,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.surfaceEmerald,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: c.primary.withValues(alpha: 0.45), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                KidsHeroIllustration(isBoy: state.childIsBoy, size: isLandscape ? 84 : 96),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _pill(c, ar ? 'المصحف كاملاً • ترديد ٣×' : 'Full Mushaf • 3× Repeat', c.surface, c.primary),
                      const SizedBox(height: 8),
                      Text(
                        ar ? 'اقرأ وردّد وراء الشيخ' : 'Read & Repeat with Sheikh',
                        style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: c.textPrimary),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        ar
                            ? 'توقفت عند: $surahName (ص ${TajweedParser.toArabicDigits(state.lastPage)})'
                            : 'Continue: $surahName (p. ${state.lastPage})',
                        style: TextStyle(fontSize: 12, color: c.primary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: c.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: onOpenMushaf,
              icon: const Icon(Icons.menu_book_rounded, size: 21),
              label: Text(ar ? 'افتح المصحف واسمع وردّد 🎙' : 'Open Full Mushaf & Repeat 🎙', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );

    final kidsWirdCard = TumaFadeSlide(
      delayMs: 110,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: c.accentGold.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const KidsLanternBadge(size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ar ? 'وردي اليومي والأذكار ✨' : 'My Daily Wird & Adhkar ✨', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: c.textPrimary)),
                      Text(
                        ar
                            ? 'سبّحت اليوم ${TajweedParser.toArabicDigits(state.totalAdhkarToday)} مرة • كل أذكار المسلم مفتوحة لك!'
                            : '${state.totalAdhkarToday} Dhikr today • All Adhkar unlocked!',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: dailyWirdProgress,
                minHeight: 9,
                backgroundColor: c.surfaceSubtle,
                color: c.accentGold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: c.accentGold,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: onOpenAdhkar,
                    child: Text(ar ? 'ابدأ التسبيح 🌟' : 'Start Adhkar 🌟', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      side: BorderSide(color: c.primary.withValues(alpha: 0.45)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    onPressed: onOpenMushaf,
                    child: Text(ar ? 'وردي من القرآن 📖' : 'Quran Wird 📖', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.primary)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );

    final kidsGiftCard = TumaFadeSlide(
      delayMs: 170,
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => KidsGiftStoreScreen(state: state))),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: c.surfaceGold,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: c.accentGold.withValues(alpha: 0.45)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(16)),
                child: const Text('🎁', style: TextStyle(fontSize: 26)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? 'متجر هدايا البطل' : 'Kids Gift Store', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.primary)),
                    Text(
                      ar ? 'بدّل نقاطك بشوكولاتة أو كيكة أو لعبة من ماما وبابا!' : 'Redeem points for chocolate, cake or a toy from parents!',
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: c.primary),
            ],
          ),
        ),
      ),
    );

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isLandscape ? 1100 : 720),
          child: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              isLandscape ? 44 : 20,
              isLandscape ? 10 : 14,
              20,
              20,
            ),
            children: [
              // Playful Greeting + Star Points Pill
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar
                            ? (state.childIsBoy ? 'أهلاً يا بطل! 🌟' : 'أهلاً يا بطلة! 🌟')
                            : 'Hello Champion! 🌟',
                        style: TextStyle(fontSize: isLandscape ? 21 : 24, fontWeight: FontWeight.bold, color: c.primary),
                      ),
                      Text(
                        ar ? 'هيا نجمع النجوم بحفظ القرآن والذكر' : 'Let’s collect stars with Quran & Dhikr',
                        style: TextStyle(fontSize: 12, color: c.textSecondary),
                      ),
                    ],
                  ),
                  _pill(c, ar ? '⭐ ${TajweedParser.toArabicDigits(state.kidsPoints)} نقطة' : '⭐ ${state.kidsPoints} pts', c.surfaceGold, c.accentGold),
                ],
              ),
              SizedBox(height: isLandscape ? 12 : 16),

              if (isLandscape)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: kidsHeroCard),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 10,
                      child: Column(
                        children: [
                          kidsWirdCard,
                          const SizedBox(height: 12),
                          kidsGiftCard,
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                kidsHeroCard,
                const SizedBox(height: 14),
                kidsWirdCard,
                const SizedBox(height: 14),
                kidsGiftCard,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeniorsHome(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;
    final isLandscape = MediaQuery.orientationOf(context) == Orientation.landscape || MediaQuery.of(context).size.width >= 720;
    // Live UI scale driven by the Seniors A- / A+ control so the Home screen itself resizes immediately!
    final uiScale = (state.fontSize / 32.0).clamp(0.78, 1.32);

    final mushafCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.primary, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ar ? '١. المصحف الشريف' : '1. Holy Quran', style: TextStyle(fontSize: 23 * uiScale, fontWeight: FontWeight.bold, color: c.primary)),
          const SizedBox(height: 6),
          Text(ar ? 'صفحة ${TajweedParser.toArabicDigits(state.lastPage)} • بخط كبير وواضح' : 'Page ${state.lastPage} • Extra-large clear text', style: TextStyle(fontSize: 15.5 * uiScale, color: c.textSecondary)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: c.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: onOpenMushaf,
              icon: Icon(Icons.menu_book_rounded, size: 22 * uiScale),
              label: Text(ar ? 'افتح المصحف للقراءة والاستماع' : 'Open Mushaf & Listen', style: TextStyle(fontSize: 17 * uiScale, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );

    final adhkarCard = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surfaceGold,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.accentGold, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ar ? '٢. الأذكار والتسبيح' : '2. Adhkar & Tasbih', style: TextStyle(fontSize: 23 * uiScale, fontWeight: FontWeight.bold, color: c.textPrimary)),
          const SizedBox(height: 6),
          Text(ar ? 'عدّاد كبير ينتقل تلقائياً للذكر التالي' : 'Large counter that auto-advances', style: TextStyle(fontSize: 15.5 * uiScale, color: c.textSecondary)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: c.accentGold,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              onPressed: onOpenAdhkar,
              icon: Icon(Icons.auto_awesome_rounded, size: 22 * uiScale),
              label: Text(ar ? 'ابدأ التسبيح الآن' : 'Start Tasbih Now', style: TextStyle(fontSize: 17 * uiScale, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );

    final fontControlCard = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        children: [
          Text(
            ar ? 'حجم خط التطبيق والمصحف: ${TajweedParser.toArabicDigits(state.fontSize.round())}' : 'App & Mushaf Font Size: ${state.fontSize.round()}',
            style: TextStyle(fontSize: 15.5 * uiScale, fontWeight: FontWeight.bold, color: c.textPrimary),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => state.setFontSize(state.fontSize - 2),
                  child: const Text('أ -', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: c.primary, foregroundColor: c.textOnPrimary, padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => state.setFontSize(state.fontSize + 2),
                  child: const Text('أ +', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final settingsBtn = SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onOpenSettings,
        child: Text(ar ? 'تغيير المظهر (فاتح / داكن) أو اللغة' : 'Change Theme or Language', style: TextStyle(fontSize: 15.5 * uiScale, fontWeight: FontWeight.bold)),
      ),
    );

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isLandscape ? 1100 : 680),
          child: ListView(
            padding: EdgeInsetsDirectional.fromSTEB(
              isLandscape ? 44 : 20,
              isLandscape ? 10 : 16,
              20,
              20,
            ),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: _pill(c, ar ? 'وضع القراءة المريحة • خط ضخم' : 'Seniors Easy-Read Mode', c.surfaceEmerald, c.primary),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          ar ? 'السلام عليكم ورحمة الله' : 'Peace be upon you',
                          style: TextStyle(fontSize: (isLandscape ? 24 : 27) * uiScale, fontWeight: FontWeight.bold, color: c.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: isLandscape ? 12 : 18),

              if (isLandscape)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 11,
                      child: Column(
                        children: [
                          mushafCard,
                          const SizedBox(height: 12),
                          settingsBtn,
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 10,
                      child: Column(
                        children: [
                          adhkarCard,
                          const SizedBox(height: 12),
                          fontControlCard,
                        ],
                      ),
                    ),
                  ],
                )
              else ...[
                mushafCard,
                const SizedBox(height: 16),
                adhkarCard,
                const SizedBox(height: 16),
                fontControlCard,
                const SizedBox(height: 12),
                settingsBtn,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _pill(TumaColors c, String text, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: fg)),
    );
  }

  Widget _shortcutCard(TumaColors c, {required IconData icon, required String title, required String sub, required VoidCallback onTap}) {
    return TumaPressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.surfaceSubtle, borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, size: 18, color: c.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  const SizedBox(height: 2),
                  Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: c.accentGold, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
