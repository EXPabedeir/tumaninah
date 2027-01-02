import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../models/quran_models.dart';
import '../services/mutashabihat_service.dart';
import '../services/quran_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/islamic_mushaf_frame.dart';
import '../widgets/mushaf_study_sheets.dart';
import '../widgets/quran_search_sheet.dart';
import '../widgets/reciter_picker_sheet.dart';
import '../widgets/tuma_motion.dart';
import '../widgets/tuma_toast.dart';

class MushafScreen extends StatefulWidget {
  final AppState state;
  final ValueNotifier<int>? openBookmarksTrigger;
  const MushafScreen({super.key, required this.state, this.openBookmarksTrigger});

  @override
  State<MushafScreen> createState() => _MushafScreenState();
}

class _MushafScreenState extends State<MushafScreen> {
  late PageController _pageController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  int _currentPage = 1;
  late final ValueNotifier<int> _currentPageNotifier;
  int? _activeAyahGlobal; // Highlighted ayah during listening/repeat
  AyahModel? _selectedAyah; // Highlighted ayah when user taps to inspect/play/copy
  bool _isPlaying = false;
  bool _isRepeatPause = false; // True when it's "Your Turn — Repeat Ayah"
  int _currentRepeatStep = 1;
  bool _repeatModeEnabled = true;
  bool _showChrome = false; // Top bar floats smoothly on tap without ever resizing the Mushaf!
  bool _dockCollapsed = true; // Starts tucked cleanly into the bottom footer circle (zero jump!)
  bool _touchLocked = false; // Universal Touch-Lock so gliding finger won't select Ayahs
  bool _penMode = false; // Freehand persistent highlighter/pen annotation mode
  bool _penIsHighlighter = true; // true = wide translucent highlighter, false = crisp fine real pen
  Color _penBaseColor = const Color(0xFFC6A15B); // Gold default
  Color get _effectivePenColor =>
      _penIsHighlighter ? _penBaseColor.withValues(alpha: 0.34) : _penBaseColor.withValues(alpha: 0.94);
  double get _effectivePenWidth => _penIsHighlighter ? 15.0 : 2.6;
  List<Offset> _activeStroke = [];
  final TransformationController _zoomController = TransformationController();
  bool _isZoomed = false;
  final Map<String, String> _prefetchedAudioFiles = {};
  final Map<String, double> _exactLineWidthCache = {};
  Timer? _repeatTimer;
  final ValueNotifier<String?> _hizbBannerNotifier = ValueNotifier<String?>(null); // Zero-setState Hizb pill!
  Timer? _hizbBannerTimer;

  static const List<int> _ayahHighlightPalette = [
    0x33C6A15B, // Warm Gold
    0x2E1F5642, // Calm Emerald
    0x2E2B7CB8, // Soft Sky
    0x2EC4495A, // Gentle Rose
  ];

  @override
  void initState() {
    super.initState();
    _currentPage = widget.state.lastPage.clamp(1, 604);
    _currentPageNotifier = ValueNotifier<int>(_currentPage);
    _pageController = PageController(initialPage: _currentPage - 1);
    _zoomController.addListener(_onZoomChanged);

    _audioPlayer.onPlayerComplete.listen((_) {
      _handleAyahFinished();
    });
    widget.openBookmarksTrigger?.addListener(_onOpenBookmarksRequest);
  }

  void _onZoomChanged() {
    final scale = _zoomController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.03;
    if (zoomed != _isZoomed && mounted) {
      setState(() => _isZoomed = zoomed);
    }
  }

  void _resetZoom() {
    _zoomController.value = Matrix4.identity();
    if (_isZoomed) setState(() => _isZoomed = false);
  }

