import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../services/quran_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/reciter_picker_sheet.dart';
import '../widgets/tuma_motion.dart';
import '../widgets/tuma_toast.dart';

class MushafScreen extends StatefulWidget {
  final AppState state;
  const MushafScreen({super.key, required this.state});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late PageController _pageController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentPage = 562;
  int? _activeAyahGlobal; // Highlighted ayah during listening/repeat
  AyahModel? _selectedAyah; // Highlighted ayah when user taps to inspect/play/copy
  bool _isPlaying = false;
  bool _isRepeatPause = false; // True when it's "Your Turn — Repeat Ayah"
  int _currentRepeatStep = 1;
  bool _repeatModeEnabled = true;
  bool _showChrome = true;
  bool _dockCollapsed = false; // iOS 27 Liquid Glass collapsible floating dock!
  Timer? _repeatTimer;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.state.lastPage.clamp(1, 604);
    _pageController = PageController(initialPage: _currentPage - 1);

    _audioPlayer.onPlayerComplete.listen((_) {
      _handleAyahFinished();
    });
  }

  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    _repeatTimer?.cancel();
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTapAyah(AyahModel ayah) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedAyah?.globalNumber == ayah.globalNumber) {
        _selectedAyah = null;
      } else {
        _selectedAyah = ayah;
        _showChrome = true;
      }
    });
  }

  Future<void> _startPlaybackWithFirstTimeCheck(AyahModel ayah) async {
    if (_selectedAyah != null) {
      setState(() => _selectedAyah = null);
    }
    if (!widget.state.repeatPromptShown && widget.state.persona != PersonaMode.kids) {
      await _showFirstTimeRepeatPrompt(ayah);
      return;
    }
    _playAyah(ayah);
  }

  Future<void> _showFirstTimeRepeatPrompt(AyahModel ayah) async {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    final chosen = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 14),
            Text(
              ar ? 'كيف تفضّل الاستماع للشيخ؟' : 'How would you like to listen?',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            const SizedBox(height: 6),
            Text(
              ar ? 'سيحفظ التطبيق اختيارك دائماً ويمكنك تغييره من الإعدادات في أي وقت.' : 'Saved automatically — you can change this anytime in settings.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, color: c.textSecondary),
            ),
            const SizedBox(height: 16),
            ...[
              (0, ar ? 'تلاوة متصلة (بدون تكرار)' : 'Continuous Recitation (No Repeat)', ar ? 'الافتراضي' : 'Default'),
              (1, ar ? 'تكرار مرة واحدة للترديد (١×)' : 'Repeat 1× for Practice', ar ? 'مهلة للترديد' : 'Repeat pause'),
              (3, ar ? 'تكرار ٣ مرات للحفظ (٣×)' : 'Repeat 3× for Memorization', ar ? 'ممتاز للحفظ' : 'Great for Hifz'),
              (5, ar ? 'تكرار ٥ مرات للتثبيت (٥×)' : 'Repeat 5× for Mastery', ar ? 'تثبيت عميق' : 'Deep review'),
            ].map((opt) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    onTap: () => Navigator.pop(ctx, opt.$1),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                        color: opt.$1 == 0 ? c.surfaceEmerald : c.canvas,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: opt.$1 == 0 ? c.primary : c.borderSubtle, width: opt.$1 == 0 ? 1.6 : 1),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(opt.$2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: opt.$1 == 0 ? c.primary : c.textPrimary)),
                          Text(opt.$3, style: TextStyle(fontSize: 11.5, color: c.accentGold, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );

    if (!mounted) return;
    widget.state.markRepeatPromptShown();
    if (chosen != null) {
      widget.state.setRepeatCount(chosen);
      setState(() => _repeatModeEnabled = chosen > 0);
      _playAyah(ayah);
    }
  }

  Future<void> _playAyah(AyahModel ayah, {int repeatStep = 1}) async {
    _repeatTimer?.cancel();
    final reciter = ReciterModel.byId(widget.state.reciterId);
    setState(() {
      _activeAyahGlobal = ayah.globalNumber;
      _isPlaying = true;
      _isRepeatPause = false;
      _currentRepeatStep = repeatStep;
    });
    try {
      await _audioPlayer.stop();
      await _audioPlayer.play(UrlSource(reciter.audioUrlFor(ayah)));
    } catch (_) {
      if (mounted) {
        setState(() => _isPlaying = false);
        TumaToast.show(
          context,
          widget.state.isAr
              ? 'تعذّر تشغيل الصوت — تأكد من الاتصال بالإنترنت لتحميل صوت الشيخ.'
              : 'Audio unavailable — connect to the internet to stream reciter audio.',
          icon: Icons.wifi_off_rounded,
          isWarning: true,
        );
      }
    }
  }

  void _stopAudio() {
    _repeatTimer?.cancel();
    _audioPlayer.stop();
    setState(() {
      _isPlaying = false;
      _isRepeatPause = false;
    });
  }

  void _handleAyahFinished() {
    if (!mounted || !_isPlaying || _activeAyahGlobal == null) return;
    final pageAyahs = QuranRepository.instance.ayahsForPage(_currentPage);
    final idx = pageAyahs.indexWhere((a) => a.globalNumber == _activeAyahGlobal);
    if (idx == -1) {
      _stopAudio();
      return;
    }
    final currentAyah = pageAyahs[idx];

    final effectiveRepeat = _repeatModeEnabled ? widget.state.repeatCount : 0;

    if (effectiveRepeat > 0) {
      // Give the user a calm pause ("Your Turn — Repeat Ayah") before next repeat or next ayah!
      setState(() => _isRepeatPause = true);
      if (widget.state.persona == PersonaMode.kids) {
        widget.state.addKidsPoints(2);
      }
      _repeatTimer = Timer(const Duration(seconds: 4), () {
        if (!mounted || !_isPlaying) return;
        if (_currentRepeatStep < effectiveRepeat) {
          _playAyah(currentAyah, repeatStep: _currentRepeatStep + 1);
        } else if (idx + 1 < pageAyahs.length) {
          _playAyah(pageAyahs[idx + 1], repeatStep: 1);
        } else if (_currentPage < 604) {
          _jumpToPage(_currentPage + 1);
          final nextAyahs = QuranRepository.instance.ayahsForPage(_currentPage);
          if (nextAyahs.isNotEmpty) _playAyah(nextAyahs.first, repeatStep: 1);
        } else {
          _stopAudio();
        }
      });
    } else {
      if (idx + 1 < pageAyahs.length) {
        _playAyah(pageAyahs[idx + 1], repeatStep: 1);
      } else if (_currentPage < 604) {
        _jumpToPage(_currentPage + 1);
        final nextAyahs = QuranRepository.instance.ayahsForPage(_currentPage);
        if (nextAyahs.isNotEmpty) _playAyah(nextAyahs.first, repeatStep: 1);
      } else {
        _stopAudio();
      }
    }
  }

  void _jumpToPage(int page) {
    final target = page.clamp(1, 604);
    setState(() => _currentPage = target);
    widget.state.setLastPage(target);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
  }

  void _openSurahPicker() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final surahs = QuranRepository.instance.surahs;
    String query = '';
    int tab = 0; // 0 = Surahs, 1 = 30 Juz Grid, 2 = Bookmarks
    final pageJumpCtrl = TextEditingController();

    // Exact standard Madinah Mushaf start page for each Juz (1..30)
    const juzStartPages = [
      1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
      201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
      402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = surahs.where((s) {
            if (query.isEmpty) return true;
            final cleanAr = TajweedParser.cleanArabicTitle(s.nameAr);
            return cleanAr.contains(query) ||
                s.nameAr.contains(query) ||
                s.nameEn.toLowerCase().contains(query.toLowerCase()) ||
                s.number.toString() == query;
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.80,
            maxChildSize: 0.94,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
                  const SizedBox(height: 14),
                  Text(
                    ar ? 'فهرس المصحف والتنقل السريع' : 'Mushaf Index & Quick Jump',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary),
                  ),
                  const SizedBox(height: 12),

                  // Direct Page Number Jump (far better UX than a 1..604 slider!)
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: pageJumpCtrl,
                          keyboardType: TextInputType.number,
                          onSubmitted: (v) {
                            final p = int.tryParse(v.trim());
                            if (p != null && p >= 1 && p <= 604) {
                              Navigator.pop(ctx);
                              _jumpToPage(p);
                            }
                          },
                          decoration: InputDecoration(
                            hintText: ar ? 'اذهب إلى صفحة (١ – ٦٠٤)...' : 'Jump to page (1 – 604)...',
                            prefixIcon: Icon(Icons.menu_book_rounded, size: 19, color: c.accentGold),
                            filled: true,
                            fillColor: c.canvas,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: c.primary,
                          foregroundColor: c.textOnPrimary,
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          final p = int.tryParse(pageJumpCtrl.text.trim());
                          if (p != null && p >= 1 && p <= 604) {
                            Navigator.pop(ctx);
                            _jumpToPage(p);
                          }
                        },
                        child: Text(ar ? 'انتقال' : 'Go', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // 3 Clean Segmented Tabs: Surahs | 30 Juz | Bookmarks
                  SegmentedButton<int>(
                    segments: [
                      ButtonSegment(value: 0, label: Text(ar ? 'السور' : 'Surahs')),
                      ButtonSegment(value: 1, label: Text(ar ? 'الأجزاء ٣٠' : '30 Juz')),
                      ButtonSegment(value: 2, label: Text(ar ? 'العلامات' : 'Saved')),
                    ],
                    selected: {tab},
                    onSelectionChanged: (s) => setSheetState(() => tab = s.first),
                  ),
                  const SizedBox(height: 12),

                  if (tab == 0) ...[
                    TextField(
                      onChanged: (v) => setSheetState(() => query = v.trim()),
                      decoration: InputDecoration(
                        hintText: ar ? 'ابحث باسم السورة أو رقمها...' : 'Search surah name or number...',
                        prefixIcon: const Icon(Icons.search_rounded),
                        filled: true,
                        fillColor: c.canvas,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: ListView.separated(
                        controller: scrollCtrl,
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final s = filtered[i];
                          return InkWell(
                            onTap: () {
                              Navigator.pop(ctx);
                              _jumpToPage(s.startPage);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: c.canvas,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(11)),
                                    child: Text(
                                      ar ? TajweedParser.toArabicDigits(s.number) : '${s.number}',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: c.primary, fontSize: 13),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          ar ? TajweedParser.cleanArabicTitle(s.nameAr) : '${s.nameEn} (${TajweedParser.cleanArabicTitle(s.nameAr)})',
                                          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                                        ),
                                        Text(
                                          ar
                                              ? '${s.revelationType == 'Meccan' ? 'مكية' : 'مدنية'} • ${TajweedParser.toArabicDigits(s.ayahs.length)} آية'
                                              : '${s.revelationType} • ${s.ayahs.length} Ayahs',
                                          style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(999)),
                                    child: Text(
                                      ar ? 'ص ${TajweedParser.toArabicDigits(s.startPage)}' : 'p. ${s.startPage}',
                                      style: TextStyle(fontWeight: FontWeight.bold, color: c.accentGold, fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ] else if (tab == 1) ...[
                    // 30 Juz Grid — 1-tap jump to any Juz!
                    Expanded(
                      child: GridView.builder(
                        controller: scrollCtrl,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 1.55,
                        ),
                        itemCount: 30,
                        itemBuilder: (_, idx) {
                          final juzNum = idx + 1;
                          final startPg = juzStartPages[idx];
                          return InkWell(
                            onTap: () {
                              Navigator.pop(ctx);
                              _jumpToPage(startPg);
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: c.canvas,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    ar ? 'الجزء ${TajweedParser.toArabicDigits(juzNum)}' : 'Juz $juzNum',
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.primary),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    ar ? 'ص ${TajweedParser.toArabicDigits(startPg)}' : 'p. $startPg',
                                    style: TextStyle(fontSize: 11, color: c.accentGold, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ] else ...[
                    // Saved Bookmarks Tab
                    Expanded(
                      child: widget.state.bookmarkedPages.isEmpty
                          ? Center(child: Text(ar ? 'لا توجد علامات محفوظة بعد' : 'No bookmarks saved yet', style: TextStyle(color: c.textSecondary)))
                          : ListView.separated(
                              controller: scrollCtrl,
                              itemCount: widget.state.bookmarkedPages.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final pg = widget.state.bookmarkedPages[i];
                                final ayahs = QuranRepository.instance.ayahsForPage(pg);
                                final sTitle = ayahs.isNotEmpty
                                    ? (ar ? TajweedParser.cleanArabicTitle(ayahs.first.surahNameAr) : ayahs.first.surahNameEn)
                                    : '';
                                return InkWell(
                                  onTap: () {
                                    Navigator.pop(ctx);
                                    _jumpToPage(pg);
                                  },
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: c.surfaceGold,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: c.accentGold.withValues(alpha: 0.45)),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.bookmark_rounded, color: c.accentGold),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            ar ? '$sTitle — صفحة ${TajweedParser.toArabicDigits(pg)}' : '$sTitle — Page $pg',
                                            style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
                                          ),
                                        ),
                                        Icon(Icons.arrow_forward_ios_rounded, size: 14, color: c.textSecondary),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openQuickSettings() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => AnimatedBuilder(
        animation: widget.state,
        builder: (_, _) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
                const SizedBox(height: 14),
                Text(ar ? 'إعدادات القراءة والتجويد' : 'Reading & Tajweed Controls', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                const SizedBox(height: 16),

                // Clean Font Size Presets (صغير • متوسط • كبير • ضخم) + Live Preview!
                Text(ar ? 'حجم خط المصحف' : 'Mushaf Font Size', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    (ar ? 'صغير' : 'Small', 20.0),
                    (ar ? 'متوسط' : 'Medium', 24.0),
                    (ar ? 'كبير' : 'Large', 28.0),
                    (ar ? 'ضخم' : 'XL', 34.0),
                  ].map((preset) {
                    final sel = (widget.state.fontSize - preset.$2).abs() <= 2.0;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () => widget.state.setFontSize(preset.$2),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: sel ? c.primary : c.canvas,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: sel ? c.primary : c.borderSubtle),
                            ),
                            child: Text(
                              preset.$1,
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: sel ? c.textOnPrimary : c.textPrimary),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                // Live Font Preview Strip
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                  decoration: BoxDecoration(color: c.canvas, borderRadius: BorderRadius.circular(14), border: Border.all(color: c.borderSubtle)),
                  child: Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'Amiri', fontSize: widget.state.fontSize.clamp(18, 34), color: c.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 16),

                // View Mode Toggle
                Text(ar ? 'طريقة عرض المصحف' : 'Mushaf Display Mode', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
                const SizedBox(height: 8),
                SegmentedButton<MushafViewMode>(
                  segments: [
                    ButtonSegment(value: MushafViewMode.fullPage, label: Text(ar ? 'صفحة كاملة' : 'Full Page')),
                    ButtonSegment(value: MushafViewMode.verseByVerse, label: Text(ar ? 'آية بآية (للترديد)' : 'Verse by Verse')),
                  ],
                  selected: {widget.state.mushafViewMode},
                  onSelectionChanged: (s) => widget.state.setMushafViewMode(s.first),
                ),
                const SizedBox(height: 14),

                // Tajweed Toggle + Color Legend
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: c.canvas, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.borderSubtle)),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ar ? 'تلوين أحكام التجويد' : 'Color-Coded Tajweed', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        value: widget.state.tajweedEnabled,
                        activeThumbColor: c.primary,
                        onChanged: (v) => widget.state.setTajweedEnabled(v),
                      ),
                      _tajweedLegendRow(c, ar),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Modern Rounded Reciter Selector (8 Reciters!) + Repeat Count
                Text(ar ? 'القارئ والتكرار للترديد' : 'Reciter & Repeat Count', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
                const SizedBox(height: 8),
                ReciterSelectorTile(state: widget.state),
                const SizedBox(height: 10),
                Row(
                  children: [0, 1, 3, 5].map((cnt) {
                    final sel = widget.state.repeatCount == cnt;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () {
                            widget.state.setRepeatCount(cnt);
                            setState(() => _repeatModeEnabled = cnt > 0);
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            decoration: BoxDecoration(
                              color: sel ? c.surfaceGold : c.canvas,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: sel ? c.accentGold : c.borderSubtle, width: sel ? 1.6 : 1),
                            ),
                            child: Text(
                              cnt == 0
                                  ? (ar ? 'بدون' : 'Off')
                                  : (ar ? '${TajweedParser.toArabicDigits(cnt)}×' : '$cnt×'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: sel ? c.primary : c.textSecondary),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final isTabletLandscape = MediaQuery.of(context).size.width >= 880;
    final pageAyahs = QuranRepository.instance.ayahsForPage(_currentPage);
    final firstAyah = pageAyahs.isNotEmpty ? pageAyahs.first : null;
    final isBookmarked = widget.state.bookmarkedPages.contains(_currentPage);

    return Scaffold(
      backgroundColor: c.canvas,
      body: SafeArea(
        child: Stack(
          children: [
            // Main Swipeable Mushaf Pages (1..604, natural RTL swipe!)
            GestureDetector(
              onTap: () => setState(() => _showChrome = !_showChrome),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: 604,
                  onPageChanged: (idx) {
                    setState(() => _currentPage = idx + 1);
                    widget.state.setLastPage(idx + 1);
                  },
                  itemBuilder: (_, idx) {
                    final pageNum = idx + 1;
                    if (isTabletLandscape && widget.state.mushafViewMode == MushafViewMode.fullPage) {
                      return _buildTabletDoubleSpread(c, pageNum);
                    }
                    return _buildSinglePage(c, pageNum);
                  },
                ),
              ),
            ),

            // Floating Minimal Top Pill Bar (Smooth Fade + Slide Chrome)
            Positioned(
              top: 8,
              left: 14,
              right: 14,
              child: IgnorePointer(
                ignoring: !_showChrome,
                child: AnimatedOpacity(
                  opacity: _showChrome ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: InkWell(
                              onTap: _openSurahPicker,
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: c.surface.withValues(alpha: 0.96),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: c.borderSubtle),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.format_list_bulleted_rounded, size: 18, color: c.primary),
                                    const SizedBox(width: 5),
                                    Text(
                                      ar ? 'الفهرس' : 'Index',
                                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.textPrimary),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Always 100% dead-center regardless of asymmetric side buttons!
                          InkWell(
                            onTap: _openSurahPicker,
                            borderRadius: BorderRadius.circular(999),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
                              decoration: BoxDecoration(
                                color: c.surface.withValues(alpha: 0.96),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: c.borderSubtle),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    firstAyah != null
                                        ? (ar ? TajweedParser.cleanArabicTitle(firstAyah.surahNameAr) : firstAyah.surahNameEn)
                                        : (ar ? 'المصحف' : 'Mushaf'),
                                    style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                                  ),
                                  Text(
                                    firstAyah != null
                                        ? (ar
                                            ? 'ص ${TajweedParser.toArabicDigits(_currentPage)} • جزء ${TajweedParser.toArabicDigits(firstAyah.juz)}'
                                            : 'Page $_currentPage • Juz ${firstAyah.juz}')
                                        : '',
                                    style: TextStyle(fontSize: 10.5, color: c.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _circleBtn(
                                  c,
                                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                  () => widget.state.toggleBookmark(_currentPage),
                                  iconColor: isBookmarked ? c.accentGold : c.textPrimary,
                                ),
                                const SizedBox(width: 6),
                                _circleBtn(c, Icons.tune_rounded, _openQuickSettings),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (widget.state.persona == PersonaMode.kids) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              (ar ? 'الفاتحة' : 'Al-Fatiha', 1),
                              (ar ? 'الإخلاص' : 'Al-Ikhlas', 604),
                              (ar ? 'الفلق' : 'Al-Falaq', 604),
                              (ar ? 'الناس' : 'An-Nas', 604),
                              (ar ? 'الكوثر' : 'Al-Kawthar', 602),
                              (ar ? 'الملك' : 'Al-Mulk', 562),
                            ]
                                .map((s) => Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: ActionChip(
                                        backgroundColor: c.surfaceGold,
                                        label: Text('⭐ ${s.$1}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.primary)),
                                        onPressed: () => _jumpToPage(s.$2),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Floating Liquid Glass Ayah Action Bar (appears when user taps an Ayah to highlight it!)
            if (_selectedAyah != null && _showChrome)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 260),
                curve: Curves.easeOutCubic,
                bottom: _dockCollapsed ? 78 : (_isPlaying ? 124 : 88),
                left: 16,
                right: 16,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: c.surface.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: c.accentGold.withValues(alpha: 0.55), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.surfaceGold,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                ar
                                    ? 'آية ${TajweedParser.toArabicDigits(_selectedAyah!.numberInSurah)}'
                                    : 'Ayah ${_selectedAyah!.numberInSurah}',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.accentGold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: c.primary,
                                foregroundColor: c.textOnPrimary,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                              ),
                              onPressed: () => _startPlaybackWithFirstTimeCheck(_selectedAyah!),
                              icon: const Icon(Icons.play_arrow_rounded, size: 17),
                              label: Text(ar ? 'تشغيل' : 'Play', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 6),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                final clean = TajweedParser.stripTags(_selectedAyah!.rawTajweedText);
                                final surah = TajweedParser.cleanArabicTitle(_selectedAyah!.surahNameAr);
                                Clipboard.setData(ClipboardData(text: '﴿$clean﴾ [$surah: ${_selectedAyah!.numberInSurah}]'));
                                setState(() => _selectedAyah = null);
                                TumaToast.show(context, ar ? 'تم نسخ الآية بنجاح ✓' : 'Ayah copied ✓', icon: Icons.copy_rounded);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                                child: Icon(Icons.copy_rounded, size: 16, color: c.textPrimary),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => setState(() => _selectedAyah = null),
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                                child: Icon(Icons.close_rounded, size: 16, color: c.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Whisper-quiet compact Audio/Repeat Pill (glides smoothly in sync with the Liquid Glass Dock!)
            if (_isPlaying && _showChrome)
              AnimatedPositioned(
                duration: const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
                bottom: _dockCollapsed ? 76 : 88,
                left: 16,
                right: 16,
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 340),
                  curve: Curves.easeOutCubic,
                  alignment: _dockCollapsed ? AlignmentDirectional.bottomEnd : Alignment.bottomCenter,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: (_isRepeatPause ? c.surfaceGold : c.surface).withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: (_isRepeatPause ? c.accentGold : c.primary).withValues(alpha: 0.4),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _isRepeatPause ? Icons.mic_rounded : Icons.volume_up_rounded,
                              size: 13,
                              color: _isRepeatPause ? c.accentGold : c.primary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              widget.state.repeatCount == 0
                                  ? (ar ? 'جاري التلاوة' : 'Reciting')
                                  : (_isRepeatPause
                                      ? (ar
                                          ? 'ردّد الآية • ${TajweedParser.toArabicDigits(_currentRepeatStep)}/${TajweedParser.toArabicDigits(widget.state.repeatCount)}'
                                          : 'Repeat • $_currentRepeatStep/${widget.state.repeatCount}')
                                      : (ar
                                          ? '${TajweedParser.toArabicDigits(_currentRepeatStep)}/${TajweedParser.toArabicDigits(widget.state.repeatCount)}'
                                          : '$_currentRepeatStep/${widget.state.repeatCount}')),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: _isRepeatPause ? c.accentGold : c.primary,
                              ),
                            ),
                            if (_isRepeatPause) ...[
                              const SizedBox(width: 8),
                              SizedBox(
                                width: 42,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: TweenAnimationBuilder<double>(
                                    key: ValueKey('cd_${_activeAyahGlobal}_$_currentRepeatStep'),
                                    tween: Tween(begin: 1.0, end: 0.0),
                                    duration: const Duration(seconds: 4),
                                    builder: (_, val, _) => LinearProgressIndicator(
                                      value: val,
                                      minHeight: 3,
                                      backgroundColor: c.surfaceSubtle,
                                      color: c.accentGold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // iOS 27 "Liquid Glass" Smooth Morphing Floating Bottom Dock!
            // Glides & morphs simultaneously as one continuous glass surface (zero jump!).
            Positioned(
              bottom: 14,
              left: 16,
              right: 16,
              child: IgnorePointer(
                ignoring: !_showChrome,
                child: AnimatedOpacity(
                  opacity: _showChrome ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 340),
                    curve: Curves.easeOutCubic,
                    alignment: _dockCollapsed ? AlignmentDirectional.bottomEnd : Alignment.bottomCenter,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 340),
                          curve: Curves.easeOutCubic,
                          padding: _dockCollapsed
                              ? EdgeInsets.zero
                              : const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                          decoration: BoxDecoration(
                            color: c.surface.withValues(alpha: _dockCollapsed ? 0.74 : 0.78),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: c.accentGold.withValues(alpha: _dockCollapsed ? 0.55 : 0.35),
                              width: _dockCollapsed ? 1.5 : 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: _dockCollapsed ? 0.14 : 0.12),
                                blurRadius: _dockCollapsed ? 20 : 24,
                                offset: const Offset(0, 7),
                              ),
                            ],
                          ),
                          child: AnimatedSize(
                            duration: const Duration(milliseconds: 340),
                            curve: Curves.easeOutCubic,
                            alignment: AlignmentDirectional.centerEnd,
                            child: _dockCollapsed
                                ? TumaPressable(
                                    onTap: () => setState(() => _dockCollapsed = false),
                                    child: SizedBox(
                                      width: 54,
                                      height: 54,
                                      child: Center(
                                        child: Icon(
                                          _isPlaying ? Icons.graphic_eq_rounded : Icons.tune_rounded,
                                          color: c.primary,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    physics: const NeverScrollableScrollPhysics(),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        _circleBtn(
                                          c,
                                          Icons.auto_awesome_rounded,
                                          () => widget.state.setTajweedEnabled(!widget.state.tajweedEnabled),
                                          bg: widget.state.tajweedEnabled ? c.surfaceGold : Colors.transparent,
                                          iconColor: widget.state.tajweedEnabled ? c.accentGold : c.textSecondary,
                                          size: 40,
                                        ),
                                        const SizedBox(width: 6),
                                        _circleBtn(
                                          c,
                                          Icons.repeat_rounded,
                                          () => setState(() => _repeatModeEnabled = !_repeatModeEnabled),
                                          bg: _repeatModeEnabled ? c.surfaceEmerald : Colors.transparent,
                                          iconColor: _repeatModeEnabled ? c.primary : c.textSecondary,
                                          size: 40,
                                        ),
                                        const SizedBox(width: 8),
                                        // Primary Play / Stop Button with Breathing Aura
                                        TumaBreathingRing(
                                          active: _isPlaying,
                                          glowColor: _isRepeatPause ? c.accentGold : c.primary,
                                          padding: 3,
                                          child: TumaPressable(
                                            onTap: () {
                                              if (_isPlaying) {
                                                _stopAudio();
                                              } else if (pageAyahs.isNotEmpty) {
                                                _startPlaybackWithFirstTimeCheck(pageAyahs.first);
                                              }
                                            },
                                            child: Container(
                                              width: 48,
                                              height: 48,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: _isPlaying ? c.danger : c.primary,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(_isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded, color: c.textOnPrimary, size: 24),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Quick Font Increase A+
                                        TumaPressable(
                                          onTap: () => widget.state.setFontSize(widget.state.fontSize >= 34 ? 20 : widget.state.fontSize + 4),
                                          child: Container(
                                            width: 40,
                                            height: 40,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: c.surfaceSubtle.withValues(alpha: 0.7),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text('أ+', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.primary)),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        _circleBtn(
                                          c,
                                          widget.state.mushafViewMode == MushafViewMode.fullPage ? Icons.view_agenda_outlined : Icons.menu_book_rounded,
                                          () => widget.state.setMushafViewMode(
                                            widget.state.mushafViewMode == MushafViewMode.fullPage ? MushafViewMode.verseByVerse : MushafViewMode.fullPage,
                                          ),
                                          bg: Colors.transparent,
                                          size: 40,
                                        ),
                                        const SizedBox(width: 4),
                                        // Collapse Glass Pill -> Single Floating Glass Orb!
                                        _circleBtn(
                                          c,
                                          Icons.keyboard_arrow_down_rounded,
                                          () => setState(() => _dockCollapsed = true),
                                          bg: c.surfaceSubtle.withValues(alpha: 0.6),
                                          iconColor: c.textSecondary,
                                          size: 36,
                                        ),
                                      ],
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSinglePage(TumaColors c, int pageNum) {
    final ayahs = QuranRepository.instance.ayahsForPage(pageNum);
    final isVerseMode = widget.state.mushafViewMode == MushafViewMode.verseByVerse;

    if (isVerseMode) {
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 72, 16, 130),
        itemCount: ayahs.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, idx) {
          if (idx == 0) {
            return _tajweedLegendRow(c, widget.state.isAr);
          }
          final a = ayahs[idx - 1];
          final isAct = a.globalNumber == (_selectedAyah?.globalNumber ?? _activeAyahGlobal);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (a.numberInSurah == 1) _surahOrnamentBanner(c, a),
              InkWell(
                onTap: () => _onTapAyah(a),
                borderRadius: BorderRadius.circular(18),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isAct ? (_isRepeatPause ? c.surfaceGold : c.surfaceEmerald) : c.surface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isAct ? c.accentGold : c.borderSubtle,
                      width: isAct ? 2.2 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RichText(
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        text: TextSpan(
                          children: [
                            ...TajweedParser.parse(
                              a.rawTajweedText,
                              colors: c,
                              tajweedEnabled: widget.state.tajweedEnabled,
                              baseStyle: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: widget.state.fontSize,
                                height: 1.95,
                                color: c.textPrimary,
                              ),
                            ),
                            TextSpan(
                              text: '  ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾',
                              style: TextStyle(
                                fontFamily: 'Amiri',
                                fontSize: widget.state.fontSize * 0.85,
                                color: c.accentGold,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      );
    }

    // Authentic Adaptive Full-Page Mushaf Layout:
    // Text flows all the way behind the translucent Liquid Glass dock (true iOS 27 feel!)
    // and adapts font size so the whole page fits cleanly without unnecessary scrolling.
    final bottomPad = _isPlaying ? 128.0 : (_dockCollapsed ? 18.0 : 82.0);
    final topPad = widget.state.persona == PersonaMode.kids ? 114.0 : 64.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final usableHeight = math.max(240.0, constraints.maxHeight - topPad - bottomPad);
        final fitSize = _computeAdaptivePageFontSize(
          ayahs: ayahs,
          width: math.min(constraints.maxWidth - 32, 660),
          height: usableHeight,
        );
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 660),
            child: SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(16, topPad, 16, bottomPad),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: usableHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _buildFullPageContent(c, ayahs, fontSize: fitSize),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
                          decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(999)),
                          child: Text(
                            TajweedParser.toArabicDigits(pageNum),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.accentGold),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Computes a screen-filling adaptive font size so the full Mushaf page fits
  /// cleanly on any phone/tablet with ZERO unnecessary scrolling at default zoom.
  double _computeAdaptivePageFontSize({
    required List<AyahModel> ayahs,
    required double width,
    required double height,
  }) {
    final totalChars = ayahs.fold<int>(0, (acc, a) => acc + TajweedParser.stripTags(a.rawTajweedText).length + 6);
    final surahHeaders = ayahs.where((a) => a.numberInSurah == 1).length;
    final usableHeight = math.max(220.0, height - 34.0 - (surahHeaders * 94.0));
    final area = math.max(1.0, width * usableHeight);
    final chars = math.max(95, totalChars);
    final baseFit = math.sqrt(area / (chars * 1.02)).clamp(17.5, 30.0);
    final userScale = (widget.state.fontSize / 24.0).clamp(0.82, 1.45);
    return (baseFit * userScale).clamp(17.0, 38.0);
  }

  Widget _buildTabletDoubleSpread(TumaColors c, int rightPageNum) {
    final leftPageNum = (rightPageNum + 1).clamp(1, 604);
    final rightAyahs = QuranRepository.instance.ayahsForPage(rightPageNum);
    final leftAyahs = QuranRepository.instance.ayahsForPage(leftPageNum);
    final bottomReserve = _isPlaying ? 142.0 : 88.0;
    final topReserve = widget.state.persona == PersonaMode.kids ? 116.0 : 66.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(22, topReserve, 22, bottomReserve),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final colWidth = (constraints.maxWidth - 46) / 2;
          final colHeight = constraints.maxHeight;
          final rightFit = _computeAdaptivePageFontSize(ayahs: rightAyahs, width: colWidth, height: colHeight);
          final leftFit = _computeAdaptivePageFontSize(ayahs: leftAyahs, width: colWidth, height: colHeight);
          // Match both facing pages to the same harmonious font size like a real printed Mushaf!
          final spreadFontSize = math.min(rightFit, leftFit);

          Widget buildColumn(List<AyahModel> ayahs, int pageNum) {
            return ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: colHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _buildFullPageContent(c, ayahs, fontSize: spreadFontSize),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Center(
                          child: Text(
                            TajweedParser.toArabicDigits(pageNum),
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.accentGold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Right Page (RTL first)
              Expanded(child: buildColumn(rightAyahs, rightPageNum)),
              // Subtle Book Spine Shadow Divider
              Container(
                width: 2,
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: c.borderSubtle,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              // Left Page
              Expanded(child: buildColumn(leftAyahs, leftPageNum)),
            ],
          );
        },
      ),
    );
  }

  List<Widget> _buildFullPageContent(TumaColors c, List<AyahModel> ayahs, {required double fontSize}) {
    final widgets = <Widget>[];
    final currentBuffer = <AyahModel>[];

    void flushBuffer() {
      if (currentBuffer.isEmpty) return;
      final copy = List<AyahModel>.from(currentBuffer);
      currentBuffer.clear();

      final spans = <InlineSpan>[];
      int cursor = 0;
      int? highlightStart;
      int? highlightEnd;

      final highlightedGlobal = _selectedAyah?.globalNumber ?? _activeAyahGlobal;
      for (final a in copy) {
        final isAct = a.globalNumber == highlightedGlobal;
        final recognizer = TapGestureRecognizer()..onTap = () => _onTapAyah(a);
        _recognizers.add(recognizer);

        if (isAct) highlightStart = cursor;

        final baseStyle = TextStyle(
          fontFamily: 'Amiri',
          fontSize: fontSize,
          height: 2.04,
          color: c.textPrimary,
          fontWeight: FontWeight.normal,
        );

        final parsed = TajweedParser.parse(
          a.rawTajweedText,
          colors: c,
          tajweedEnabled: widget.state.tajweedEnabled,
          baseStyle: baseStyle,
        );

        for (final sp in parsed) {
          final txt = sp.text ?? '';
          cursor += txt.length;
          spans.add(TextSpan(
            text: txt,
            style: sp.style,
            recognizer: recognizer,
          ));
        }

        final marker = ' ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾';
        cursor += marker.length;
        spans.add(TextSpan(
          text: marker,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: fontSize * 0.82,
            height: 2.04,
            color: c.accentGold,
            fontWeight: FontWeight.bold,
          ),
          recognizer: recognizer,
        ));

        // End highlight right at the closing ornament so it never bleeds into the next Ayah!
        if (isAct) highlightEnd = cursor;

        cursor += 1;
        spans.add(const TextSpan(text: ' '));
      }

      final fullSpan = TextSpan(children: spans);
      final highlightColor = _isRepeatPause
          ? c.accentGold.withValues(alpha: 0.19)
          : c.accentGold.withValues(alpha: 0.12);

      widgets.add(
        CustomPaint(
          painter: (highlightStart != null && highlightEnd != null)
              ? _RoundedAyahHighlightPainter(
                  textSpan: fullSpan,
                  startOffset: highlightStart,
                  endOffset: highlightEnd,
                  fillColor: highlightColor,
                )
              : null,
          child: Text.rich(
            fullSpan,
            textAlign: TextAlign.justify,
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }

    for (final a in ayahs) {
      if (a.numberInSurah == 1) {
        flushBuffer();
        widgets.add(_surahOrnamentBanner(c, a));
      }
      currentBuffer.add(a);
    }
    flushBuffer();
    return widgets;
  }

  Widget _surahOrnamentBanner(TumaColors c, AyahModel a) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            decoration: BoxDecoration(
              color: c.surfaceGold,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: c.accentGold.withValues(alpha: 0.75), width: 1.1),
            ),
            child: Text(
              '❖   ${TajweedParser.cleanArabicTitle(a.surahNameAr)}   ❖',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Amiri', fontSize: 20, fontWeight: FontWeight.bold, color: c.accentGold),
            ),
          ),
          if (a.surahNumber != 1 && a.surahNumber != 9)
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 6),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Amiri', fontSize: 21, fontWeight: FontWeight.normal, color: c.primary, height: 1.5),
              ),
            ),
        ],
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

  Widget _circleBtn(TumaColors c, IconData icon, VoidCallback onTap, {Color? bg, Color? iconColor, double size = 38, String? tooltip}) {
    final resolvedBg = bg == Colors.transparent
        ? Colors.transparent
        : (bg ?? c.surface).withValues(alpha: 0.96);
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: resolvedBg,
          shape: BoxShape.circle,
          border: bg == Colors.transparent ? null : Border.all(color: c.borderSubtle),
        ),
        child: Icon(icon, size: 19, color: iconColor ?? c.textPrimary),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip, child: btn) : btn;
  }
}

/// Paints smooth, modern, rounded highlight pills behind each line of the active Ayah
/// without breaking justified inline Mushaf flow or showing jagged rectangular edges.
class _RoundedAyahHighlightPainter extends CustomPainter {
  final TextSpan textSpan;
  final int startOffset;
  final int endOffset;
  final Color fillColor;

  _RoundedAyahHighlightPainter({
    required this.textSpan,
    required this.startOffset,
    required this.endOffset,
    required this.fillColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: textSpan,
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
    )..layout(minWidth: size.width, maxWidth: size.width);

    final boxes = tp.getBoxesForSelection(
      TextSelection(baseOffset: startOffset, extentOffset: endOffset),
    );
    if (boxes.isEmpty) return;

    // Merge multiple boxes on the same horizontal line into one clean pill per line
    final mergedLines = <Rect>[];
    for (final box in boxes) {
      final r = box.toRect();
      if (r.width <= 0 || r.height <= 0) continue;
      if (mergedLines.isNotEmpty && (mergedLines.last.top - r.top).abs() < r.height * 0.45) {
        final prev = mergedLines.removeLast();
        mergedLines.add(Rect.fromLTRB(
          math.min(prev.left, r.left),
          math.min(prev.top, r.top),
          math.max(prev.right, r.right),
          math.max(prev.bottom, r.bottom),
        ));
      } else {
        mergedLines.add(r);
      }
    }

    final fillPaint = Paint()..color = fillColor;

    for (final lineRect in mergedLines) {
      // Crisp horizontal bounds (zero bleed into adjacent Ayahs) + taller vertical capsule for tall Arabic harakat!
      final padded = Rect.fromLTRB(
        (lineRect.left + 0.5).clamp(0.0, size.width),
        lineRect.top - 2.5,
        (lineRect.right - 0.5).clamp(0.0, size.width),
        lineRect.bottom + 2.5,
      );
      final rrect = RRect.fromRectAndRadius(padded, const Radius.circular(11));
      canvas.drawRRect(rrect, fillPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoundedAyahHighlightPainter old) =>
      old.startOffset != startOffset ||
      old.endOffset != endOffset ||
      old.fillColor != fillColor ||
      old.textSpan != textSpan;
}
