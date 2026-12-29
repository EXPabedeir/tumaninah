import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/tuma_logo.dart';

class OnboardingScreen extends StatefulWidget {
  final AppState state;
  const OnboardingScreen({super.key, required this.state});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0; // 0 = Language & Theme, 1 = Persona (Kids / Youth / Seniors)

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_step),
                  child: _step == 0 ? _buildStep1(c, ar) : _buildStep2(c, ar),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep1(TumaColors c, bool ar) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        const Center(child: TumaLogo(size: 76, animate: true)),
        const SizedBox(height: 16),
        Text(
          ar ? 'أهلاً بك في طمأنينة' : 'Welcome to Tuma’ninah',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: c.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          ar
              ? 'اختر لغتك ومظهرك المفضّل وابدأ فوراً — بدون تسجيل دخول أو خطوات معقدة.'
              : 'Pick your language and reading theme and start immediately — no sign-up required.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13.5, color: c.textSecondary, height: 1.6),
        ),
        const SizedBox(height: 24),
        // Language Card
        _sectionCard(
          c,
          title: ar ? 'لغة التطبيق' : 'App Language',
          child: Row(
            children: [
              Expanded(
                child: _choiceTile(
                  c,
                  label: 'العربية',
                  selected: widget.state.languageCode == 'ar',
                  onTap: () => widget.state.setLanguage('ar'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _choiceTile(
                  c,
                  label: 'English',
                  selected: widget.state.languageCode == 'en',
                  onTap: () => widget.state.setLanguage('en'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Theme Card
        _sectionCard(
          c,
          title: ar ? 'مظهر القراءة المفضّل' : 'Preferred Theme',
          child: Row(
            children: [
              Expanded(
                child: _choiceTile(
                  c,
                  label: ar ? 'فاتح (ورق دافئ)' : 'Light (Warm Paper)',
                  selected: widget.state.themeMode == ThemeMode.light,
                  onTap: () => widget.state.setThemeMode(ThemeMode.light),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _choiceTile(
                  c,
                  label: ar ? 'داكن (ليلي مريح)' : 'Dark (Night Calm)',
                  selected: widget.state.themeMode == ThemeMode.dark,
                  onTap: () => widget.state.setThemeMode(ThemeMode.dark),
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: c.primary,
            foregroundColor: c.textOnPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => setState(() => _step = 1),
          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
          label: Text(
            ar ? 'التالي — تخصيص تجربة القراءة' : 'Next — Personalize Experience',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildStep2(TumaColors c, bool ar) {
    final p = widget.state.persona;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _step = 0),
              icon: Icon(ar ? Icons.arrow_forward_ios_rounded : Icons.arrow_back_ios_rounded, size: 18),
            ),
            Text(
              ar ? 'كيف تفضّل تجربة طمأنينة؟' : 'How will you use Tuma’ninah?',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          ar
              ? 'يضبط التطبيق حجم الخط، أسلوب العرض، الترديد، والأذكار تلقائياً — ويمكنك تغييره في أي وقت.'
              : 'Automatically adapts font size, Mushaf view, audio repeat, and Adhkar.',
          style: TextStyle(fontSize: 12.5, color: c.textSecondary, height: 1.5),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              _personaTile(
                c,
                selected: p == PersonaMode.kids,
                title: ar ? 'وضع الطفل (براعم القرآن) 🌟' : 'Kids Mode (Stars & Gifts) 🌟',
                desc: ar
                    ? 'آية بآية بخط كبير • ترديد ٣× مع الشيخ المنشاوي • نجوم وهدايا بسيطة (شوكولاتة، كيكة، لعبة) يحضرها ولي الأمر!'
                    : 'Large verse-by-verse • 3× repeat • Stars & simple parent-approved gifts!',
                onTap: () => widget.state.setPersona(PersonaMode.kids),
              ),
              if (p == PersonaMode.kids) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.surfaceGold,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.accentGold.withValues(alpha: 0.6)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ar ? 'ملاحظة لولي الأمر 🎁' : 'Note for Parents 🎁',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.primary),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ar
                            ? 'يجمع طفلك نقاطاً من القراءة والأذكار ويمكنه طلب هدايا بسيطة (شوكولاتة، كيكة، لعبة) تُحضرها له أنت بنفسك.'
                            : 'Your child earns stars from reading & Adhkar and can request small gifts from you.',
                        style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _choiceTile(
                              c,
                              label: ar ? 'ولد 🦸‍♂️' : 'Boy 🦸‍♂️',
                              selected: widget.state.childIsBoy,
                              onTap: () => widget.state.setChildGender(true),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _choiceTile(
                              c,
                              label: ar ? 'بنت 🪆' : 'Girl 🪆',
                              selected: !widget.state.childIsBoy,
                              onTap: () => widget.state.setChildGender(false),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              _personaTile(
                c,
                selected: p == PersonaMode.youth,
                title: ar ? 'وضع الشباب والبالغين (متوازن)' : 'Youth & Adults (Balanced)',
                desc: ar
                    ? 'الواجهة القياسية الفاخرة • تبديل حر بين آية بآية وصفحة كاملة • تجويد ملوّن • أذكار مخصصة وعدّاد تلقائي.'
                    : 'Full balanced UI • Switch Verse/Page freely • Color Tajweed • Custom Adhkar.',
                onTap: () => widget.state.setPersona(PersonaMode.youth),
              ),
              const SizedBox(height: 12),
              _personaTile(
                c,
                selected: p == PersonaMode.seniors,
                title: ar ? 'وضع كبار السن (قراءة مريحة جداً)' : 'Seniors Mode (Extra Large)',
                desc: ar
                    ? 'خط ضخم عالي التباين (32px+) • أزرار كبيرة وواضحة بدون أي تعقيد • عدّاد تسبيح ضخم.'
                    : 'Extra-large high-contrast text (32px+) • Big clear buttons • Simple layout.',
                onTap: () => widget.state.setPersona(PersonaMode.seniors),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: c.primary,
            foregroundColor: c.textOnPrimary,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          onPressed: () => widget.state.completeOnboarding(),
          icon: const Icon(Icons.check_rounded),
          label: Text(
            ar ? 'ابدأ الآن بهذا الوضع' : 'Start Now',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _sectionCard(TumaColors c, {required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textSecondary)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _choiceTile(TumaColors c, {required String label, required bool selected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 10),
        decoration: BoxDecoration(
          color: selected ? c.surfaceEmerald : c.canvas,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: selected ? c.primary : c.borderSubtle, width: selected ? 2 : 1),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.bold,
            color: selected ? c.primary : c.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _personaTile(TumaColors c, {required bool selected, required String title, required String desc, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? c.surfaceEmerald : c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? c.primary : c.borderSubtle, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: selected ? c.primary : c.textPrimary),
                  ),
                ),
                if (selected) Icon(Icons.check_circle_rounded, color: c.primary, size: 20),
              ],
            ),
            const SizedBox(height: 6),
            Text(desc, style: TextStyle(fontSize: 12, color: c.textSecondary, height: 1.5)),
          ],
        ),
      ),
    );
  }
}
