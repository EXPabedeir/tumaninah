import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../services/mutashabihat_service.dart';
import '../services/quran_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import 'tuma_toast.dart';

/// Shows a sleek dialog detailing all Mutashabihat (similar opening Ayahs) for [ayah],
/// highlighting the shared opening and the exact point of difference (`بداية الاختلاف`).
Future<void> showMutashabihatDialog({
  required BuildContext context,
  required AyahModel ayah,
  required List<MutashabihMatch> matches,
  required AppState state,
  required void Function(int page) onJumpToPage,
}) async {
  final c = TumaColors.of(context);
  final ar = state.isAr;

  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: c.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 560),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.compare_arrows_rounded, color: c.accentGold, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ar ? 'تذكرة المتشابهات' : 'Similar Ayahs (Mutashabihat)',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary),
                        ),
                        Text(
                          ar
                              ? '${TajweedParser.cleanArabicTitle(ayah.surahNameAr)} • آية ${TajweedParser.toArabicDigits(ayah.numberInSurah)}'
                              : '${ayah.surahNameEn} • Ayah ${ayah.numberInSurah}',
                          style: TextStyle(fontSize: 12, color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(ctx),
                    icon: Icon(Icons.close_rounded, color: c.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (matches.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    ar ? 'لا توجد آيات متشابهة البداية مع هذه الآية.' : 'No similar opening ayahs found for this verse.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: c.textSecondary),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: matches.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final m = matches[idx];
                      final sim = m.similarAyah;
                      final cleanSim = TajweedParser.stripTags(sim.rawTajweedText);
                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.canvas,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(999)),
                                  child: Text(
                                    ar
                                        ? '${TajweedParser.cleanArabicTitle(sim.surahNameAr)} • آية ${TajweedParser.toArabicDigits(sim.numberInSurah)}'
                                        : '${sim.surahNameEn} • Ayah ${sim.numberInSurah}',
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.primary),
                                  ),
                                ),
                                TextButton.icon(
                                  style: TextButton.styleFrom(
                                    foregroundColor: c.accentGold,
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    onJumpToPage(sim.page);
                                  },
                                  icon: const Icon(Icons.open_in_new_rounded, size: 14),
                                  label: Text(
                                    ar ? 'ص ${TajweedParser.toArabicDigits(sim.page)}' : 'p. ${sim.page}',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Highlight Point of Difference!
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: c.surfaceGold,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    ar ? 'بداية الاختلاف:' : 'Point of difference:',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.accentGold),
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    crossAxisAlignment: WrapCrossAlignment.center,
                                    children: [
                                      Text(
                                        ar ? 'هنا: «${m.thisDiffWord}»' : 'Here: "${m.thisDiffWord}"',
                                        style: TextStyle(fontFamily: 'UthmanicHafs', fontSize: 16, fontWeight: FontWeight.bold, color: c.primary),
                                      ),
                                      Icon(Icons.compare_arrows_rounded, size: 14, color: c.textSecondary),
                                      Text(
                                        ar ? 'هناك: «${m.otherDiffWord}»' : 'There: "${m.otherDiffWord}"',
                                        style: TextStyle(fontFamily: 'UthmanicHafs', fontSize: 16, fontWeight: FontWeight.bold, color: c.danger),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              cleanSim,
                              textDirection: TextDirection.rtl,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontFamily: 'UthmanicHafs', fontSize: 17, height: 1.7, color: c.textPrimary),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shows a refined Notes Tiles bottom sheet listing saved sticky notes for the current page
/// (or all pages in the Mushaf), with 1-tap Edit & Delete icons — never jumping straight into
/// the keyboard editor unexpectedly!
Future<void> showPageNotesSheet({
  required BuildContext context,
  required int pageNum,
  required List<AyahModel> pageAyahs,
  required AppState state,
  required void Function(AyahModel ayah) onJumpToAyah,
}) async {
  final c = TumaColors.of(context);
  final ar = state.isAr;
  bool showAllMushaf = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheetState) => AnimatedBuilder(
        animation: state,
        builder: (_, _) {
          final pageNoted = pageAyahs.where((a) => state.ayahNotes.containsKey(a.globalNumber)).toList();
          final allNoted = <AyahModel>[];
          if (showAllMushaf) {
            for (final globalNum in state.ayahNotes.keys) {
              final a = QuranRepository.instance.ayahByGlobal(globalNum);
              if (a != null) allNoted.add(a);
            }
            allNoted.sort((a, b) => a.globalNumber.compareTo(b.globalNumber));
          }
          final items = showAllMushaf ? allNoted : pageNoted;

          return ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.78),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(12)),
                        child: Icon(Icons.sticky_note_2_rounded, color: c.accentGold, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ar ? 'ملاحظاتك المحفوظة 📌' : 'Saved Sticky Notes 📌',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary),
                            ),
                            Text(
                              showAllMushaf
                                  ? (ar
                                      ? 'كل المصحف • ${TajweedParser.toArabicDigits(allNoted.length)} ملاحظة'
                                      : 'All Mushaf • ${allNoted.length} notes')
                                  : (ar
                                      ? 'صفحة ${TajweedParser.toArabicDigits(pageNum)} • ${TajweedParser.toArabicDigits(pageNoted.length)} ملاحظة'
                                      : 'Page $pageNum • ${pageNoted.length} notes'),
                              style: TextStyle(fontSize: 12, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(ctx),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                          child: Icon(Icons.close_rounded, size: 18, color: c.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Scope Toggle: This Page vs All Mushaf Notes
                  SegmentedButton<bool>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: false,
                        label: Text(
                          ar ? 'هذه الصفحة (${TajweedParser.toArabicDigits(pageNoted.length)})' : 'This Page (${pageNoted.length})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text(
                          ar ? 'كل الملاحظات (${TajweedParser.toArabicDigits(state.ayahNotes.length)})' : 'All Notes (${state.ayahNotes.length})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                    selected: {showAllMushaf},
                    onSelectionChanged: (s) => setSheetState(() => showAllMushaf = s.first),
                  ),
                  const SizedBox(height: 12),
                  if (items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 28),
                      child: Column(
                        children: [
                          Icon(Icons.sticky_note_2_outlined, size: 36, color: c.textSecondary.withValues(alpha: 0.5)),
                          const SizedBox(height: 8),
                          Text(
                            ar ? 'لا توجد ملاحظات في هذه الصفحة بعد' : 'No notes on this page yet',
                            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: c.textSecondary),
                          ),
                        ],
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, idx) {
                          final a = items[idx];
                          final noteText = state.ayahNotes[a.globalNumber] ?? '';
                          final ayahSnippet = TajweedParser.stripTags(a.rawTajweedText).trim();
                          return InkWell(
                            onTap: () {
                              Navigator.pop(ctx);
                              onJumpToAyah(a);
                            },
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: c.canvas,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: c.surfaceGold,
                                          borderRadius: BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          ar
                                              ? '📌 ${TajweedParser.cleanArabicTitle(a.surahNameAr)} • آية ${TajweedParser.toArabicDigits(a.numberInSurah)}'
                                              : '📌 ${a.surahNameEn} • Ayah ${a.numberInSurah}',
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.primary),
                                        ),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        tooltip: ar ? 'تعديل الملاحظة' : 'Edit note',
                                        visualDensity: VisualDensity.compact,
                                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                                        padding: EdgeInsets.zero,
                                        onPressed: () {
                                          showStickyNoteDialog(context: context, ayah: a, state: state);
                                        },
                                        icon: Icon(Icons.edit_rounded, size: 18, color: c.primary),
                                      ),
                                      IconButton(
                                        tooltip: ar ? 'حذف الملاحظة' : 'Delete note',
                                        visualDensity: VisualDensity.compact,
                                        constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                                        padding: EdgeInsets.zero,
                                        onPressed: () {
                                          state.setAyahNote(a.globalNumber, null);
                                          TumaToast.show(
                                            context,
                                            ar ? 'تم حذف الملاحظة' : 'Note deleted',
                                            icon: Icons.delete_outline_rounded,
                                          );
                                        },
                                        icon: Icon(Icons.delete_outline_rounded, size: 18, color: c.danger),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    ayahSnippet,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.rtl,
                                    style: TextStyle(
                                      fontFamily: 'UthmanicHafs',
                                      fontSize: 15,
                                      color: c.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                                    decoration: BoxDecoration(
                                      color: c.surface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: c.borderSubtle),
                                    ),
                                    child: Text(
                                      noteText,
                                      style: TextStyle(fontSize: 13.5, color: c.textPrimary, height: 1.45, fontWeight: FontWeight.w500),
                                    ),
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
          );
        },
      ),
    ),
  );
}

