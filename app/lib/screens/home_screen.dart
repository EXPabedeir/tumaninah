import 'package:flutter/material.dart';
import '../services/quran_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/tuma_logo.dart';
import '../widgets/tuma_motion.dart';
import 'kids_gift_store_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenMushaf;
  final VoidCallback onOpenAdhkar;
  final VoidCallback onOpenSettings;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenMushaf,
    required this.onOpenAdhkar,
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
    final pageAyahs = QuranRepository.instance.ayahsForPage(state.lastPage);
    final surahName = pageAyahs.isNotEmpty
        ? (ar ? pageAyahs.first.surahNameAr : pageAyahs.first.surahNameEn)
        : (ar ? 'سورة الملك' : 'Surah Al-Mulk');
    final progress = (state.totalAdhkarToday / state.dailyAdhkarGoal).clamp(0.0, 1.0);

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar ? 'السلام عليكم' : 'As-salamu alaykum',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: c.textPrimary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ar ? 'طمأنينة • المصحف والأذكار اليومية' : 'Tuma’ninah • Mushaf & Daily Adhkar',
                        style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                      ),
                    ],
                  ),
                  const TumaLogo(size: 40),
                ],
              ),
              const SizedBox(height: 18),
              // Pillar 1: Continue Reading Mushaf (Luxury Elevated Card + Staggered Entrance)
              TumaFadeSlide(
                delayMs: 60,
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: c.borderSubtle),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.05),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _pill(c, ar ? 'المصحف الشريف • تجويد ملوّن' : 'Mushaf • Color Tajweed', c.surfaceEmerald, c.primary),
                          Text(
                            ar ? 'ص ${TajweedParser.toArabicDigits(state.lastPage)}' : 'p. ${state.lastPage}',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.accentGold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        ar ? 'أكمل القراءة: $surahName' : 'Continue: $surahName',
                        style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: c.textPrimary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ar
                            ? 'تلوين التجويد ${state.tajweedEnabled ? 'مفعّل' : 'متوقف'} • حجم الخط ${state.fontSize.round()}px'
                            : 'Tajweed ${state.tajweedEnabled ? 'ON' : 'OFF'} • Font ${state.fontSize.round()}px',
                        style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      TumaPressable(
                        onTap: onOpenMushaf,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            color: c.primary,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.menu_book_rounded, size: 19, color: c.textOnPrimary),
                              const SizedBox(width: 8),
                              Text(ar ? 'افتح المصحف الآن' : 'Open Mushaf Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: c.textOnPrimary)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Pillar 2: Today's Adhkar (Staggered Entrance + Animated Progress)
              TumaFadeSlide(
                delayMs: 140,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: c.surfaceGold,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: c.accentGold.withValues(alpha: 0.45)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(ar ? 'أذكارك اليوم' : 'Today’s Adhkar', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
                          TumaAnimatedCounter(
                            text: ar
                                ? '${TajweedParser.toArabicDigits(state.totalAdhkarToday)} / ${TajweedParser.toArabicDigits(state.dailyAdhkarGoal)}'
                                : '${state.totalAdhkarToday} / ${state.dailyAdhkarGoal}',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.primary),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: progress),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOutCubic,
                          builder: (_, val, _) => LinearProgressIndicator(
                            value: val,
                            minHeight: 8,
                            backgroundColor: c.surface,
                            color: c.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TumaPressable(
                        onTap: onOpenAdhkar,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_awesome_rounded, size: 18, color: c.primary),
                              const SizedBox(width: 8),
                              Text(ar ? 'ابدأ العدّاد التلقائي للأذكار' : 'Open Auto-Advance Adhkar', style: TextStyle(fontWeight: FontWeight.bold, color: c.primary)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              // Quick Shortcuts
              Row(
                children: [
                  Expanded(
                    child: _shortcutCard(
                      c,
                      title: ar ? 'أذكار الصباح' : 'Morning Adhkar',
                      sub: ar ? 'انتقال تلقائي' : 'Auto-advance',
                      onTap: onOpenAdhkar,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _shortcutCard(
                      c,
                      title: ar ? 'أذكار المساء' : 'Evening Adhkar',
                      sub: ar ? 'سكينة المساء' : 'Evening calm',
                      onTap: onOpenAdhkar,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKidsHome(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ar ? 'أهلاً يا بطل! 🌟' : 'Hello Champion! 🌟',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: c.primary),
                  ),
                  _pill(c, ar ? '⭐ ${TajweedParser.toArabicDigits(state.kidsPoints)} نقطة' : '⭐ ${state.kidsPoints} pts', c.surfaceGold, c.accentGold),
                ],
              ),
              const SizedBox(height: 16),
              // Kids Mushaf Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: c.surfaceEmerald,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.primary, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _pill(c, ar ? 'المصحف المعلّم • ترديد ٣×' : 'Kids Repeat Mode • 3×', c.surface, c.primary),
                    const SizedBox(height: 12),
                    Text(ar ? 'اقرأ وردّد وراء الشيخ' : 'Listen & Repeat with Sheikh', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(ar ? 'اكسب نجوماً ونقاطاً مع كل آية تقرأها وتردّدها!' : 'Earn stars & points for every verse you repeat!', style: TextStyle(fontSize: 13, color: c.textSecondary)),
                    const SizedBox(height: 14),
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
                        icon: const Icon(Icons.play_arrow_rounded, size: 22),
                        label: Text(ar ? 'اسمع وردّد الآن 🎙' : 'Listen & Repeat Now 🎙', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Kids Easy Adhkar Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: c.surfaceGold,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.accentGold),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? 'أذكاري السهلة (٧ مرات) ✨' : 'My Fun Adhkar (7×) ✨', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.accentGold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: onOpenAdhkar,
                        child: Text(ar ? 'سبّح واضغط الدائرة 🌟' : 'Tap to Count Adhkar 🌟', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // Kids Gift Store Card (v2 Parent Rewards!)
              InkWell(
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => KidsGiftStoreScreen(state: state))),
                borderRadius: BorderRadius.circular(22),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: c.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      const Text('🎁', style: TextStyle(fontSize: 32)),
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSeniorsHome(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              _pill(c, ar ? 'وضع القراءة المريحة • خط ضخم' : 'Seniors Easy-Read Mode', c.surfaceEmerald, c.primary),
              const SizedBox(height: 10),
              Text(ar ? 'السلام عليكم ورحمة الله' : 'Peace be upon you', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: c.textPrimary)),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.primary, width: 2),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? '١. المصحف الشريف' : '1. Holy Quran', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: c.primary)),
                    const SizedBox(height: 6),
                    Text(ar ? 'صفحة ${TajweedParser.toArabicDigits(state.lastPage)} • بخط كبير وواضح' : 'Page ${state.lastPage} • Extra-large clear text', style: TextStyle(fontSize: 16, color: c.textSecondary)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.textOnPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: onOpenMushaf,
                        icon: const Icon(Icons.menu_book_rounded, size: 24),
                        label: Text(ar ? 'افتح المصحف للقراءة والاستماع' : 'Open Mushaf & Listen', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: c.surfaceGold,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: c.accentGold, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? '٢. الأذكار والتسبيح' : '2. Adhkar & Tasbih', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: c.textPrimary)),
                    const SizedBox(height: 6),
                    Text(ar ? 'عدّاد كبير ينتقل تلقائياً للذكر التالي' : 'Large counter that auto-advances', style: TextStyle(fontSize: 16, color: c.textSecondary)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.accentGold,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        ),
                        onPressed: onOpenAdhkar,
                        icon: const Icon(Icons.auto_awesome_rounded, size: 24),
                        label: Text(ar ? 'ابدأ التسبيح الآن' : 'Start Tasbih Now', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Instant Seniors Font Size Control right on Home!
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: c.borderSubtle),
                ),
                child: Column(
                  children: [
                    Text(
                      ar ? 'حجم خط القراءة: ${TajweedParser.toArabicDigits(state.fontSize.round())}' : 'Reading Font Size: ${state.fontSize.round()}',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary),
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
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: onOpenSettings,
                child: Text(ar ? 'تغيير المظهر (فاتح / داكن) أو اللغة' : 'Change Theme or Language', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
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

  Widget _shortcutCard(TumaColors c, {required String title, required String sub, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: c.textPrimary)),
            const SizedBox(height: 4),
            Text(sub, style: TextStyle(fontSize: 11.5, color: c.accentGold, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
