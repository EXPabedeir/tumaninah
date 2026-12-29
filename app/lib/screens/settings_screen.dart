import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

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

              // Mushaf & Reciter Quick Controls
              _card(
                c,
                title: ar ? 'المصحف والشيخ المفضّل' : 'Mushaf & Preferred Reciter',
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: state.reciterId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: c.canvas,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      items: ReciterModel.all
                          .map((r) => DropdownMenuItem(value: r.id, child: Text(ar ? r.nameAr : r.nameEn, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) state.setReciter(v);
                      },
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(ar ? 'تلوين أحكام التجويد' : 'Color-Coded Tajweed'),
                      value: state.tajweedEnabled,
                      activeThumbColor: c.primary,
                      onChanged: (v) => state.setTajweedEnabled(v),
                    ),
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
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: c.surfaceSubtle, borderRadius: BorderRadius.circular(16)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(ar ? 'طمأنينة • الإصدار ١.٠' : 'Tuma’ninah v1.0', style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                    Text(ar ? 'المصحف والأذكار Offline ✓' : '100% Offline Ready ✓', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.success)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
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