/// Shows a Sticky Note editor dialog for [ayah] so the reader can read, add, edit, or delete
/// a personal reflection pinned directly to that Ayah.
Future<void> showStickyNoteDialog({
  required BuildContext context,
  required AyahModel ayah,
  required AppState state,
}) async {
  final c = TumaColors.of(context);
  final ar = state.isAr;
  final existing = state.ayahNotes[ayah.globalNumber] ?? '';
  final ctrl = TextEditingController(text: existing);

  await showDialog<void>(
    context: context,
    builder: (ctx) {
      final isLandscape = MediaQuery.orientationOf(ctx) == Orientation.landscape;
      return Dialog(
        backgroundColor: c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        insetPadding: EdgeInsets.symmetric(
          horizontal: isLandscape ? 16 : 20,
          vertical: isLandscape ? 8 : 24,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: isLandscape ? 540 : 420),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isLandscape ? 14 : 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(isLandscape ? 6 : 8),
                      decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(12)),
                      child: Icon(Icons.sticky_note_2_rounded, color: c.accentGold, size: isLandscape ? 18 : 20),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ar ? 'ملاحظة لاصقة على الآية' : 'Ayah Sticky Note',
                            style: TextStyle(fontSize: isLandscape ? 14 : 15.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                          ),
                          Text(
                            ar
                                ? '${TajweedParser.cleanArabicTitle(ayah.surahNameAr)} • آية ${TajweedParser.toArabicDigits(ayah.numberInSurah)}'
                                : '${ayah.surahNameEn} • Ayah ${ayah.numberInSurah}',
                            style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    if (existing.isNotEmpty)
                      IconButton(
                        tooltip: ar ? 'حذف الملاحظة' : 'Delete note',
                        visualDensity: VisualDensity.compact,
                        onPressed: () {
                          state.setAyahNote(ayah.globalNumber, null);
                          Navigator.pop(ctx);
                          TumaToast.show(context, ar ? 'تم حذف الملاحظة' : 'Note deleted', icon: Icons.delete_outline_rounded);
                        },
                        icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                      ),
                    if (isLandscape) ...[
                      const SizedBox(width: 4),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.textOnPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          state.setAyahNote(ayah.globalNumber, ctrl.text);
                          Navigator.pop(ctx);
                          TumaToast.show(context, ar ? 'تم حفظ الملاحظة على الآية ✓' : 'Sticky note saved ✓', icon: Icons.sticky_note_2_rounded);
                        },
                        icon: const Icon(Icons.check_rounded, size: 16),
                        label: Text(ar ? 'حفظ' : 'Save', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: isLandscape ? 8 : 12),
                TextField(
                  controller: ctrl,
                  maxLines: isLandscape ? 2 : 5,
                  minLines: isLandscape ? 1 : 3,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: ar ? 'اكتب تدبّرك أو تنبيه حفظ أو قاعدة تجويد هنا...' : 'Write your reflection, memorization tip, or note...',
                    filled: true,
                    fillColor: c.canvas,
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: isLandscape ? 10 : 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.borderSubtle)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.borderSubtle)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: c.accentGold, width: 1.5)),
                  ),
                ),
                if (!isLandscape) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(ar ? 'إلغاء' : 'Cancel', style: TextStyle(color: c.textSecondary)),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.textOnPrimary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          state.setAyahNote(ayah.globalNumber, ctrl.text);
                          Navigator.pop(ctx);
                          TumaToast.show(context, ar ? 'تم حفظ الملاحظة على الآية ✓' : 'Sticky note saved ✓', icon: Icons.sticky_note_2_rounded);
                        },
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: Text(ar ? 'حفظ' : 'Save', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Interactive Single-Word Repeat Bottom Sheet:
/// Splits [ayah] into individual Uthmani words and lets the user tap ANY single word
/// to hear & repeat ONLY that word at 0.25x..1.5x speed!
Future<void> showWordByWordSheet({
  required BuildContext context,
  required AyahModel ayah,
  required AppState state,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: TumaColors.of(context).surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => _WordByWordPlayerSheet(ayah: ayah, state: state),
  );
}

class _WordByWordPlayerSheet extends StatefulWidget {
  final AyahModel ayah;
  final AppState state;
  const _WordByWordPlayerSheet({required this.ayah, required this.state});

  @override
  State<_WordByWordPlayerSheet> createState() => _WordByWordPlayerSheetState();
}

class _WordByWordPlayerSheetState extends State<_WordByWordPlayerSheet> {
  final AudioPlayer _wordPlayer = AudioPlayer();
  late final List<String> _words;
  int? _activeWordIndex; // 0-based
  int _repeatTarget = 3; // 1, 3, 5, or 999 (infinite)
  int _remainingRepeats = 0;
  bool _isPlaying = false;

  static final RegExp _waqfOnlyRegex = RegExp(r'^[\u06D6-\u06ED\u06DE\u06E9]+$');

  @override
  void initState() {
    super.initState();
    final clean = TajweedParser.stripTags(widget.ayah.rawTajweedText).trim();
    // Filter out standalone waqf-only pause marks so word indices match Quran.com WBW audio 1:1
    _words = clean.split(RegExp(r'\s+')).where((w) => w.isNotEmpty && !_waqfOnlyRegex.hasMatch(w)).toList();

    _wordPlayer.onPlayerComplete.listen((_) {
      if (!mounted || !_isPlaying || _activeWordIndex == null) return;
      if (_repeatTarget == 999 || _remainingRepeats > 1) {
        if (_repeatTarget != 999) _remainingRepeats--;
        Future.delayed(const Duration(milliseconds: 550), () {
          if (mounted && _isPlaying && _activeWordIndex != null) {
            _playWordOnce(_activeWordIndex!);
          }
        });
      } else {
        setState(() => _isPlaying = false);
      }
    });
  }

  @override
  void dispose() {
    _wordPlayer.dispose();
    super.dispose();
  }

  Future<void> _onTapWord(int idx) async {
    HapticFeedback.selectionClick();
    if (_isPlaying && _activeWordIndex == idx) {
      await _wordPlayer.stop();
      setState(() => _isPlaying = false);
      return;
    }
    setState(() {
      _activeWordIndex = idx;
      _remainingRepeats = _repeatTarget;
      _isPlaying = true;
    });
    await _playWordOnce(idx);
  }

  Future<void> _playWordOnce(int idx) async {
    try {
      await _wordPlayer.stop();
      await _wordPlayer.setPlaybackRate(widget.state.playbackSpeed);
      await _wordPlayer.play(UrlSource(widget.ayah.wordAudioUrl(idx + 1)));
    } catch (_) {
      if (mounted) {
        setState(() => _isPlaying = false);
        TumaToast.show(
          context,
          widget.state.isAr ? 'تعذّر تشغيل صوت الكلمة — تحقق من الاتصال بالإنترنت.' : 'Could not load word audio — check internet.',
          icon: Icons.wifi_off_rounded,
          isWarning: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    return AnimatedBuilder(
      animation: widget.state,
      builder: (_, _) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  ar ? 'ترديد كلمة واحدة' : 'Single-Word Repeat',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: c.textPrimary),
                ),
                if (_isPlaying)
                  TextButton.icon(
                    onPressed: () {
                      _wordPlayer.stop();
                      setState(() => _isPlaying = false);
                    },
                    icon: Icon(Icons.stop_circle_rounded, color: c.danger, size: 18),
                    label: Text(ar ? 'إيقاف' : 'Stop', style: TextStyle(color: c.danger, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
            Text(
              ar ? 'اضغط على أي كلمة لسماعها وتكرارها منفردة بالسرعة المناسبة لك' : 'Tap any single word to hear and repeat it at your chosen speed',
              style: TextStyle(fontSize: 12, color: c.textSecondary),
            ),
            const SizedBox(height: 14),

            // Tappable Uthmani Word Chips (RTL)
            Directionality(
              textDirection: TextDirection.rtl,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_words.length, (idx) {
                      final active = _activeWordIndex == idx && _isPlaying;
                      return InkWell(
                        onTap: () => _onTapWord(idx),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: active ? c.primary : c.canvas,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: active ? c.accentGold : c.borderSubtle, width: active ? 1.8 : 1),
                          ),
                          child: Text(
                            _words[idx],
                            style: TextStyle(
                              fontFamily: 'UthmanicHafs',
                              fontSize: 22,
                              color: active ? c.textOnPrimary : c.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Repeat Count Selector (1x / 3x / 5x / ∞)
            Row(
              children: [
                Text(ar ? 'التكرار:' : 'Repeat:', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
                const SizedBox(width: 8),
                ...[1, 3, 5, 999].map((cnt) {
                  final sel = _repeatTarget == cnt;
                  final label = cnt == 999 ? '∞' : (ar ? '${TajweedParser.toArabicDigits(cnt)}×' : '$cnt×');
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () => setState(() => _repeatTarget = cnt),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? c.surfaceGold : c.canvas,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: sel ? c.accentGold : c.borderSubtle, width: sel ? 1.5 : 1),
                          ),
                          child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: sel ? c.primary : c.textSecondary)),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
            const SizedBox(height: 10),

            // Playback Speed Selector (0.25x, 0.50x, 0.75x, 1.0x, 1.25x, 1.5x)
            Row(
              children: [
                Text(ar ? 'السرعة:' : 'Speed:', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [0.25, 0.50, 0.75, 1.0].map((spd) {
                        final sel = (widget.state.playbackSpeed - spd).abs() < 0.01;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: InkWell(
                            onTap: () async {
                              widget.state.setPlaybackSpeed(spd);
                              if (_isPlaying) {
                                await _wordPlayer.setPlaybackRate(spd);
                              }
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: sel ? c.primary : c.canvas,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: sel ? c.primary : c.borderSubtle),
                              ),
                              child: Text(
                                '$spd×',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: sel ? c.textOnPrimary : c.textSecondary),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Renders saved freehand pen/highlighter strokes + any active stroke being drawn
/// using normalized (0..1) coordinates so annotations align across screen sizes.
class MushafInkPainter extends CustomPainter {
  final List<Map<String, dynamic>> savedStrokes;
  final List<Offset> activeStroke;
  final Color activeColor;
  final double activeWidth;

  const MushafInkPainter({
    required this.savedStrokes,
    required this.activeStroke,
    required this.activeColor,
    required this.activeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final s in savedStrokes) {
      final rawColor = s['color'] as int? ?? 0x55C6A15B;
      final width = (s['width'] as num?)?.toDouble() ?? 10.0;
      final rawPts = (s['points'] as List?) ?? const [];
      if (rawPts.length < 2) continue;
      final paint = Paint()
        ..color = Color(rawColor)
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      final path = Path();
      final first = rawPts.first as List;
      path.moveTo((first[0] as num).toDouble() * size.width, (first[1] as num).toDouble() * size.height);
      for (int i = 1; i < rawPts.length; i++) {
        final pt = rawPts[i] as List;
        path.lineTo((pt[0] as num).toDouble() * size.width, (pt[1] as num).toDouble() * size.height);
      }
      canvas.drawPath(path, paint);
    }

    if (activeStroke.length >= 2) {
      final paint = Paint()
        ..color = activeColor
        ..strokeWidth = activeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(activeStroke.first.dx * size.width, activeStroke.first.dy * size.height);
      for (int i = 1; i < activeStroke.length; i++) {
        path.lineTo(activeStroke[i].dx * size.width, activeStroke[i].dy * size.height);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant MushafInkPainter old) => true;
}
