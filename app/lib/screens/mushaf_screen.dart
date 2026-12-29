import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/quran_models.dart';
import '../services/quran_repository.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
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
  bool _isPlaying = false;
  bool _isRepeatPause = false; // True when it's "Your Turn — Repeat Ayah"
  int _currentRepeatStep = 1;
  bool _repeatModeEnabled = true;
  bool _showChrome = true;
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

    if (_repeatModeEnabled) {
      // Give the user a calm pause ("Your Turn — Repeat Ayah") before next repeat or next ayah!
      setState(() => _isRepeatPause = true);
      if (widget.state.persona == PersonaMode.kids) {
        widget.state.addKidsPoints(2);
      }
      _repeatTimer = Timer(const Duration(seconds: 4), () {
        if (!mounted || !_isPlaying) return;
        if (_currentRepeatStep < widget.state.repeatCount) {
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

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = surahs.where((s) {
            if (query.isEmpty) return true;
            return s.nameAr.contains(query) ||
                s.nameEn.toLowerCase().contains(query.toLowerCase()) ||
                s.number.toString() == query;
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.78,
            maxChildSize: 0.92,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                children: [
                  Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99))),
                  const SizedBox(height: 14),
                  Text(ar ? 'فهرس السور والصفحات' : 'Surah & Page Index', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setSheetState(() => query = v.trim()),
                    decoration: InputDecoration(
                      hintText: ar ? 'ابحث باسم السورة أو رقمها...' : 'Search surah name or number...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      filled: true,
                      fillColor: c.canvas,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (widget.state.bookmarkedPages.isNotEmpty) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.state.bookmarkedPages
                            .map((pg) => ActionChip(
                                  avatar: Icon(Icons.bookmark_rounded, size: 15, color: c.accentGold),
                                  label: Text(ar ? 'ص ${TajweedParser.toArabicDigits(pg)}' : 'p. $pg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _jumpToPage(pg);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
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
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: c.canvas,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.borderSubtle),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(10)),
                                  child: Text(
                                    ar ? TajweedParser.toArabicDigits(s.number) : '${s.number}',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: c.primary, fontSize: 12),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (widget.state.bookmarkedPages.isNotEmpty) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.state.bookmarkedPages
                            .map((pg) => ActionChip(
                                  avatar: Icon(Icons.bookmark_rounded, size: 15, color: c.accentGold),
                                  label: Text(ar ? 'ص ${TajweedParser.toArabicDigits(pg)}' : 'p. $pg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _jumpToPage(pg);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ar ? TajweedParser.cleanArabicTitle(s.nameAr) : '${s.nameEn} (${TajweedParser.cleanArabicTitle(s.nameAr)})',
                                        style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary),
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
                                Text(
                                  ar ? 'ص ${TajweedParser.toArabicDigits(s.startPage)}' : 'p. ${s.startPage}',
                                  style: TextStyle(fontWeight: FontWeight.bold, color: c.accentGold, fontSize: 12),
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
    );
  }

  void _openQuickSettings() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => AnimatedBuilder(
        animation: widget.state,
        builder: (_, _) => Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
                const SizedBox(height: 14),
                Text(ar ? 'إعدادات القراءة والتجويد الفورية' : 'Quick Reading & Tajweed Controls', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary)),
                const SizedBox(height: 16),
                // Font Size Slider
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(ar ? 'حجم خط المصحف' : 'Mushaf Font Size', style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                    Text('${widget.state.fontSize.round()}px', style: TextStyle(fontWeight: FontWeight.bold, color: c.primary)),
                  ],
                ),
                Slider(
                  value: widget.state.fontSize,
                  min: 18,
                  max: 40,
                  divisions: 11,
                  activeColor: c.primary,
                  onChanged: (v) => widget.state.setFontSize(v),
                ),
                const SizedBox(height: 8),
                // View Mode Toggle
                Row(
                  children: [
                    if (widget.state.bookmarkedPages.isNotEmpty) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.state.bookmarkedPages
                            .map((pg) => ActionChip(
                                  avatar: Icon(Icons.bookmark_rounded, size: 15, color: c.accentGold),
                                  label: Text(ar ? 'ص ${TajweedParser.toArabicDigits(pg)}' : 'p. $pg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _jumpToPage(pg);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Expanded(
                      child: ChoiceChip(
                        label: Center(child: Text(ar ? 'آية بآية (للترديد)' : 'Verse by Verse')),
                        selected: widget.state.mushafViewMode == MushafViewMode.verseByVerse,
                        onSelected: (_) => widget.state.setMushafViewMode(MushafViewMode.verseByVerse),
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (widget.state.bookmarkedPages.isNotEmpty) ...[
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: widget.state.bookmarkedPages
                            .map((pg) => ActionChip(
                                  avatar: Icon(Icons.bookmark_rounded, size: 15, color: c.accentGold),
                                  label: Text(ar ? 'ص ${TajweedParser.toArabicDigits(pg)}' : 'p. $pg', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    _jumpToPage(pg);
                                  },
                                ))
                            .toList(),
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Expanded(
                      child: ChoiceChip(
                        label: Center(child: Text(ar ? 'صفحة كاملة' : 'Full Page')),
                        selected: widget.state.mushafViewMode == MushafViewMode.fullPage,
                        onSelected: (_) => widget.state.setMushafViewMode(MushafViewMode.fullPage),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Tajweed Toggle + Color Legend
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(ar ? 'تلوين أحكام التجويد' : 'Color-Coded Tajweed', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(ar ? 'إدغام • إخفاء • إقلاب • قلقلة • مدّ' : 'Idgham • Ikhfa • Iqlab • Qalqalah • Madd', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                  value: widget.state.tajweedEnabled,
                  activeThumbColor: c.primary,
                  onChanged: (v) => widget.state.setTajweedEnabled(v),
                ),
                _tajweedLegendRow(c, ar),
                const SizedBox(height: 14),
                // Reciter & Repeat Count
                Text(ar ? 'الشيخ والتكرار للترديد' : 'Reciter & Repeat Count', style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: widget.state.reciterId,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: c.canvas,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: ReciterModel.all
                      .map((r) => DropdownMenuItem(value: r.id, child: Text(ar ? r.nameAr : r.nameEn, style: const TextStyle(fontSize: 13))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) widget.state.setReciter(v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [1, 3, 5].map((cnt) {
                    final sel = widget.state.repeatCount == cnt;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Center(child: Text(ar ? 'تكرار ${TajweedParser.toArabicDigits(cnt)}×' : 'Repeat $cnt×')),
                          selected: sel,
                          onSelected: (_) => widget.state.setRepeatCount(cnt),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 10),
                // Quick Page Scrubber 1..604
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(ar ? 'انتقال سريع للصفحة' : 'Quick Page Jump', style: TextStyle(fontWeight: FontWeight.bold, color: c.textPrimary)),
                    Text(ar ? 'ص ${TajweedParser.toArabicDigits(_currentPage)} / ٦٠٤' : 'Page $_currentPage / 604', style: TextStyle(color: c.accentGold, fontWeight: FontWeight.bold)),
                  ],
                ),
                Slider(
                  value: _currentPage.toDouble(),
                  min: 1,
                  max: 604,
                  activeColor: c.accentGold,
                  onChanged: (v) => _jumpToPage(v.round()),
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _circleBtn(c, Icons.list_rounded, _openSurahPicker, tooltip: ar ? 'فهرس السور' : 'Surahs'),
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
                          Row(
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

            // Floating Repeat-Turn Status Banner with Visual 4s Countdown Bar ("دورك الآن — ردّد الآية")
            if (_isPlaying)
              Positioned(
                bottom: 84,
                left: 20,
                right: 20,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _isRepeatPause ? c.surfaceGold : c.surfaceEmerald,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _isRepeatPause ? c.accentGold : c.primary, width: 1.8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(_isRepeatPause ? Icons.mic_rounded : Icons.volume_up_rounded, size: 18, color: _isRepeatPause ? c.accentGold : c.primary),
                            const SizedBox(width: 8),
                            Text(
                              _isRepeatPause
                                  ? (ar
                                      ? 'دورك الآن — ردّد الآية (${TajweedParser.toArabicDigits(_currentRepeatStep)} / ${TajweedParser.toArabicDigits(widget.state.repeatCount)})'
                                      : 'Your Turn — Repeat Ayah ($_currentRepeatStep/${widget.state.repeatCount})')
                                  : (ar
                                      ? 'الشيخ يقرأ الآن • تكرار ${TajweedParser.toArabicDigits(_currentRepeatStep)} / ${TajweedParser.toArabicDigits(widget.state.repeatCount)}'
                                      : 'Sheikh Reciting • Repeat $_currentRepeatStep/${widget.state.repeatCount}'),
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: _isRepeatPause ? c.accentGold : c.primary),
                            ),
                          ],
                        ),
                        if (_isRepeatPause) ...[
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 190,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: TweenAnimationBuilder<double>(
                                key: ValueKey('cd_${_activeAyahGlobal}_$_currentRepeatStep'),
                                tween: Tween(begin: 1.0, end: 0.0),
                                duration: const Duration(seconds: 4),
                                builder: (_, val, _) => LinearProgressIndicator(
                                  value: val,
                                  minHeight: 4,
                                  backgroundColor: c.surface,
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

            // Floating Minimal Circular Bottom Dock (Smooth Fade)
            Positioned(
              bottom: 14,
              left: 16,
              right: 16,
              child: IgnorePointer(
                ignoring: !_showChrome,
                child: AnimatedOpacity(
                  opacity: _showChrome ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 220),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _circleBtn(
                        c,
                        Icons.auto_awesome_rounded,
                        () => widget.state.setTajweedEnabled(!widget.state.tajweedEnabled),
                        bg: widget.state.tajweedEnabled ? c.surfaceGold : c.surface,
                        iconColor: widget.state.tajweedEnabled ? c.accentGold : c.textSecondary,
                        size: 44,
                      ),
                      const SizedBox(width: 10),
                      _circleBtn(
                        c,
                        Icons.repeat_rounded,
                        () => setState(() => _repeatModeEnabled = !_repeatModeEnabled),
                        bg: _repeatModeEnabled ? c.surfaceEmerald : c.surface,
                        iconColor: _repeatModeEnabled ? c.primary : c.textSecondary,
                        size: 44,
                      ),
                      const SizedBox(width: 12),
                      // Primary Play / Stop Button with Breathing Aura
                      TumaBreathingRing(
                        active: _isPlaying,
                        glowColor: _isRepeatPause ? c.accentGold : c.primary,
                        padding: 4,
                        child: TumaPressable(
                          onTap: () {
                            if (_isPlaying) {
                              _stopAudio();
                            } else if (pageAyahs.isNotEmpty) {
                              _playAyah(pageAyahs.first);
                            }
                          },
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _isPlaying ? c.danger : c.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(_isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded, color: c.textOnPrimary, size: 28),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Font Quick Increase A+
                      TumaPressable(
                        onTap: () => widget.state.setFontSize(widget.state.fontSize >= 36 ? 20 : widget.state.fontSize + 4),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.surface,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.borderSubtle),
                          ),
                          child: Text('أ+', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: c.primary)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      _circleBtn(
                        c,
                        widget.state.mushafViewMode == MushafViewMode.fullPage ? Icons.view_agenda_outlined : Icons.menu_book_rounded,
                        () => widget.state.setMushafViewMode(
                          widget.state.mushafViewMode == MushafViewMode.fullPage ? MushafViewMode.verseByVerse : MushafViewMode.fullPage,
                        ),
                        size: 44,
                      ),
                    ],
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
          final isAct = a.globalNumber == _activeAyahGlobal;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (a.numberInSurah == 1) _surahOrnamentBanner(c, a),
              InkWell(
                onTap: () => _playAyah(a),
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
    // 1. Measures exact available screen width & height via LayoutBuilder
    // 2. Flows all ayahs continuously inline with TextAlign.justify (like printed Madinah Mushaf)
    // 3. Auto-scales font to fit cleanly without ugly scrollbars or dock overlap
    final bottomReserve = _isPlaying ? 142.0 : 88.0;
    final topReserve = widget.state.persona == PersonaMode.kids ? 118.0 : 68.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, topReserve, 16, bottomReserve),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fitSize = _computeAdaptivePageFontSize(
            ayahs: ayahs,
            width: math.min(constraints.maxWidth, 660),
            height: constraints.maxHeight,
          );
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 660),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _buildFullPageContent(c, ayahs, fontSize: fitSize),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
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
      ),
    );
  }

  /// Computes a generous, screen-filling adaptive font size so the full Mushaf page
  /// fills the phone/tablet viewport cleanly by default while honoring user zoom (`أ+`).
  double _computeAdaptivePageFontSize({
    required List<AyahModel> ayahs,
    required double width,
    required double height,
  }) {
    final totalChars = ayahs.fold<int>(0, (acc, a) => acc + TajweedParser.stripTags(a.rawTajweedText).length + 6);
    final surahHeaders = ayahs.where((a) => a.numberInSurah == 1).length;
    final usableHeight = math.max(260.0, height - 34.0 - (surahHeaders * 88.0));
    final area = math.max(1.0, width * usableHeight);
    final chars = math.max(95, totalChars);
    // Tuned density factor for local Amiri font so pages naturally fill the screen edge-to-edge
    final baseFit = math.sqrt(area / (chars * 0.86)).clamp(19.0, 32.0);
    final userScale = (widget.state.fontSize / 24.0).clamp(0.82, 1.45);
    return (baseFit * userScale).clamp(18.0, 40.0);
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

      for (final a in copy) {
        final isAct = a.globalNumber == _activeAyahGlobal;
        final recognizer = TapGestureRecognizer()..onTap = () => _playAyah(a);
        _recognizers.add(recognizer);

        if (isAct) highlightStart = cursor;

        final baseStyle = TextStyle(
          fontFamily: 'Amiri',
          fontSize: fontSize,
          height: 1.92,
          color: c.textPrimary,
          fontWeight: isAct ? FontWeight.bold : FontWeight.normal,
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

        final marker = ' ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾ ';
        cursor += marker.length;
        spans.add(TextSpan(
          text: marker,
          style: TextStyle(
            fontFamily: 'Amiri',
            fontSize: fontSize * 0.82,
            height: 1.92,
            color: c.accentGold,
            fontWeight: FontWeight.bold,
          ),
          recognizer: recognizer,
        ));

        if (isAct) highlightEnd = cursor;
      }

      final fullSpan = TextSpan(children: spans);
      final highlightColor = _isRepeatPause
          ? c.accentGold.withValues(alpha: 0.24)
          : c.primary.withValues(alpha: 0.16);
      final borderColor = _isRepeatPause
          ? c.accentGold.withValues(alpha: 0.65)
          : c.primary.withValues(alpha: 0.35);

      widgets.add(
        CustomPaint(
          painter: (highlightStart != null && highlightEnd != null)
              ? _RoundedAyahHighlightPainter(
                  textSpan: fullSpan,
                  startOffset: highlightStart,
                  endOffset: highlightEnd,
                  fillColor: highlightColor,
                  borderColor: borderColor,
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
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: BoxDecoration(
              color: c.surfaceGold,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.accentGold, width: 1.3),
            ),
            child: Text(
              '❖   ${TajweedParser.cleanArabicTitle(a.surahNameAr)}   ❖',
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: 'Amiri', fontSize: 22, fontWeight: FontWeight.bold, color: c.accentGold),
            ),
          ),
          if (a.surahNumber != 1 && a.surahNumber != 9)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Amiri', fontSize: 21, fontWeight: FontWeight.bold, color: c.primary),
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
    final btn = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: (bg ?? c.surface).withValues(alpha: 0.96),
          shape: BoxShape.circle,
          border: Border.all(color: c.borderSubtle),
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
  final Color borderColor;

  _RoundedAyahHighlightPainter({
    required this.textSpan,
    required this.startOffset,
    required this.endOffset,
    required this.fillColor,
    required this.borderColor,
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
    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (final lineRect in mergedLines) {
      // Slightly trim vertical excess from tall Arabic line-height and add soft horizontal breathing room
      final padded = Rect.fromLTRB(
        (lineRect.left - 5).clamp(0.0, size.width),
        lineRect.top + 3,
        (lineRect.right + 5).clamp(0.0, size.width),
        lineRect.bottom - 3,
      );
      final rrect = RRect.fromRectAndRadius(padded, const Radius.circular(11));
      canvas.drawRRect(rrect, fillPaint);
      canvas.drawRRect(rrect, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoundedAyahHighlightPainter old) =>
      old.startOffset != startOffset ||
      old.endOffset != endOffset ||
      old.fillColor != fillColor ||
      old.textSpan != textSpan;
}