  void _onOpenBookmarksRequest() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _openSurahPicker(initialTab: 2);
    });
  }

  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    widget.openBookmarksTrigger?.removeListener(_onOpenBookmarksRequest);
    _zoomController.removeListener(_onZoomChanged);
    _zoomController.dispose();
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
    _repeatTimer?.cancel();
    _hizbBannerTimer?.cancel();
    _hizbBannerNotifier.dispose();
    _currentPageNotifier.dispose();
    _audioPlayer.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _onTapAyah(AyahModel ayah) {
    if (_touchLocked || _penMode) return;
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

  /// Returns true if [ayah] is the very first Ayah of a new Hizb Quarter (Rub').
  bool _isHizbQuarterStart(AyahModel ayah) {
    if (ayah.globalNumber <= 1) return false;
    final all = QuranRepository.instance.allAyahs;
    final idx = ayah.globalNumber - 1;
    if (idx <= 0 || idx >= all.length) return false;
    return all[idx].hizbQuarter != all[idx - 1].hizbQuarter;
  }

  /// Checks if [pageNum] introduces a new Hizb/Rub' landmark and shows a calm auto-dismissing toast.
  void _checkAndAnnounceHizbQuarter(int pageNum) {
    final pageAyahs = QuranRepository.instance.ayahsForPage(pageNum);
    for (final a in pageAyahs) {
      if (_isHizbQuarterStart(a)) {
        final hq = a.hizbQuarter;
        final hizbNum = ((hq - 1) ~/ 4) + 1;
        final rem = (hq - 1) % 4;
        final ar = widget.state.isAr;
        final String label;
        if (ar) {
          final hAr = TajweedParser.toArabicDigits(hizbNum);
          final jAr = TajweedParser.toArabicDigits(a.juz);
          label = switch (rem) {
            0 => '۞ بداية الحزب $hAr • الجزء $jAr',
            1 => '۞ ربع الحزب $hAr • الجزء $jAr',
            2 => '۞ نصف الحزب $hAr • الجزء $jAr',
            _ => '۞ ثلاثة أرباع الحزب $hAr • الجزء $jAr',
          };
        } else {
          label = switch (rem) {
            0 => '۞ Start of Hizb $hizbNum • Juz ${a.juz}',
            1 => '۞ 1/4 Hizb $hizbNum • Juz ${a.juz}',
            2 => '۞ 1/2 Hizb $hizbNum • Juz ${a.juz}',
            _ => '۞ 3/4 Hizb $hizbNum • Juz ${a.juz}',
          };
        }
        if (mounted) {
          _hizbBannerTimer?.cancel();
          _hizbBannerNotifier.value = label;
          _hizbBannerTimer = Timer(const Duration(milliseconds: 2400), () {
            if (mounted) _hizbBannerNotifier.value = null;
          });
        }
        return;
      }
    }
    if (_hizbBannerNotifier.value != null && mounted) {
      _hizbBannerTimer?.cancel();
      _hizbBannerNotifier.value = null;
    }
  }

  /// Pre-downloads the next Ayah's MP3 into system temp while the current Ayah plays
  /// so transitions between Ayahs are instantaneous and gapless.
  Future<void> _prefetchNextAyah(AyahModel current) async {
    if (kIsWeb) return;
    final all = QuranRepository.instance.allAyahs;
    final nextIdx = current.globalNumber; // globalNumber is 1-based, so index == next ayah
    if (nextIdx < 0 || nextIdx >= all.length) return;
    final nextAyah = all[nextIdx];
    final reciter = ReciterModel.byId(widget.state.reciterId);
    final url = reciter.audioUrlFor(nextAyah);
    if (_prefetchedAudioFiles.containsKey(url)) return;

    try {
      final resp = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));
      if (resp.statusCode == 200 && resp.bodyBytes.isNotEmpty) {
        final file = File('${Directory.systemTemp.path}${Platform.pathSeparator}tuma_${reciter.id}_${nextAyah.globalNumber}.mp3');
        await file.writeAsBytes(resp.bodyBytes, flush: false);
        _prefetchedAudioFiles[url] = file.path;
        // Keep temp cache bounded to last 12 ayahs
        if (_prefetchedAudioFiles.length > 12) {
          final oldestKey = _prefetchedAudioFiles.keys.first;
          final oldestPath = _prefetchedAudioFiles.remove(oldestKey);
          if (oldestPath != null) {
            File(oldestPath).delete().ignore();
          }
        }
      }
    } catch (_) {
      // Silent fallback to normal streaming if offline or slow
    }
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
    final url = reciter.audioUrlFor(ayah);
    setState(() {
      _activeAyahGlobal = ayah.globalNumber;
      _isPlaying = true;
      _isRepeatPause = false;
      _currentRepeatStep = repeatStep;
    });
    // Kick off background pre-fetch for the next Ayah immediately!
    _prefetchNextAyah(ayah);

    try {
      await _audioPlayer.stop();
      await _audioPlayer.setPlaybackRate(widget.state.playbackSpeed);
      final cachedPath = _prefetchedAudioFiles[url];
      if (!kIsWeb && cachedPath != null && await File(cachedPath).exists()) {
        await _audioPlayer.play(DeviceFileSource(cachedPath));
      } else {
        await _audioPlayer.play(UrlSource(url));
      }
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
    _currentPage = target;
    _currentPageNotifier.value = target;
    setState(() {});
    widget.state.setLastPage(target, silent: true);
    if (_pageController.hasClients) {
      _pageController.jumpToPage(target - 1);
    }
  }

  void _openSurahPicker({int initialTab = 0}) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final surahs = QuranRepository.instance.surahs;
    String query = '';
    int tab = initialTab; // 0 = Surahs, 1 = 30 Juz Grid, 2 = Bookmarks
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

                  // 1-Tap Jump to Smart Ayah / Word / Beginning-of-Ayah Search
                  InkWell(
                    onTap: () {
                      Navigator.pop(ctx);
                      _openAyahSearch();
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.surfaceEmerald.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.primary.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.manage_search_rounded, size: 19, color: c.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              ar ? 'البحث بكلمة أو بداية آية في القرآن كله...' : 'Search by word or Ayah opening...',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.primary),
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios_rounded, size: 13, color: c.primary),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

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

  void _openAyahSearch() {
    showQuranSearchSheet(
      context,
      isAr: widget.state.isAr,
      onSelectAyah: (ayah) {
        _jumpToPage(ayah.page);
        setState(() {
          _selectedAyah = ayah;
          _showChrome = true;
        });
      },
      onJumpToPage: _jumpToPage,
    );
  }

  void _openQuickSettings() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.82),
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => AnimatedBuilder(
        animation: widget.state,
        builder: (_, _) => SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Fixed Header with Drag Handle + Explicit Close (✕) Button
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99))),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const SizedBox(width: 36),
                        Expanded(
                          child: Text(
                            ar ? 'إعدادات القراءة والتجويد' : 'Reading & Tajweed Controls',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: c.textPrimary),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(ctx),
                          borderRadius: BorderRadius.circular(999),
                          child: Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                            child: Icon(Icons.close_rounded, size: 19, color: c.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: c.borderSubtle),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [

                // 6 Clean Font Size Presets (Exact Mushaf Fit + 2 Extra-Large sizes!) + Live Preview
                Text(ar ? 'حجم خط المصحف' : 'Mushaf Font Size', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 2.65,
                  children: [
                    (ar ? 'مصحف ١٠٠٪' : 'Mushaf Fit', 24.0),
                    (ar ? 'صغير' : 'Small', 20.0),
                    (ar ? 'كبير' : 'Large', 28.0),
                    (ar ? 'ضخم' : 'XL', 34.0),
                    (ar ? 'كبير جداً' : '2XL', 40.0),
                    (ar ? 'عملاق' : '3XL', 46.0),
                  ].map((preset) {
                    final sel = (widget.state.fontSize - preset.$2).abs() <= 1.8;
                    return InkWell(
                      onTap: () => widget.state.setFontSize(preset.$2),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sel ? c.primary : c.canvas,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: sel ? c.primary : c.borderSubtle),
                        ),
                        child: Text(
                          preset.$1,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: sel ? c.textOnPrimary : c.textPrimary),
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
                    'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: 'UthmanicHafs', fontSize: widget.state.fontSize.clamp(18, 42), color: c.primary, fontWeight: FontWeight.bold),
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

                // 3-Mode Tajweed Selector (Colored Only / Text Only / Colored + Text) + Color Legend
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: c.canvas, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.borderSubtle)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ar ? 'طريقة عرض أحكام التجويد' : 'Tajweed Display Mode',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5, color: c.textPrimary),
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
                        selected: {widget.state.tajweedMode},
                        onSelectionChanged: (s) => widget.state.setTajweedMode(s.first),
                      ),
                      if (widget.state.tajweedMode != TajweedDisplayMode.textOnly) ...[
                        const SizedBox(height: 10),
                        _tajweedLegendRow(c, ar),
                      ],
                      if (widget.state.tajweedMode != TajweedDisplayMode.coloredOnly) ...[
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ar ? 'ارتفاع أحكام التجويد المكتوبة' : 'Tajweed Labels Height',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.textSecondary),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '${widget.state.tajweedLabelOffset >= 0 ? '+' : ''}${widget.state.tajweedLabelOffset.round()}',
                                  style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.primary),
                                ),
                                if (widget.state.tajweedLabelOffset.abs() >= 0.5) ...[
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () => widget.state.setTajweedLabelOffset(0.0),
                                    child: Text(ar ? 'افتراضي' : 'Reset', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.accentGold)),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                        Slider(
                          value: widget.state.tajweedLabelOffset.clamp(-12.0, 12.0),
                          min: -12.0,
                          max: 12.0,
                          divisions: 24,
                          activeColor: c.primary,
                          inactiveColor: c.borderSubtle,
                          onChanged: (v) => widget.state.setTajweedLabelOffset(v),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Study & Memorization Helpers (Mutashabihat + Sticky Notes visibility)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: c.canvas, borderRadius: BorderRadius.circular(16), border: Border.all(color: c.borderSubtle)),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ar ? 'تذكرة المتشابهات' : 'Similar Ayahs (Mutashabihat)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        subtitle: Text(
                          ar ? 'إشارة لطيفة عند الآيات متشابهة البداية مع موضع الاختلاف' : 'Subtle badge on similar openings with point of difference',
                          style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                        ),
                        value: widget.state.showMutashabihat,
                        activeThumbColor: c.primary,
                        onChanged: (v) => widget.state.setShowMutashabihat(v),
                      ),
                      Divider(height: 1, color: c.borderSubtle),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(ar ? 'إظهار الملاحظات اللاصقة' : 'Show Sticky Notes', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
                        subtitle: Text(
                          ar ? 'إظهار علامة 📌 فوق الآيات التي سجّلت عليها ملاحظات' : 'Show 📌 markers on ayahs with saved personal notes',
                          style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                        ),
                        value: widget.state.showNotes,
                        activeThumbColor: c.primary,
                        onChanged: (v) => widget.state.setShowNotes(v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Modern Rounded Reciter Selector (16 Reciters!) + Repeat Count + Playback Speed
                Text(ar ? 'القارئ والتكرار وسرعة التلاوة' : 'Reciter, Repeat & Speed', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.textSecondary)),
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
                const SizedBox(height: 10),
                // Playback Speed (0.25x, 0.50x, 0.75x, 1.0x — slow-down only, never speed up Quran!)
                Row(
                  children: [0.25, 0.50, 0.75, 1.0].map((spd) {
                    final sel = (widget.state.playbackSpeed - spd).abs() < 0.01;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: InkWell(
                          onTap: () async {
                            widget.state.setPlaybackSpeed(spd);
                            if (_isPlaying) {
                              await _audioPlayer.setPlaybackRate(spd);
                            }
                          },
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

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final isTabletLandscape = MediaQuery.of(context).size.width >= 880;
    final pageAyahs = QuranRepository.instance.ayahsForPage(_currentPage);

    return Scaffold(
      backgroundColor: c.canvas,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            // High-Performance 2.5-Page Pre-Cached Mushaf Viewport!
            // Pre-builds & GPU-rasterizes 2–3 pages ahead and behind on every device (60Hz & 120Hz)
            // with ZERO InteractiveViewer gesture-arena lag during horizontal page swiping!
            GestureDetector(
              onTap: () {
                if (!_penMode && !_touchLocked) {
                  setState(() => _showChrome = !_showChrome);
                }
              },
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollEndNotification &&
                        _pageController.hasClients &&
                        _pageController.position.haveDimensions) {
                      final newIdx = (_pageController.page ?? 0).round().clamp(0, 603);
                      final newPage = newIdx + 1;
                      if (newPage != _currentPage) {
                        _currentPage = newPage;
                        _currentPageNotifier.value = newPage;
                        widget.state.setLastPage(newPage, silent: true);
                        if (_selectedAyah != null) {
                          setState(() => _selectedAyah = null);
                        }
                        if (_recognizers.length > 180) {
                          for (final r in _recognizers.take(_recognizers.length - 90)) {
                            r.dispose();
                          }
                          _recognizers.removeRange(0, _recognizers.length - 90);
                        }
                        _checkAndAnnounceHizbQuarter(newPage);
                      }
                    }
                    return false;
                  },
                  child: Scrollable(
                    axisDirection: AxisDirection.left, // Natural RTL book swipe
                    controller: _pageController,
                    physics: (_isZoomed || _penMode)
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),
                    viewportBuilder: (ctx, position) => Viewport(
                      axisDirection: AxisDirection.left,
                      offset: position,
                      cacheExtent: 2.5,
                      cacheExtentStyle: CacheExtentStyle.viewport,
                      slivers: [
                        SliverFillViewport(
                          delegate: SliverChildBuilderDelegate(
                            (_, idx) {
                              final pageNum = idx + 1;
                              return RepaintBoundary(
                                key: ValueKey('mushaf_pg_$pageNum'),
                                child: InteractiveViewer(
                                  transformationController: pageNum == _currentPage ? _zoomController : null,
                                  minScale: 1.0,
                                  maxScale: 2.6,
                                  panEnabled: _isZoomed && !_penMode,
                                  scaleEnabled: !_penMode,
                                  child: (isTabletLandscape && widget.state.mushafViewMode == MushafViewMode.fullPage)
                                      ? _buildTabletDoubleSpread(c, pageNum)
                                      : _buildSinglePage(c, pageNum),
                                ),
                              );
                            },
                            childCount: 604,
                            addAutomaticKeepAlives: false,
                            addRepaintBoundaries: false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Slim Top Floating Bar — listens ONLY to _currentPageNotifier so swiping NEVER rebuilds PageView!
            Positioned(
              top: 20,
              left: 24,
              right: 24,
              child: IgnorePointer(
                ignoring: !_showChrome,
                child: AnimatedOpacity(
                  opacity: _showChrome ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 180),
                  child: ValueListenableBuilder<int>(
                    valueListenable: _currentPageNotifier,
                    builder: (_, activePage, _) {
                      final topAyahs = QuranRepository.instance.ayahsForPage(activePage);
                      final topFirst = topAyahs.isNotEmpty ? topAyahs.first : null;
                      final topBookmarked = widget.state.bookmarkedPages.contains(activePage);
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: SizedBox(
                            height: 34,
                            child: Row(
                              children: [
                                InkWell(
                                  onTap: _openSurahPicker,
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    height: 34,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: c.surface.withValues(alpha: 0.96),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: c.borderSubtle),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.format_list_bulleted_rounded, size: 15, color: c.primary),
                                        const SizedBox(width: 4),
                                        Text(
                                          ar ? 'الفهرس' : 'Index',
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Center(
                                    child: InkWell(
                                      onTap: _openSurahPicker,
                                      borderRadius: BorderRadius.circular(999),
                                      child: Container(
                                        height: 34,
                                        padding: const EdgeInsets.symmetric(horizontal: 12),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: c.surface.withValues(alpha: 0.96),
                                          borderRadius: BorderRadius.circular(999),
                                          border: Border.all(color: c.borderSubtle),
                                        ),
                                        child: Text(
                                          topFirst != null
                                              ? (ar
                                                  ? '${TajweedParser.cleanArabicTitle(topFirst.surahNameAr)} • ص ${TajweedParser.toArabicDigits(activePage)}'
                                                  : '${topFirst.surahNameEn} • p. $activePage')
                                              : (ar ? 'المصحف' : 'Mushaf'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.textPrimary),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _circleBtn(
                                  c,
                                  Icons.search_rounded,
                                  _openAyahSearch,
                                  iconColor: c.primary,
                                  size: 34,
                                  tooltip: ar ? 'بحث في الآيات' : 'Search Ayahs',
                                ),
                                const SizedBox(width: 5),
                                _circleBtn(
                                  c,
                                  topBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                                  () => widget.state.toggleBookmark(activePage),
                                  iconColor: topBookmarked ? c.accentGold : c.textPrimary,
                                  size: 34,
                                ),
                                const SizedBox(width: 5),
                                _circleBtn(c, Icons.tune_rounded, _openQuickSettings, size: 34),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // 1-Tap Zoom Reset Pill when user has pinched-to-zoom
            if (_isZoomed)
              Positioned(
                top: 66,
                left: 0,
                right: 0,
                child: Center(
                  child: InkWell(
                    onTap: _resetZoom,
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: c.primary.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 12)],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.zoom_out_map_rounded, size: 15, color: c.textOnPrimary),
                          const SizedBox(width: 6),
                          Text(
                            ar ? 'إعادة ضبط التكبير ١٠٠٪' : 'Reset Zoom 100%',
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.textOnPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            // Floating Pen / Highlighter Palette Bar (replaces the bottom dock cleanly at bottom: 14!)
            if (_penMode)
              Positioned(
                bottom: 14,
                left: 12,
                right: 12,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: c.surface.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(color: c.primary.withValues(alpha: 0.5), width: 1.3),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 18)],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Row 1: Highlighter vs Fine Real Pen Mode + Undo / Clear / Done
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => setState(() => _penIsHighlighter = true),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: _penIsHighlighter ? c.primary : c.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.border_color_rounded, size: 13, color: _penIsHighlighter ? c.textOnPrimary : c.textPrimary),
                                        const SizedBox(width: 4),
                                        Text(
                                          ar ? 'تظليل' : 'Highlight',
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: _penIsHighlighter ? c.textOnPrimary : c.textPrimary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                InkWell(
                                  onTap: () => setState(() => _penIsHighlighter = false),
                                  borderRadius: BorderRadius.circular(999),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: !_penIsHighlighter ? c.primary : c.surfaceSubtle,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.edit_rounded, size: 13, color: !_penIsHighlighter ? c.textOnPrimary : c.textPrimary),
                                        const SizedBox(width: 4),
                                        Text(
                                          ar ? 'قلم كتابة' : 'Fine Pen',
                                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: !_penIsHighlighter ? c.textOnPrimary : c.textPrimary),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _circleBtn(
                                  c,
                                  Icons.undo_rounded,
                                  () => widget.state.undoPageInkStroke(_currentPage),
                                  size: 32,
                                  tooltip: ar ? 'تراجع' : 'Undo',
                                ),
                                const SizedBox(width: 4),
                                _circleBtn(
                                  c,
                                  Icons.delete_sweep_rounded,
                                  () => widget.state.clearPageInkStrokes(_currentPage),
                                  iconColor: c.danger,
                                  size: 32,
                                  tooltip: ar ? 'مسح الصفحة' : 'Clear page',
                                ),
                                const SizedBox(width: 6),
                                FilledButton(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: c.primary,
                                    foregroundColor: c.textOnPrimary,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                                  ),
                                  onPressed: () => setState(() => _penMode = false),
                                  child: Text(ar ? 'تم' : 'Done', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            // Row 2: 5 Calm Ink / Highlighter Colors
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Color(0xFFC6A15B), // Gold
                                const Color(0xFF1F5642), // Emerald
                                const Color(0xFF2B7CB8), // Royal Blue
                                const Color(0xFFC4495A), // Crimson
                                const Color(0xFF1E2924), // Deep Ink
                              ].map((col) {
                                final sel = _penBaseColor.toARGB32() == col.toARGB32();
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  child: InkWell(
                                    onTap: () => setState(() => _penBaseColor = col),
                                    borderRadius: BorderRadius.circular(999),
                                    child: Container(
                                      width: 26,
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: col,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: sel ? c.textPrimary : c.borderSubtle,
                                          width: sel ? 2.4 : 1,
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
                ),
              ),

            // Simplified, Airy Selected Ayah Action Bar (replaces the bottom dock cleanly at bottom: 14!)
            if (_selectedAyah != null && _showChrome && !_penMode)
              Positioned(
                bottom: 14,
                left: 14,
                right: 14,
                child: Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: c.surface.withValues(alpha: 0.95),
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
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                              decoration: BoxDecoration(
                                color: c.surfaceGold,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                ar
                                    ? 'آية ${TajweedParser.toArabicDigits(_selectedAyah!.numberInSurah)}'
                                    : 'Ayah ${_selectedAyah!.numberInSurah}',
                                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.accentGold),
                              ),
                            ),
                            const SizedBox(width: 6),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: c.primary,
                                foregroundColor: c.textOnPrimary,
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                              ),
                              onPressed: () => _startPlaybackWithFirstTimeCheck(_selectedAyah!),
                              icon: const Icon(Icons.play_arrow_rounded, size: 16),
                              label: Text(ar ? 'تشغيل' : 'Play', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 6),
                            // Single-Word Repeat
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                final target = _selectedAyah!;
                                _stopAudio();
                                showWordByWordSheet(context: context, ayah: target, state: widget.state);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(999)),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.record_voice_over_rounded, size: 14, color: c.primary),
                                    const SizedBox(width: 4),
                                    Text(ar ? 'كلمة' : 'Word', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.primary)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 5),
                            // Sticky Note
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () {
                                final target = _selectedAyah!;
                                showStickyNoteDialog(context: context, ayah: target, state: widget.state);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: widget.state.ayahNotes.containsKey(_selectedAyah!.globalNumber) ? c.surfaceGold : c.surfaceSubtle,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.sticky_note_2_rounded,
                                  size: 16,
                                  color: widget.state.ayahNotes.containsKey(_selectedAyah!.globalNumber) ? c.accentGold : c.textPrimary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            // Clean Overflow Menu for Highlight / Mutashabihat / Copy (Zero Clutter!)
                            PopupMenuButton<String>(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              color: c.surface,
                              onSelected: (choice) {
                                final target = _selectedAyah;
                                if (target == null) return;
                                if (choice == 'highlight') {
                                  final id = target.globalNumber;
                                  final cur = widget.state.ayahHighlights[id];
                                  if (cur == null) {
                                    widget.state.setAyahHighlight(id, _ayahHighlightPalette.first);
                                  } else {
                                    final nextIdx = _ayahHighlightPalette.indexOf(cur) + 1;
                                    widget.state.setAyahHighlight(
                                      id,
                                      nextIdx >= _ayahHighlightPalette.length ? null : _ayahHighlightPalette[nextIdx],
                                    );
                                  }
                                } else if (choice == 'mutashabihat') {
                                  showMutashabihatDialog(
                                    context: context,
                                    ayah: target,
                                    matches: MutashabihatService.instance.matchesFor(target),
                                    state: widget.state,
                                    onJumpToPage: _jumpToPage,
                                  );
                                } else if (choice == 'copy') {
                                  final clean = TajweedParser.stripTags(target.rawTajweedText);
                                  final surah = TajweedParser.cleanArabicTitle(target.surahNameAr);
                                  Clipboard.setData(ClipboardData(text: '﴿$clean﴾ [$surah: ${target.numberInSurah}]'));
                                  setState(() => _selectedAyah = null);
                                  TumaToast.show(context, ar ? 'تم نسخ الآية بنجاح ✓' : 'Ayah copied ✓', icon: Icons.copy_rounded);
                                }
                              },
                              itemBuilder: (_) => [
                                PopupMenuItem(
                                  value: 'highlight',
                                  child: Row(
                                    children: [
                                      Icon(Icons.border_color_rounded, size: 17, color: c.accentGold),
                                      const SizedBox(width: 8),
                                      Text(ar ? 'تظليل الآية / تغيير اللون' : 'Highlight Ayah'),
                                    ],
                                  ),
                                ),
                                if (MutashabihatService.instance.hasMatches(_selectedAyah!))
                                  PopupMenuItem(
                                    value: 'mutashabihat',
                                    child: Row(
                                      children: [
                                        Icon(Icons.compare_arrows_rounded, size: 17, color: c.primary),
                                        const SizedBox(width: 8),
                                        Text(ar ? 'تذكرة المتشابهات' : 'Similar Ayahs'),
                                      ],
                                    ),
                                  ),
                                PopupMenuItem(
                                  value: 'copy',
                                  child: Row(
                                    children: [
                                      Icon(Icons.copy_rounded, size: 17, color: c.textPrimary),
                                      const SizedBox(width: 8),
                                      Text(ar ? 'نسخ الآية' : 'Copy Ayah'),
                                    ],
                                  ),
                                ),
                              ],
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                                child: Icon(Icons.more_horiz_rounded, size: 16, color: c.textPrimary),
                              ),
                            ),
                            const SizedBox(width: 4),
                            InkWell(
                              borderRadius: BorderRadius.circular(999),
                              onTap: () => setState(() => _selectedAyah = null),
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                                child: Icon(Icons.close_rounded, size: 15, color: c.textSecondary),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // Floating Compact Bottom Controls (Collapsed Orb OR Expanded Dock) — floats cleanly without locking into the page border!
            if (!_penMode && _selectedAyah == null)
              Positioned(
                bottom: 14,
                left: 18,
                right: 18,
                child: IgnorePointer(
                  ignoring: !_showChrome && !_isPlaying,
                  child: AnimatedOpacity(
                    opacity: (_showChrome || _isPlaying) ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: _dockCollapsed
                            ? Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Floating Play / Stop Orb
                                  InkWell(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      if (_isPlaying) {
                                        _stopAudio();
                                      } else if (pageAyahs.isNotEmpty) {
                                        _startPlaybackWithFirstTimeCheck(pageAyahs.first);
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(999),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                        child: Container(
                                          width: 38,
                                          height: 38,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: (_isPlaying ? c.danger : c.primary).withValues(alpha: 0.90),
                                            shape: BoxShape.circle,
                                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.14), blurRadius: 10, offset: const Offset(0, 3))],
                                          ),
                                          child: Icon(
                                            _isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
                                            size: 20,
                                            color: c.textOnPrimary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Floating Live Audio/Speed Pill while playing
                                  if (_isPlaying)
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: (_isRepeatPause ? c.surfaceGold : c.surface).withValues(alpha: 0.92),
                                            borderRadius: BorderRadius.circular(999),
                                            border: Border.all(color: (_isRepeatPause ? c.accentGold : c.primary).withValues(alpha: 0.45)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                _isRepeatPause ? Icons.mic_rounded : Icons.volume_up_rounded,
                                                size: 13,
                                                color: _isRepeatPause ? c.accentGold : c.primary,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                widget.state.repeatCount == 0
                                                    ? (ar ? 'جاري التلاوة' : 'Reciting')
                                                    : (_isRepeatPause
                                                        ? (ar
                                                            ? 'ردّد • ${TajweedParser.toArabicDigits(_currentRepeatStep)}/${TajweedParser.toArabicDigits(widget.state.repeatCount)}'
                                                            : 'Repeat $_currentRepeatStep/${widget.state.repeatCount}')
                                                        : (ar
                                                            ? '${TajweedParser.toArabicDigits(_currentRepeatStep)}/${TajweedParser.toArabicDigits(widget.state.repeatCount)}'
                                                            : '$_currentRepeatStep/${widget.state.repeatCount}')),
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                  color: _isRepeatPause ? c.accentGold : c.primary,
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              InkWell(
                                                borderRadius: BorderRadius.circular(999),
                                                onTap: () async {
                                                  const speeds = [1.0, 0.75, 0.50, 0.25];
                                                  final curIdx = speeds.indexWhere((s) => (s - widget.state.playbackSpeed).abs() < 0.01);
                                                  final nextSpd = speeds[(curIdx + 1) % speeds.length];
                                                  widget.state.setPlaybackSpeed(nextSpd);
                                                  await _audioPlayer.setPlaybackRate(nextSpd);
                                                },
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                                  decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(999)),
                                                  child: Text(
                                                    '${widget.state.playbackSpeed}×',
                                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: c.primary),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  // Floating Tools / Expand Dock Orb
                                  InkWell(
                                    onTap: () {
                                      HapticFeedback.selectionClick();
                                      setState(() {
                                        _dockCollapsed = false;
                                        _showChrome = true;
                                      });
                                    },
                                    borderRadius: BorderRadius.circular(999),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(999),
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                        child: Container(
                                          width: 38,
                                          height: 38,
                                          alignment: Alignment.center,
                                          decoration: BoxDecoration(
                                            color: (_touchLocked ? c.surfaceGold : c.surface).withValues(alpha: 0.92),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: (_touchLocked ? c.accentGold : c.borderStrong).withValues(alpha: 0.7)),
                                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 10, offset: const Offset(0, 3))],
                                          ),
                                          child: Icon(
                                            _touchLocked ? Icons.lock_rounded : Icons.tune_rounded,
                                            size: 18,
                                            color: _touchLocked ? c.accentGold : c.primary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : ClipRRect(
                                borderRadius: BorderRadius.circular(999),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                                  child: Container(
                                    height: 40,
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: 6),
                                    decoration: BoxDecoration(
                                      color: c.surface.withValues(alpha: 0.95),
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(color: c.accentGold.withValues(alpha: 0.55), width: 1.1),
                                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4))],
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        _circleBtn(
                                          c,
                                          _touchLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                                          () {
                                            HapticFeedback.selectionClick();
                                            setState(() {
                                              _touchLocked = !_touchLocked;
                                              if (_touchLocked) {
                                                _selectedAyah = null;
                                                _penMode = false;
                                              }
                                            });
                                            TumaToast.show(
                                              context,
                                              _touchLocked
                                                  ? (ar ? 'تم قفل اللمس — تتبع الآيات بيدك بحرية 🔒' : 'Touch locked — trace ayahs freely 🔒')
                                                  : (ar ? 'تم فتح اللمس 🔓' : 'Touch unlocked 🔓'),
                                              icon: _touchLocked ? Icons.lock_rounded : Icons.lock_open_rounded,
                                            );
                                          },
                                          bg: _touchLocked ? c.surfaceGold : Colors.transparent,
                                          iconColor: _touchLocked ? c.accentGold : c.textSecondary,
                                          size: 32,
                                          tooltip: ar ? 'قفل اللمس' : 'Touch Lock',
                                        ),
                                        _circleBtn(
                                          c,
                                          Icons.draw_rounded,
                                          () {
                                            HapticFeedback.selectionClick();
                                            setState(() {
                                              _penMode = true;
                                              _touchLocked = false;
                                              _selectedAyah = null;
                                            });
                                          },
                                          bg: Colors.transparent,
                                          iconColor: c.textSecondary,
                                          size: 32,
                                          tooltip: ar ? 'القلم والتظليل' : 'Pen & Highlighter',
                                        ),
                                        TumaPressable(
                                          onTap: () {
                                            if (_isPlaying) {
                                              _stopAudio();
                                            } else if (pageAyahs.isNotEmpty) {
                                              _startPlaybackWithFirstTimeCheck(pageAyahs.first);
                                            }
                                          },
                                          child: Container(
                                            width: 32,
                                            height: 32,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: _isPlaying ? c.danger : c.primary,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(_isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded, color: c.textOnPrimary, size: 19),
                                          ),
                                        ),
                                        TumaPressable(
                                          onTap: () {
                                            const steps = [24.0, 28.0, 34.0, 40.0, 46.0];
                                            final next = steps.firstWhere((s) => s > widget.state.fontSize + 1.0, orElse: () => 24.0);
                                            widget.state.setFontSize(next);
                                          },
                                          child: Container(
                                            width: 32,
                                            height: 32,
                                            alignment: Alignment.center,
                                            decoration: BoxDecoration(
                                              color: c.surfaceSubtle.withValues(alpha: 0.75),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Text('أ+', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.primary)),
                                          ),
                                        ),
                                        _circleBtn(
                                          c,
                                          widget.state.mushafViewMode == MushafViewMode.fullPage ? Icons.view_agenda_outlined : Icons.menu_book_rounded,
                                          () => widget.state.setMushafViewMode(
                                            widget.state.mushafViewMode == MushafViewMode.fullPage ? MushafViewMode.verseByVerse : MushafViewMode.fullPage,
                                          ),
                                          bg: Colors.transparent,
                                          size: 32,
                                        ),
                                        _circleBtn(
                                          c,
                                          Icons.close_rounded,
                                          () => setState(() => _dockCollapsed = true),
                                          bg: c.surfaceSubtle.withValues(alpha: 0.75),
                                          iconColor: c.textSecondary,
                                          size: 30,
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
                child: IslamicAyahCardFrame(
                  isActive: isAct,
                  isRepeatPause: _isRepeatPause,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _applyFontHeightStretch(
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
                                  fontFamily: widget.state.mushafFontFamily,
                                  fontSize: widget.state.fontSize,
                                  height: 1.95,
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text: '  ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾',
                                style: TextStyle(
                                  fontFamily: 'UthmanicHafs',
                                  fontSize: widget.state.fontSize * 0.85,
                                  color: c.accentGold,
                                  fontWeight: FontWeight.bold,
                                ),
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
          );
        },
      );
    }

    // Authentic Adaptive Full-Page Mushaf Layout inside a Luxury Printed Mushaf Double Frame!
    // CONSTANT 6px padding -> The Mushaf page NEVER shrinks, grows, or jumps when toggling menus!
    const bottomPad = 6.0;
    const topPad = 6.0;
    final ar = widget.state.isAr;
    final firstAyah = ayahs.isNotEmpty ? ayahs.first : null;
    final pageNotesAyahs = widget.state.showNotes
        ? ayahs.where((a) => widget.state.ayahNotes.containsKey(a.globalNumber)).toList()
        : const <AyahModel>[];
    final pageMutashabihatAyahs = widget.state.showMutashabihat
        ? ayahs.where((a) => MutashabihatService.instance.hasMatches(a)).toList()
        : const <AyahModel>[];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isLandscape = constraints.maxWidth > constraints.maxHeight;
        final usableHeight = math.max(220.0, constraints.maxHeight - topPad - bottomPad);
        final pageLines = QuranRepository.instance.linesForPage(pageNum);
        final useExact15Line = (widget.state.fontSize - 24.0).abs() <= 0.5 && pageLines.isNotEmpty;
        // Portrait: fit all 15 lines inside one screen height (zero scroll).
        // Landscape: fit to FULL screen width with big crisp text + smooth vertical scroll!
        final fitVerticalToScreen = useExact15Line && !isLandscape;
        final isOpeningSpread = pageNum == 1 || pageNum == 2;
        final useOrnateFrame = isOpeningSpread || widget.state.showOrnateBorder;
        final frameMaxWidth = isLandscape ? math.min(constraints.maxWidth - 16, 940.0) : 680.0;
        final horizontalFrameInset = isOpeningSpread ? 56.0 : (useOrnateFrame ? 38.0 : 12.0);
        final outerHPad = isLandscape ? 8.0 : (useOrnateFrame ? 2.0 : 0.0);
        final contentWidth = math.max(200.0, math.min(constraints.maxWidth - (outerHPad * 2) - horizontalFrameInset, frameMaxWidth - horizontalFrameInset)).toDouble();
        final contentHeight = math.max(220.0, usableHeight - (useOrnateFrame ? 36.0 : 30.0));
        final fitSize = useExact15Line
            ? (isLandscape
                // Landscape: size purely by width so every line is BIG & fills edge-to-edge!
                ? (contentWidth / 17.5).clamp(26.0, 40.0)
                // Portrait: edge-to-edge generous sizing matching printed Madinah Mushaf readability!
                : (contentWidth / (useOrnateFrame ? 13.8 : 13.0)).clamp(21.5, 34.0))
            : _computeAdaptivePageFontSize(
                ayahs: ayahs,
                width: contentWidth,
                height: isLandscape ? math.max(contentHeight, 560.0) : contentHeight,
              );
        final savedStrokes = widget.state.pageInkStrokes[pageNum] ?? const [];

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: frameMaxWidth),
            child: SingleChildScrollView(
              physics: (_penMode || fitVerticalToScreen) ? const NeverScrollableScrollPhysics() : const ClampingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(outerHPad, useOrnateFrame ? topPad : 2.0, outerHPad, useOrnateFrame ? bottomPad : 2.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: usableHeight,
                  maxHeight: fitVerticalToScreen ? usableHeight : double.infinity,
                ),
                child: LayoutBuilder(
                  builder: (frameCtx, frameConstraints) {
                    final pageBodyColumn = Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Slim Top Header Zone: fades cleanly when Top Floating Bar opens (zero clash!)
                        if (firstAyah != null)
                          SizedBox(
                            height: useOrnateFrame ? 34 : 30,
                            child: AnimatedOpacity(
                              opacity: _showChrome ? 0.0 : 1.0,
                              duration: const Duration(milliseconds: 160),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: Row(
                                        children: [
                                          Text(
                                            ar
                                                ? TajweedParser.cleanArabicTitle(firstAyah.surahNameAr)
                                                : firstAyah.surahNameEn,
                                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.primary),
                                          ),
                                          Expanded(
                                            child: Center(
                                              child: ValueListenableBuilder<String?>(
                                                valueListenable: _hizbBannerNotifier,
                                                builder: (_, hizbText, _) => SingleChildScrollView(
                                                  scrollDirection: Axis.horizontal,
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      if (!useOrnateFrame) ...[
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1.5),
                                                          decoration: BoxDecoration(
                                                            color: c.surfaceEmerald,
                                                            borderRadius: BorderRadius.circular(999),
                                                            border: Border.all(color: c.primary.withValues(alpha: 0.3)),
                                                          ),
                                                          child: Text(
                                                            ar
                                                                ? '📖 ${TajweedParser.toArabicDigits(pageNum)}'
                                                                : '📖 $pageNum',
                                                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c.primary),
                                                          ),
                                                        ),
                                                        if (hizbText != null || pageMutashabihatAyahs.isNotEmpty || pageNotesAyahs.isNotEmpty)
                                                          const SizedBox(width: 5),
                                                      ],
                                                      if (hizbText != null && pageNum == _currentPage)
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                                                          decoration: BoxDecoration(
                                                            color: c.surfaceGold,
                                                            borderRadius: BorderRadius.circular(999),
                                                            border: Border.all(color: c.accentGold.withValues(alpha: 0.45)),
                                                          ),
                                                          child: Text(
                                                            hizbText,
                                                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: c.accentGold),
                                                          ),
                                                        )
                                                      else ...[
                                                        if (pageMutashabihatAyahs.isNotEmpty)
                                                          InkWell(
                                                            onTap: () {
                                                              final firstMatchAyah = pageMutashabihatAyahs.first;
                                                              showMutashabihatDialog(
                                                                context: context,
                                                                ayah: firstMatchAyah,
                                                                matches: MutashabihatService.instance.matchesFor(firstMatchAyah),
                                                                state: widget.state,
                                                                onJumpToPage: _jumpToPage,
                                                              );
                                                            },
                                                            borderRadius: BorderRadius.circular(999),
                                                            child: Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                                                              decoration: BoxDecoration(
                                                                color: c.surfaceEmerald,
                                                                borderRadius: BorderRadius.circular(999),
                                                                border: Border.all(color: c.primary.withValues(alpha: 0.35)),
                                                              ),
                                                              child: Row(
                                                                mainAxisSize: MainAxisSize.min,
                                                                children: [
                                                                  Icon(Icons.compare_arrows_rounded, size: 10.5, color: c.primary),
                                                                  const SizedBox(width: 3),
                                                                  Text(
                                                                    ar
                                                                        ? 'متشابهات (${TajweedParser.toArabicDigits(pageMutashabihatAyahs.length)})'
                                                                        : 'Similar (${pageMutashabihatAyahs.length})',
                                                                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: c.primary),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        if (pageNotesAyahs.isNotEmpty) ...[
                                                          if (pageMutashabihatAyahs.isNotEmpty) const SizedBox(width: 4),
                                                          InkWell(
                                                            onTap: () => showPageNotesSheet(
                                                              context: context,
                                                              pageNum: pageNum,
                                                              pageAyahs: ayahs,
                                                              state: widget.state,
                                                              onJumpToAyah: (targetAyah) {
                                                                if (targetAyah.page != _currentPage) {
                                                                  _jumpToPage(targetAyah.page);
                                                                }
                                                                setState(() {
                                                                  _selectedAyah = targetAyah;
                                                                  _showChrome = true;
                                                                });
                                                              },
                                                            ),
                                                            borderRadius: BorderRadius.circular(999),
                                                            child: Container(
                                                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
                                                              decoration: BoxDecoration(
                                                                color: c.surfaceGold,
                                                                borderRadius: BorderRadius.circular(999),
                                                                border: Border.all(color: c.accentGold.withValues(alpha: 0.45)),
                                                              ),
                                                              child: Row(
                                                                mainAxisSize: MainAxisSize.min,
                                                                children: [
                                                                  Icon(Icons.sticky_note_2_rounded, size: 10.5, color: c.accentGold),
                                                                  const SizedBox(width: 3),
                                                                  Text(
                                                                    ar
                                                                        ? 'ملاحظات (${TajweedParser.toArabicDigits(pageNotesAyahs.length)})'
                                                                        : 'Notes (${pageNotesAyahs.length})',
                                                                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: c.accentGold),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          Text(
                                            ar
                                                ? 'الجزء ${TajweedParser.toArabicDigits(firstAyah.juz)} • الحزب ${TajweedParser.toArabicDigits(((firstAyah.hizbQuarter - 1) ~/ 4) + 1)}'
                                                : 'Juz ${firstAyah.juz} • Hizb ${((firstAyah.hizbQuarter - 1) ~/ 4) + 1}',
                                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: c.textSecondary),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (!useOrnateFrame)
                                    Container(
                                      height: 1.2,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            c.primary.withValues(alpha: 0.08),
                                            c.primary.withValues(alpha: 0.42),
                                            c.accentGold.withValues(alpha: 0.5),
                                            c.primary.withValues(alpha: 0.42),
                                            c.primary.withValues(alpha: 0.08),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),

                                if (isOpeningSpread && fitVerticalToScreen)
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        IslamicOpeningPanel(
                                          title: pageNum == 1 ? 'سورة الفاتحة' : 'سورة البقرة',
                                          subtitle: pageNum == 1 ? 'مكية • آياتها سبع' : 'مدنية • آياتها ٢٨٦',
                                          height: (contentHeight * 0.17).clamp(72.0, 108.0),
                                        ),
                                        const SizedBox(height: 8),
                                        Expanded(
                                          child: IslamicOpeningCenterFrame(
                                            child: Center(
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                                children: [
                                                  if (pageNum == 2)
                                                    Padding(
                                                      padding: const EdgeInsets.only(bottom: 8),
                                                      child: Text(
                                                        'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
                                                        textAlign: TextAlign.center,
                                                        style: TextStyle(
                                                          fontFamily: 'UthmanicHafs',
                                                          fontSize: 21,
                                                          fontWeight: FontWeight.w700,
                                                          color: c.primary,
                                                        ),
                                                      ),
                                                    ),
                                                  ..._buildExact15LineMushafContent(
                                                    c,
                                                    pageLines: pageLines,
                                                    fontSize: (fitSize * 1.05).clamp(20.0, 28.0),
                                                    availableWidth: contentWidth - 28,
                                                    availableHeight: contentHeight * 0.56,
                                                    expandLines: false,
                                                    skipSurahBanner: true,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        IslamicOpeningPanel(
                                          title: pageNum == 1 ? 'فاتحة الكتاب' : 'الجزء الأول',
                                          subtitle: pageNum == 1 ? 'السبع المثاني والقرآن العظيم' : 'المصحف الشريف • طمأنينة',
                                          height: (contentHeight * 0.16).clamp(68.0, 100.0),
                                        ),
                                      ],
                                    ),
                                  )
                                else if (fitVerticalToScreen)
                                  Expanded(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: _buildExact15LineMushafContent(
                                        c,
                                        pageLines: pageLines,
                                        fontSize: fitSize,
                                        availableWidth: contentWidth,
                                        availableHeight: contentHeight,
                                        expandLines: true,
                                      ),
                                    ),
                                  )
                                else if (useExact15Line)
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: _buildExact15LineMushafContent(
                                      c,
                                      pageLines: pageLines,
                                      fontSize: fitSize,
                                      availableWidth: contentWidth,
                                      availableHeight: contentHeight,
                                      expandLines: false,
                                    ),
                                  )
                                else
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: _buildFullPageContent(c, ayahs, fontSize: fitSize),
                                  ),
                              ],
                            );

                    return Stack(
                      children: [
                        if (useOrnateFrame)
                          IslamicMushafPageFrame(
                            isOpeningSpread: isOpeningSpread,
                            child: pageBodyColumn,
                          )
                        else
                          Padding(
                            padding: const EdgeInsets.fromLTRB(6, 2, 6, 4),
                            child: pageBodyColumn,
                          ),

                        // Classic Printed Mushaf Page Medallion embedded RIGHT ON the bottom ornate border!
                        if (useOrnateFrame)
                          Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: IgnorePointer(
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 1.5),
                                decoration: BoxDecoration(
                                  color: c.surfaceGold,
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: c.accentGold, width: 1.15),
                                  boxShadow: [
                                    BoxShadow(
                                      color: c.canvas.withValues(alpha: 0.9),
                                      blurRadius: 4,
                                      spreadRadius: 1,
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '❖  ${TajweedParser.toArabicDigits(pageNum)}  ❖',
                                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: c.primary),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Persistent Freehand Ink / Highlighter Overlay Layer
                        if (savedStrokes.isNotEmpty || _penMode)
                          Positioned.fill(
                            child: IgnorePointer(
                              ignoring: !_penMode,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onPanStart: (details) {
                                  final box = frameCtx.findRenderObject() as RenderBox?;
                                  if (box == null || box.size.isEmpty) return;
                                  final norm = Offset(
                                    (details.localPosition.dx / box.size.width).clamp(0.0, 1.0),
                                    (details.localPosition.dy / box.size.height).clamp(0.0, 1.0),
                                  );
                                  setState(() => _activeStroke = [norm]);
                                },
                                onPanUpdate: (details) {
                                  final box = frameCtx.findRenderObject() as RenderBox?;
                                  if (box == null || box.size.isEmpty) return;
                                  final norm = Offset(
                                    (details.localPosition.dx / box.size.width).clamp(0.0, 1.0),
                                    (details.localPosition.dy / box.size.height).clamp(0.0, 1.0),
                                  );
                                  setState(() => _activeStroke = [..._activeStroke, norm]);
                                },
                                onPanEnd: (_) {
                                  if (_activeStroke.length >= 2) {
                                    widget.state.addPageInkStroke(pageNum, {
                                      'color': _effectivePenColor.toARGB32(),
                                      'width': _effectivePenWidth,
                                      'points': _activeStroke.map((p) => [p.dx, p.dy]).toList(),
                                    });
                                  }
                                  setState(() => _activeStroke = []);
                                },
                                child: CustomPaint(
                                  painter: MushafInkPainter(
                                    savedStrokes: savedStrokes,
                                    activeStroke: _activeStroke,
                                    activeColor: _effectivePenColor,
                                    activeWidth: _effectivePenWidth,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Computes an EXACT printed-Mushaf page font size via fast TextPainter binary search
  /// so at default "Mushaf 100%" (fontSize == 24.0), ALL lines fit on one screen with ZERO
  /// scrolling (ideal for memorizing by visual page position!). Larger presets (28..46) scale up cleanly.
  double _computeAdaptivePageFontSize({
    required List<AyahModel> ayahs,
    required double width,
    required double height,
  }) {
    final showWrittenTajweed = widget.state.tajweedMode != TajweedDisplayMode.coloredOnly;
    final lineHeight = showWrittenTajweed ? 2.28 : 1.96;
    final surahHeaders = ayahs.where((a) => a.numberInSurah == 1).length;
    final targetHeight = math.max(180.0, height - (surahHeaders * 104.0));

    // Combine stripped page text to measure exact rendered height with UthmanicHafs
    final buf = StringBuffer();
    for (final a in ayahs) {
      buf.write(TajweedParser.stripTags(a.rawTajweedText));
      buf.write(' ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾ ');
    }
    final sampleText = buf.toString();

    double low = 13.5;
    double high = 29.0;
    double bestFit = low;
    final tp = TextPainter(
      textAlign: TextAlign.justify,
      textDirection: TextDirection.rtl,
    );

    // 7 binary-search iterations -> exact to 0.12px in <1ms!
    for (int i = 0; i < 7; i++) {
      final mid = (low + high) * 0.5;
      tp.text = TextSpan(
        text: sampleText,
        style: TextStyle(fontFamily: widget.state.mushafFontFamily, fontSize: mid, height: lineHeight),
      );
      tp.layout(maxWidth: math.max(120.0, width));
      if (tp.height <= targetHeight) {
        bestFit = mid;
        low = mid;
      } else {
        high = mid;
      }
    }

    // At default 24.0 ("Mushaf 100%"), return exact full-page fit!
    if ((widget.state.fontSize - 24.0).abs() <= 0.5) {
      return bestFit;
    }
    // User explicitly picked Small (20) or Large..3XL (28, 34, 40, 46): scale proportionally!
    final userScale = (widget.state.fontSize / 24.0).clamp(0.80, 2.10);
    return (bestFit * userScale).clamp(14.0, 52.0);
  }

  Widget _buildTabletDoubleSpread(TumaColors c, int rightPageNum) {
    final leftPageNum = (rightPageNum + 1).clamp(1, 604);
    final rightAyahs = QuranRepository.instance.ayahsForPage(rightPageNum);
    final leftAyahs = QuranRepository.instance.ayahsForPage(leftPageNum);
    final bottomReserve = _isPlaying ? 142.0 : 88.0;
    const topReserve = 66.0;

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
      final highlightRanges = <({int start, int end, Color color})>[];
      final tajweedLabels = <({int start, int end, String label, Color color})>[];
      final liftedMaddahs = <({int start, int end, Color color, bool isTatweel})>[];

      final highlightedGlobal = _selectedAyah?.globalNumber ?? _activeAyahGlobal;
      final colorTajweed = widget.state.tajweedMode != TajweedDisplayMode.textOnly;
      final showInlineLabels = widget.state.tajweedMode != TajweedDisplayMode.coloredOnly;
      final lineHeight = showInlineLabels ? 2.45 : 1.96;
      final activeHighlightColor = _isRepeatPause
          ? c.accentGold.withValues(alpha: 0.19)
          : c.accentGold.withValues(alpha: 0.12);

      for (final a in copy) {
        final isAct = a.globalNumber == highlightedGlobal;
        final savedHighlightInt = widget.state.ayahHighlights[a.globalNumber];
        TapGestureRecognizer? recognizer;
        if (!_touchLocked && !_penMode) {
          recognizer = TapGestureRecognizer()..onTap = () => _onTapAyah(a);
          _recognizers.add(recognizer);
        }

        final int ayahStart = cursor;

        final int textStart = cursor;
        if (showInlineLabels) {
          final inlineMarks = TajweedParser.extractInlineRuleMarks(
            a.rawTajweedText,
            colors: c,
            isAr: widget.state.isAr,
          );
          for (final m in inlineMarks) {
            tajweedLabels.add((
              start: textStart + m.start,
              end: textStart + m.end,
              label: m.label,
              color: colorTajweed ? m.color : c.textSecondary,
            ));
          }
        }

        final quranFont = widget.state.mushafFontFamily;
        final baseStyle = TextStyle(
          fontFamily: quranFont,
          fontSize: fontSize,
          height: lineHeight,
          color: c.textPrimary,
          fontWeight: FontWeight.w700,
        );

        final parsed = TajweedParser.parse(
          a.rawTajweedText,
          colors: c,
          tajweedEnabled: colorTajweed,
          baseStyle: baseStyle,
        );

        for (final sp in parsed) {
          final rawTxt = sp.text ?? '';
          final txt = quranFont == 'UthmanicHafs'
              ? _stripAndRecordLiftedMaddahs(
                  rawTxt,
                  cursor,
                  sp.style?.color ?? c.textPrimary,
                  liftedMaddahs,
                )
              : rawTxt;
          cursor += txt.length;
          spans.add(TextSpan(
            text: txt,
            style: sp.style,
            recognizer: recognizer,
          ));
        }

        // Stack Mutashabihat (⇄) and Sticky Note (📌) ABOVE the Ayah ornament (zero extra horizontal width!)
        final hasNote = widget.state.showNotes && widget.state.ayahNotes.containsKey(a.globalNumber);
        final hasMut = widget.state.showMutashabihat && MutashabihatService.instance.hasMatches(a);
        final marker = ' ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾';
        final markerStart = cursor;
        cursor += marker.length;
        if (hasMut || hasNote) {
          tajweedLabels.add((
            start: markerStart,
            end: cursor,
            label: '${hasNote ? '📌' : ''}${hasMut ? '⇄' : ''}',
            color: hasNote ? c.accentGold : c.primary,
          ));
        }
        spans.add(TextSpan(
          text: marker,
          style: TextStyle(
            fontFamily: 'UthmanicHafs',
            fontSize: fontSize * 0.82,
            height: lineHeight,
            color: hasNote ? c.primary : c.accentGold,
            fontWeight: FontWeight.bold,
          ),
          recognizer: recognizer,
        ));

        final int ayahEnd = cursor;
        if (savedHighlightInt != null) {
          highlightRanges.add((start: ayahStart, end: ayahEnd, color: Color(savedHighlightInt)));
        }
        if (isAct) {
          highlightRanges.add((start: ayahStart, end: ayahEnd, color: activeHighlightColor));
        }

        cursor += 1;
        spans.add(const TextSpan(text: ' '));
      }

      final fullSpan = TextSpan(children: spans);

      widgets.add(
        Padding(
          padding: EdgeInsets.only(top: tajweedLabels.isNotEmpty ? 16.0 : 0.0),
          child: _applyFontHeightStretch(
            CustomPaint(
              painter: highlightRanges.isNotEmpty
                  ? _RoundedAyahHighlightPainter(
                      textSpan: fullSpan,
                      ranges: highlightRanges,
                    )
                  : null,
              foregroundPainter: (tajweedLabels.isNotEmpty || liftedMaddahs.isNotEmpty)
                  ? _InlineTajweedLabelsPainter(
                      textSpan: fullSpan,
                      labels: tajweedLabels,
                      liftedMaddahs: liftedMaddahs,
                      fontSize: fontSize,
                      isAmiriQuran: widget.state.mushafFontFamily == 'AmiriQuran',
                      labelOffsetY: widget.state.tajweedLabelOffset,
                    )
                  : null,
              child: Text.rich(
                fullSpan,
                textAlign: TextAlign.justify,
                textDirection: TextDirection.rtl,
              ),
            ),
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

  /// Layout-honest vertical stretch wrapper: stretches glyph height by `fontHeightScale`
  /// while reporting the EXACT stretched height (`H * scaleY`) to parent FittedBox/Column
  /// so Basmalah, Surah banners, and the bottom page medallion NEVER overlap!
  Widget _applyFontHeightStretch(Widget child) {
    final scaleY = widget.state.fontHeightScale;
    if ((scaleY - 1.0).abs() < 0.005) return child;
    return Align(
      alignment: Alignment.center,
      heightFactor: scaleY,
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(1.0, scaleY, 1.0),
        child: child,
      ),
    );
  }

  /// Separates `U+0670 + U+0653` (Dagger Alif + Wavy Maddah) so the Dagger Alif renders
  /// cleanly in the TextSpan while the foregroundPainter lifts the authentic wavy Maddah (`ٓ`)
  /// cleanly ABOVE it with crisp white space (zero `+` cross collision!).
  String _stripAndRecordLiftedMaddahs(
    String txt,
    int startCursor,
    Color color,
    List<({int start, int end, Color color, bool isTatweel})> out,
  ) {
    if (!txt.contains('\u0670\u0653')) return txt;
    final sb = StringBuffer();
    int outIdx = 0;
    for (int i = 0; i < txt.length; i++) {
      if (txt[i] == '\u0670' && i + 1 < txt.length && txt[i + 1] == '\u0653') {
        sb.write('\u0670');
        final isTatweel = i > 0 && txt[i - 1] == '\u0640';
        final boxStart = outIdx > 0 ? startCursor + outIdx - 1 : startCursor + outIdx;
        final boxEnd = startCursor + outIdx + 1;
        out.add((start: boxStart, end: boxEnd, color: color, isTatweel: isTatweel));
        outIdx += 1;
        i += 1;
      } else {
        sb.write(txt[i]);
        outIdx += 1;
      }
    }
    return sb.toString();
  }

  /// Measures and caches the pixel-exact natural width of a single Uthmani line so
  /// all 15 lines align to 0.5px razor-straight margins AND repeat views hit cache in 0ms!
  double _measureExactLineWidth(String plain, double fontSize) {
    final fontFam = widget.state.mushafFontFamily;
    final key = '${fontFam}_${fontSize.toStringAsFixed(1)}_${plain.hashCode}_${plain.length}';
    final cached = _exactLineWidthCache[key];
    if (cached != null) return cached;

    final tp = TextPainter(
      text: TextSpan(
        text: plain,
        style: TextStyle(
          fontFamily: fontFam,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      maxLines: 1,
      textDirection: TextDirection.rtl,
    )..layout();

    final w = tp.width;
    if (_exactLineWidthCache.length > 2000) {
      _exactLineWidthCache.clear();
    }
    _exactLineWidthCache[key] = w;
    return w;
  }

  /// Renders the EXACT 15-line King Fahd Madinah Mushaf layout word-for-word and line-for-line
  /// using ONE single batched `Text.rich` per contiguous block (instead of 15 separate
  /// `RenderParagraph` + `FittedBox` widgets!) for blazing-fast GPU-smooth multi-page swiping!
  List<Widget> _buildExact15LineMushafContent(
    TumaColors c, {
    required List<MushafPageLine> pageLines,
    required double fontSize,
    required double availableWidth,
    required double availableHeight,
    bool expandLines = true,
    bool skipSurahBanner = false,
  }) {
    final widgets = <Widget>[];
    final highlightedGlobal = _selectedAyah?.globalNumber ?? _activeAyahGlobal;
    final colorTajweed = widget.state.tajweedMode != TajweedDisplayMode.textOnly;
    final showInlineLabels = widget.state.tajweedMode != TajweedDisplayMode.coloredOnly;
    final surahBannersOnPage = skipSurahBanner
        ? 0
        : pageLines.where((l) => l.segments.any((s) {
              final a = QuranRepository.instance.ayahByGlobal(s.globalAyahNumber);
              return a != null && a.numberInSurah == 1 && s.startWord == 0;
            })).length;
    final usableH = math.max(160.0, availableHeight - (surahBannersOnPage * 96.0));
    final activeHighlightColor = _isRepeatPause
        ? c.accentGold.withValues(alpha: 0.19)
        : c.accentGold.withValues(alpha: 0.12);

    final wordsCache = <int, List<List<({String text, String? code})>>>{};
    final shownSurahBanners = <int>{};

    // Pre-pass (0.05ms): compute the widest line on the page so ALL 15 lines equalize to the
    // EXACT same targetLineWidth — guaranteeing straight edge-to-edge margins even when FittedBox scales!
    double maxLineEstWidth = availableWidth;
    for (final line in pageLines) {
      final linePlainBuf = StringBuffer();
      for (int sIdx = 0; sIdx < line.segments.length; sIdx++) {
        final seg = line.segments[sIdx];
        final ayah = QuranRepository.instance.ayahByGlobal(seg.globalAyahNumber);
        if (ayah == null) continue;
        final words = wordsCache.putIfAbsent(
          ayah.globalNumber,
          () => TajweedParser.splitTajweedWords(ayah.rawTajweedText),
        );
        final safeStart = seg.startWord.clamp(0, words.length);
        final safeEnd = seg.hasEndMarker ? words.length : seg.endWord.clamp(safeStart, words.length);
        for (int wIdx = safeStart; wIdx < safeEnd; wIdx++) {
          if (wIdx > safeStart) linePlainBuf.write(' ');
          for (final tok in words[wIdx]) {
            linePlainBuf.write(tok.text);
          }
        }
        if (seg.hasEndMarker) {
          linePlainBuf.write(' ﴿${TajweedParser.toArabicDigits(ayah.numberInSurah)}﴾');
        }
        if (sIdx < line.segments.length - 1) linePlainBuf.write(' ');
      }
      final est = _measureExactLineWidth(linePlainBuf.toString().trim(), fontSize);
      if (est > maxLineEstWidth) maxLineEstWidth = est;
    }
    final targetLineWidth = maxLineEstWidth;
    // Compensate vertical lineHeight by exact widthScale & stretchY so all 15 lines ALWAYS fill
    // 100% of screen width & height without ever squishing horizontally when stretched!
    final stretchY = widget.state.fontHeightScale.clamp(0.90, 1.18);
    final widthScale = (targetLineWidth / math.max(120.0, availableWidth)).clamp(1.0, 1.55);
    final naturalLineHeight = (usableH * widthScale) / (math.max(10, pageLines.length) * fontSize);
    final lineHeight = expandLines
        ? (naturalLineHeight / stretchY).clamp(1.30, 3.45)
        : (showInlineLabels ? 2.25 : 1.90);

    // Accumulate contiguous lines into ONE single Text.rich block for 15× faster layout/shaping!
    final blockSpans = <InlineSpan>[];
    final blockHighlights = <({int start, int end, Color color})>[];
    final blockLabels = <({int start, int end, String label, Color color})>[];
    final blockMaddahs = <({int start, int end, Color color, bool isTatweel})>[];
    int blockCursor = 0;
    int blockLineCount = 0;

    void flushBlock() {
      if (blockSpans.isEmpty) return;
      final fullSpan = TextSpan(children: List<InlineSpan>.from(blockSpans));
      final highlightsCopy = List<({int start, int end, Color color})>.from(blockHighlights);
      final labelsCopy = List<({int start, int end, String label, Color color})>.from(blockLabels);
      final maddahsCopy = List<({int start, int end, Color color, bool isTatweel})>.from(blockMaddahs);
      final linesInBlock = blockLineCount;

      blockSpans.clear();
      blockHighlights.clear();
      blockLabels.clear();
      blockMaddahs.clear();
      blockCursor = 0;
      blockLineCount = 0;

      // 100% honest layout bounds (NO visual-only Transform overflow!) so FittedBox guarantees
      // ZERO overlap with Basmalah at top or page medallion at bottom across all 604 pages!
      final richBlock = CustomPaint(
        painter: highlightsCopy.isNotEmpty
            ? _RoundedAyahHighlightPainter(
                textSpan: fullSpan,
                ranges: highlightsCopy,
                textAlign: TextAlign.center,
                softWrap: false,
              )
            : null,
        foregroundPainter: (labelsCopy.isNotEmpty || maddahsCopy.isNotEmpty)
            ? _InlineTajweedLabelsPainter(
                textSpan: fullSpan,
                labels: labelsCopy,
                liftedMaddahs: maddahsCopy,
                fontSize: fontSize,
                isAmiriQuran: widget.state.mushafFontFamily == 'AmiriQuran',
                labelOffsetY: widget.state.tajweedLabelOffset,
                textAlign: TextAlign.center,
                softWrap: false,
              )
            : null,
        child: Text.rich(
          fullSpan,
          softWrap: false,
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
        ),
      );

      final fitted = SizedBox(
        width: availableWidth,
        child: Padding(
          padding: EdgeInsets.only(top: labelsCopy.isNotEmpty ? 8.0 : 0.0),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: _applyFontHeightStretch(richBlock),
          ),
        ),
      );

      widgets.add(
        expandLines
            ? Expanded(flex: math.max(1, linesInBlock), child: fitted)
            : fitted,
      );
    }

    for (final line in pageLines) {
      // Flush current text block before any Surah Banner (skipped on Pages 1-2 which use the Top Illuminated Panel!)
      if (!skipSurahBanner) {
        for (final seg in line.segments) {
          final ayah = QuranRepository.instance.ayahByGlobal(seg.globalAyahNumber);
          if (ayah != null && ayah.numberInSurah == 1 && seg.startWord == 0 && shownSurahBanners.add(ayah.surahNumber)) {
            flushBlock();
            widgets.add(_surahOrnamentBanner(c, ayah, compact: true));
          }
        }
      }

      final lineSpans = <InlineSpan>[];
      final lineHighlights = <({int start, int end, Color color})>[];
      final lineLabels = <({int start, int end, String label, Color color})>[];
      final lineMaddahs = <({int start, int end, Color color, bool isTatweel})>[];
      int localCursor = 0;

      for (int sIdx = 0; sIdx < line.segments.length; sIdx++) {
        final seg = line.segments[sIdx];
        final ayah = QuranRepository.instance.ayahByGlobal(seg.globalAyahNumber);
        if (ayah == null) continue;

        final isAct = ayah.globalNumber == highlightedGlobal;
        final savedHighlightInt = widget.state.ayahHighlights[ayah.globalNumber];
        TapGestureRecognizer? recognizer;
        if (!_touchLocked && !_penMode) {
          recognizer = TapGestureRecognizer()..onTap = () => _onTapAyah(ayah);
          _recognizers.add(recognizer);
        }

        final words = wordsCache.putIfAbsent(
          ayah.globalNumber,
          () => TajweedParser.splitTajweedWords(ayah.rawTajweedText),
        );

        final int segStartCursor = localCursor;

        final safeStart = seg.startWord.clamp(0, words.length);
        final safeEnd = seg.hasEndMarker
            ? words.length
            : seg.endWord.clamp(safeStart, words.length);

        final sliceTokens = <({String text, String? code})>[];
        for (int wIdx = safeStart; wIdx < safeEnd; wIdx++) {
          if (wIdx > safeStart) {
            sliceTokens.add((text: ' ', code: null));
          }
          sliceTokens.addAll(words[wIdx]);
        }

        final int textStart = localCursor;
        if (showInlineLabels && sliceTokens.isNotEmpty) {
          final marks = TajweedParser.extractInlineMarksFromTokens(
            sliceTokens,
            colors: c,
            isAr: widget.state.isAr,
          );
          for (final m in marks) {
            lineLabels.add((
              start: textStart + m.start,
              end: textStart + m.end,
              label: m.label,
              color: colorTajweed ? m.color : c.textSecondary,
            ));
          }
        }

        final quranFont = widget.state.mushafFontFamily;
        final baseStyle = TextStyle(
          fontFamily: quranFont,
          fontSize: fontSize,
          height: lineHeight,
          color: c.textPrimary,
          fontWeight: FontWeight.w700,
        );

        final parsedSpans = TajweedParser.spansFromTokens(
          sliceTokens,
          colors: c,
          tajweedEnabled: colorTajweed,
          baseStyle: baseStyle,
        );

        for (final sp in parsedSpans) {
          final rawTxt = sp.text ?? '';
          final txt = quranFont == 'UthmanicHafs'
              ? _stripAndRecordLiftedMaddahs(
                  rawTxt,
                  localCursor,
                  sp.style?.color ?? c.textPrimary,
                  lineMaddahs,
                )
              : rawTxt;
          localCursor += txt.length;
          lineSpans.add(TextSpan(
            text: txt,
            style: sp.style,
            recognizer: recognizer,
          ));
        }

        if (seg.hasEndMarker) {
          final hasNote = widget.state.showNotes && widget.state.ayahNotes.containsKey(ayah.globalNumber);
          final hasMut = widget.state.showMutashabihat && MutashabihatService.instance.hasMatches(ayah);
          final marker = ' ﴿${TajweedParser.toArabicDigits(ayah.numberInSurah)}﴾';
          final markerStart = localCursor;
          localCursor += marker.length;
          if (hasMut || hasNote) {
            lineLabels.add((
              start: markerStart,
              end: localCursor,
              label: '${hasNote ? '📌' : ''}${hasMut ? '⇄' : ''}',
              color: hasNote ? c.accentGold : c.primary,
            ));
          }
          lineSpans.add(TextSpan(
            text: marker,
            style: TextStyle(
              fontFamily: 'UthmanicHafs',
              fontSize: fontSize * 0.80,
              height: lineHeight,
              color: hasNote ? c.primary : (hasMut ? c.primary.withValues(alpha: 0.88) : c.accentGold),
              fontWeight: FontWeight.bold,
            ),
            recognizer: recognizer,
          ));
        }

        final int segEndCursor = localCursor;
        if (savedHighlightInt != null && segEndCursor > segStartCursor) {
          lineHighlights.add((start: segStartCursor, end: segEndCursor, color: Color(savedHighlightInt)));
        }
        if (isAct && segEndCursor > segStartCursor) {
          lineHighlights.add((start: segStartCursor, end: segEndCursor, color: activeHighlightColor));
        }

        if (sIdx < line.segments.length - 1) {
          localCursor += 1;
          lineSpans.add(const TextSpan(text: ' '));
        }
      }

      if (lineSpans.isEmpty) continue;

      if (blockSpans.isNotEmpty) {
        blockSpans.add(const TextSpan(text: '\n'));
        blockCursor += 1;
      }

      final lineOffset = blockCursor;
      final rawLineSpan = TextSpan(children: lineSpans);
      final plainLine = rawLineSpan.toPlainText().trim();
      final spaceCount = ' '.allMatches(plainLine).length;
      double extraWordSpacing = 0.0;
      if (spaceCount >= 3) {
        final realWidth = _measureExactLineWidth(plainLine, fontSize);
        if (realWidth < targetLineWidth && realWidth >= targetLineWidth * 0.45) {
          final maxSpread = (fontSize * 1.95).clamp(20.0, 68.0);
          extraWordSpacing = ((targetLineWidth - realWidth) / spaceCount).clamp(0.0, maxSpread);
        }
      }

      blockSpans.add(
        extraWordSpacing > 0.1
            ? TextSpan(style: TextStyle(wordSpacing: extraWordSpacing), children: lineSpans)
            : rawLineSpan,
      );
      for (final h in lineHighlights) {
        blockHighlights.add((start: lineOffset + h.start, end: lineOffset + h.end, color: h.color));
      }
      for (final l in lineLabels) {
        blockLabels.add((start: lineOffset + l.start, end: lineOffset + l.end, label: l.label, color: l.color));
      }
      for (final m in lineMaddahs) {
        blockMaddahs.add((start: lineOffset + m.start, end: lineOffset + m.end, color: m.color, isTatweel: m.isTatweel));
      }
      blockCursor += localCursor;
      blockLineCount++;
    }

    flushBlock();
    return widgets;
  }

  Widget _surahOrnamentBanner(TumaColors c, AyahModel a, {bool compact = false}) {
    return Padding(
      padding: EdgeInsets.only(top: compact ? 4 : 10, bottom: compact ? 8 : 14),
      child: Column(
        children: [
          IslamicSurahCartouche(
            title: TajweedParser.cleanArabicTitle(a.surahNameAr),
            compact: compact,
          ),
          if (a.surahNumber != 1 && a.surahNumber != 9)
            Padding(
              padding: EdgeInsets.only(top: compact ? 6 : 12, bottom: compact ? 8 : 10),
              child: Text(
                'بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'UthmanicHafs', fontSize: compact ? 18 : 21, fontWeight: FontWeight.w700, color: c.primary, height: 1.4),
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

/// Paints smooth, modern, rounded highlight pills behind each line of any active
/// or persistently highlighted Ayahs without breaking justified inline Mushaf flow.
class _RoundedAyahHighlightPainter extends CustomPainter {
  final TextSpan textSpan;
  final List<({int start, int end, Color color})> ranges;
  final TextAlign textAlign;
  final bool softWrap;

  _RoundedAyahHighlightPainter({
    required this.textSpan,
    required this.ranges,
    this.textAlign = TextAlign.justify,
    this.softWrap = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: textSpan,
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
    )..layout(
        minWidth: softWrap ? size.width : 0,
        maxWidth: softWrap ? size.width : double.infinity,
      );

    for (final range in ranges) {
      final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: range.start, extentOffset: range.end),
      );
      if (boxes.isEmpty) continue;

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

      final fillPaint = Paint()..color = range.color;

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
  }

  @override
  bool shouldRepaint(covariant _RoundedAyahHighlightPainter old) =>
      old.ranges != ranges || old.textSpan != textSpan;
}

/// Paints crisp, authentic printed-Mushaf micro Tajweed labels (`قلقلة`, `إدغام(٢)`, `إخفاء(٢)`,
/// `إقلاب(٢)`, `مد(٤-٥)`, `مد(٦)`, `غنّة(٢)`) DIRECTLY ABOVE the exact Tajweed word/letters
/// without ever breaking Arabic cursive ligation or justified line alignment!
class _InlineTajweedLabelsPainter extends CustomPainter {
  final TextSpan textSpan;
  final List<({int start, int end, String label, Color color})> labels;
  final List<({int start, int end, Color color, bool isTatweel})> liftedMaddahs;
  final double fontSize;
  final bool isAmiriQuran;
  final double labelOffsetY;
  final TextAlign textAlign;
  final bool softWrap;

  _InlineTajweedLabelsPainter({
    required this.textSpan,
    required this.labels,
    this.liftedMaddahs = const [],
    required this.fontSize,
    this.isAmiriQuran = false,
    this.labelOffsetY = 0.0,
    this.textAlign = TextAlign.justify,
    this.softWrap = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(
      text: textSpan,
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
    )..layout(
        minWidth: softWrap ? size.width : 0,
        maxWidth: softWrap ? size.width : double.infinity,
      );

    // 1. Paint lifted UthmanicHafs wavy Maddahs (ٓ) cleanly ABOVE Dagger Alifs (ٰ) with visible gap!
    for (final m in liftedMaddahs) {
      final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: m.start, extentOffset: m.end),
      );
      if (boxes.isEmpty) continue;
      final b = boxes.first.toRect();
      if (b.width <= 0 || b.height <= 0) continue;
      final mp = TextPainter(
        text: TextSpan(
          text: '\u0653',
          style: TextStyle(
            fontFamily: 'UthmanicHafs',
            fontSize: fontSize * 0.90,
            fontWeight: FontWeight.w700,
            color: m.color,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      final yLift = m.isTatweel ? fontSize * 0.70 : fontSize * 0.62;
      final xShift = m.isTatweel ? 0.0 : -fontSize * 0.05;
      mp.paint(canvas, Offset(b.center.dx - mp.width * 0.5 + xShift, b.top - yLift));
    }

    final labelFontSize = (fontSize * 0.34).clamp(7.0, 10.5);
    final placedRects = <Rect>[];

    for (final item in labels) {
      final boxes = tp.getBoxesForSelection(
        TextSelection(baseOffset: item.start, extentOffset: item.end),
      );
      if (boxes.isEmpty) continue;
      final b = boxes.first.toRect();
      if (b.width <= 0 || b.height <= 0) continue;

      final isPinMarker = item.label.contains('📌');
      final labelPainter = TextPainter(
        text: TextSpan(
          text: item.label,
          style: TextStyle(
            fontFamily: isPinMarker ? null : 'Cairo',
            fontSize: isPinMarker ? (labelFontSize * 1.25).clamp(9.5, 13.5) : labelFontSize,
            fontWeight: FontWeight.w700,
            color: item.color.withValues(alpha: 0.92),
            height: 1.0,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();

      final dx = (b.center.dx - labelPainter.width * 0.5).clamp(0.0, math.max(0.0, size.width - labelPainter.width)).toDouble();
      // Auto-calibrated per font (AmiriQuran has taller OpenType ascender than UthmanicHafs)
      // plus user's fine-tune slider (positive = higher, negative = closer to word).
      final baseAnchor = isAmiriQuran ? (fontSize * 0.26) : (-fontSize * 0.04);
      final dy = b.top + baseAnchor - labelOffsetY;
      final candidate = Rect.fromLTWH(dx - 2, dy - 1, labelPainter.width + 4, labelPainter.height + 2);

      // Avoid overlapping adjacent micro-labels on the same line
      if (placedRects.any((r) => r.overlaps(candidate))) continue;
      placedRects.add(candidate);
      labelPainter.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _InlineTajweedLabelsPainter old) =>
      old.labels != labels ||
      old.liftedMaddahs != liftedMaddahs ||
      old.fontSize != fontSize ||
      old.isAmiriQuran != isAmiriQuran ||
      old.labelOffsetY != labelOffsetY ||
      old.textSpan != textSpan;
}
