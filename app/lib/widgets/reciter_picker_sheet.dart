import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

/// Modern rounded selector tile + bottom sheet for choosing among 8 reciters (replaces ugly native dropdown).
class ReciterSelectorTile extends StatelessWidget {
  final AppState state;
  const ReciterSelectorTile({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = state.isAr;
    final current = ReciterModel.byId(state.reciterId);

    return InkWell(
      onTap: () => showReciterPickerSheet(context, state),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: c.canvas,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.borderSubtle, width: 1.2),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(12)),
              child: Icon(Icons.record_voice_over_rounded, size: 19, color: c.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ar ? current.nameAr : current.nameEn, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  Text(ar ? current.styleAr : current.styleEn, style: TextStyle(fontSize: 11.5, color: c.accentGold, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, color: c.textSecondary),
          ],
        ),
      ),
    );
  }
}

void showReciterPickerSheet(BuildContext context, AppState state) {
  final c = TumaColors.of(context);
  final ar = state.isAr;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      maxChildSize: 0.85,
      builder: (_, scrollCtrl) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Column(
          children: [
            Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99))),
            const SizedBox(height: 14),
            Text(ar ? 'اختر القارئ المفضّل' : 'Choose Preferred Reciter', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
            const SizedBox(height: 4),
            Text(ar ? 'تلاوات واضحة آية بآية مع الترديد' : 'Clear ayah-by-ayah recitation with repeat', style: TextStyle(fontSize: 12, color: c.textSecondary)),
            const SizedBox(height: 14),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                itemCount: ReciterModel.all.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final r = ReciterModel.all[i];
                  final sel = r.id == state.reciterId;
                  return InkWell(
                    onTap: () {
                      state.setReciter(r.id);
                      Navigator.pop(ctx);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(
                        color: sel ? c.surfaceEmerald : c.canvas,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: sel ? c.primary : c.borderSubtle, width: sel ? 1.8 : 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: sel ? c.primary : c.surfaceSubtle,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              sel ? Icons.check_rounded : Icons.mic_none_rounded,
                              size: 19,
                              color: sel ? c.textOnPrimary : c.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(ar ? r.nameAr : r.nameEn, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: sel ? c.primary : c.textPrimary)),
                                Text(ar ? r.styleAr : r.styleEn, style: TextStyle(fontSize: 11.5, color: c.textSecondary)),
                              ],
                            ),
                          ),
                          if (r.isKidsFriendly)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(999)),
                              child: Text(ar ? 'للتعليم ⭐' : 'Kids ⭐', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c.accentGold)),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
