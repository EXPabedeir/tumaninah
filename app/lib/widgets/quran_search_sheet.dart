import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../services/quran_repository.dart';
import '../services/quran_search_service.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';

/// Shows a unified, Arabic-smart Quran Search bottom sheet with 120ms debounce & lazy
/// infinite-scroll pagination (20 items per batch). Automatically detects Page numbers,
/// Juz numbers, Surah:Ayah references, Surah names, Ayah openings, and words!
Future<void> showQuranSearchSheet(
  BuildContext context, {
  required bool isAr,
  required void Function(AyahModel ayah) onSelectAyah,
  required void Function(int page) onJumpToPage,
}) {
  final c = TumaColors.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _QuranSearchSheetBody(
      isAr: isAr,
      onSelectAyah: onSelectAyah,
      onJumpToPage: onJumpToPage,
    ),
  );
}

class _QuranSearchSheetBody extends StatefulWidget {
  final bool isAr;
  final void Function(AyahModel ayah) onSelectAyah;
  final void Function(int page) onJumpToPage;

  const _QuranSearchSheetBody({
    required this.isAr,
    required this.onSelectAyah,
    required this.onJumpToPage,
  });

  @override
  State<_QuranSearchSheetBody> createState() => _QuranSearchSheetBodyState();
}

class _QuranSearchSheetBodyState extends State<_QuranSearchSheetBody> {
  static final List<String> _recentQueries = [];
  static const int _pageSize = 20;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce;
  QuranSearchMode _mode = QuranSearchMode.all;
  SmartSearchResponse _response = const SmartSearchResponse();
  int _visibleAyahCount = _pageSize;

  static const _quickSuggestionsAr = [
    'البقرة 255',
    'إن مع العسر',
    'ربنا آتنا',
    'يا أيها الذين آمنوا',
    'الكهف',
    'جزء 30',
    'ص 293',
    'سبحان الذي',
  ];

  @override
  void initState() {
    super.initState();
    QuranSearchService.instance.ensureBuilt();
    _scrollController.addListener(_onScrollPagination);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _scrollController.removeListener(_onScrollPagination);
    _scrollController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onScrollPagination() {
    if (!_scrollController.hasClients) return;
    final total = _response.ayahResults.length;
    if (_visibleAyahCount >= total) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - 320) {
      setState(() {
        _visibleAyahCount = math.min(total, _visibleAyahCount + _pageSize);
      });
    }
  }

  void _scheduleSearch(String raw) {
    _debounce?.cancel();
    if (raw.trim().isEmpty) {
      setState(() {
        _response = const SmartSearchResponse();
        _visibleAyahCount = _pageSize;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 120), () => _runSearchNow(raw));
  }

  void _runSearchNow(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      if (mounted) {
        setState(() {
          _response = const SmartSearchResponse();
          _visibleAyahCount = _pageSize;
        });
      }
      return;
    }
    final res = QuranSearchService.instance.smartSearch(trimmed, mode: _mode);
    if (!mounted) return;
    setState(() {
      _response = res;
      _visibleAyahCount = math.min(_pageSize, res.ayahResults.length);
    });
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _applyQuery(String q) {
    HapticFeedback.selectionClick();
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    _runSearchNow(q);
  }

  void _recordRecent(String q) {
    final t = q.trim();
    if (t.length < 2) return;
    _recentQueries.remove(t);
    _recentQueries.insert(0, t);
    if (_recentQueries.length > 6) {
      _recentQueries.removeLast();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.isAr;
    final query = _controller.text.trim();
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.88;
    final totalAyahs = _response.ayahResults.length;

    return SizedBox(
      height: maxSheetHeight,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          children: [
            // Drag Handle + Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: c.borderStrong,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const SizedBox(width: 36),
                      Expanded(
                        child: Text(
                          ar ? 'البحث الذكي في المصحف' : 'Smart Quran Search',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: c.textPrimary),
                        ),
                      ),
                      InkWell(
                        onTap: () => Navigator.pop(context),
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

            // Unified Smart Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                textDirection: TextDirection.rtl,
                textInputAction: TextInputAction.search,
                onChanged: _scheduleSearch,
                onSubmitted: (v) {
                  _recordRecent(v);
                  _runSearchNow(v);
                },
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: ar
                      ? 'ابحث بكلمة، بداية آية، سورة، صفحة (ص ٥٠)، جزء...'
                      : 'Search word, Ayah start, Surah, page, or Juz...',
                  hintStyle: TextStyle(fontSize: 13, color: c.textSecondary),
                  prefixIcon: Icon(Icons.search_rounded, color: c.primary),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.cancel_rounded, size: 19, color: c.textSecondary),
                          onPressed: () {
                            _controller.clear();
                            _scheduleSearch('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: c.canvas,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: c.primary.withValues(alpha: 0.35)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: c.borderSubtle),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(18),
                    borderSide: BorderSide(color: c.primary, width: 1.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // 3-Mode Filter Pills + Total Result Counter Badge
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _modeChip(
                            c,
                            label: ar ? 'الكل (ذكي)' : 'All (Smart)',
                            icon: Icons.auto_awesome_rounded,
                            selected: _mode == QuranSearchMode.all,
                            onTap: () {
                              setState(() => _mode = QuranSearchMode.all);
                              _runSearchNow(_controller.text);
                            },
                          ),
                          const SizedBox(width: 6),
                          _modeChip(
                            c,
                            label: ar ? 'بداية الآية' : 'Ayah Start',
                            icon: Icons.format_align_right_rounded,
                            selected: _mode == QuranSearchMode.ayahStart,
                            onTap: () {
                              setState(() => _mode = QuranSearchMode.ayahStart);
                              _runSearchNow(_controller.text);
                            },
                          ),
                          const SizedBox(width: 6),
                          _modeChip(
                            c,
                            label: ar ? 'كلمة كاملة' : 'Exact Word',
                            icon: Icons.spellcheck_rounded,
                            selected: _mode == QuranSearchMode.exactWord,
                            onTap: () {
                              setState(() => _mode = QuranSearchMode.exactWord);
                              _runSearchNow(_controller.text);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (query.isNotEmpty && totalAyahs > 0) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.surfaceEmerald,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ar
                            ? '${TajweedParser.toArabicDigits(totalAyahs)} آية'
                            : '$totalAyahs',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.primary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Divider(height: 1, color: c.borderSubtle),

            // Body: Empty Suggestions OR Unified Smart Results with Lazy Pagination
            Expanded(
              child: query.isEmpty
                  ? _buildEmptySuggestions(c, ar)
                  : _response.isEmpty
                      ? _buildNoMatches(c, ar)
                      : _buildUnifiedResultsList(c, ar, query),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUnifiedResultsList(TumaColors c, bool ar, String query) {
    final hasSmartTop = _response.directPage != null ||
        _response.directJuz != null ||
        _response.directAyah != null ||
        _response.matchingSurahs.isNotEmpty;
    final totalAyahs = _response.ayahResults.length;
    final shownAyahs = math.min(_visibleAyahCount, totalAyahs);
    final hasMore = shownAyahs < totalAyahs;

    final itemCount = (hasSmartTop ? 1 : 0) + shownAyahs + (hasMore ? 1 : 0);

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        if (hasSmartTop && idx == 0) {
          return _buildSmartDirectSection(c, ar, query);
        }
        final ayahIdx = hasSmartTop ? idx - 1 : idx;
        if (ayahIdx < shownAyahs) {
          return _buildResultCard(c, ar, _response.ayahResults[ayahIdx], query);
        }
        // Pagination footer (auto-loads on scroll, or 1-tap Load More!)
        return Center(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              side: BorderSide(color: c.primary.withValues(alpha: 0.35)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
            ),
            onPressed: () {
              setState(() {
                _visibleAyahCount = math.min(totalAyahs, _visibleAyahCount + _pageSize);
              });
            },
            icon: Icon(Icons.expand_more_rounded, size: 18, color: c.primary),
            label: Text(
              ar
                  ? 'عرض المزيد (${TajweedParser.toArabicDigits(shownAyahs)} من ${TajweedParser.toArabicDigits(totalAyahs)})'
                  : 'Load more ($shownAyahs of $totalAyahs)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.primary),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSmartDirectSection(TumaColors c, bool ar, String query) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_response.directAyah != null) ...[
          _buildResultCard(
            c,
            ar,
            QuranSearchResult(
              ayah: _response.directAyah!,
              cleanUthmaniText: TajweedParser.stripTags(_response.directAyah!.rawTajweedText).trim(),
              isStartMatch: true,
              matchTier: 0,
            ),
            '',
            badgeOverride: ar ? 'وصول مباشر' : 'Direct',
          ),
          const SizedBox(height: 8),
        ],
        if (_response.directPage != null) ...[
          _buildDirectJumpTile(
            c,
            icon: Icons.menu_book_rounded,
            accent: c.primary,
            bg: c.surfaceEmerald,
            title: ar
                ? 'انتقال إلى صفحة ${TajweedParser.toArabicDigits(_response.directPage!)}'
                : 'Jump to Page ${_response.directPage}',
            subtitle: _pageSubtitle(ar, _response.directPage!),
            onTap: () {
              _recordRecent(query);
              Navigator.pop(context);
              widget.onJumpToPage(_response.directPage!);
            },
          ),
          const SizedBox(height: 8),
        ],
        if (_response.directJuz != null) ...[
          _buildDirectJumpTile(
            c,
            icon: Icons.auto_stories_rounded,
            accent: c.accentGold,
            bg: c.surfaceGold,
            title: ar
                ? 'الجزء ${TajweedParser.toArabicDigits(_response.directJuz!.juz)}'
                : 'Juz ${_response.directJuz!.juz}',
            subtitle: ar
                ? 'يبدأ من صفحة ${TajweedParser.toArabicDigits(_response.directJuz!.startPage)}'
                : 'Starts at Page ${_response.directJuz!.startPage}',
            onTap: () {
              _recordRecent(query);
              Navigator.pop(context);
              widget.onJumpToPage(_response.directJuz!.startPage);
            },
          ),
          const SizedBox(height: 8),
        ],
        if (_response.matchingSurahs.isNotEmpty) ...[
          Text(
            ar ? 'السور المطابقة' : 'Matching Surahs',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: c.textSecondary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _response.matchingSurahs.map((s) {
              return InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  _recordRecent(query);
                  Navigator.pop(context);
                  widget.onJumpToPage(s.startPage);
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: c.surfaceEmerald,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.primary.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.menu_book_outlined, size: 15, color: c.primary),
                      const SizedBox(width: 6),
                      Text(
                        ar
                            ? '${TajweedParser.cleanArabicTitle(s.nameAr)} • ص ${TajweedParser.toArabicDigits(s.startPage)}'
                            : '${s.nameEn} • p. ${s.startPage}',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.primary),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  String _pageSubtitle(bool ar, int page) {
    final ayahs = QuranRepository.instance.ayahsForPage(page);
    if (ayahs.isEmpty) return '';
    final first = ayahs.first;
    return ar
        ? '${TajweedParser.cleanArabicTitle(first.surahNameAr)} • الجزء ${TajweedParser.toArabicDigits(first.juz)}'
        : '${first.surahNameEn} • Juz ${first.juz}';
  }

  Widget _buildDirectJumpTile(
    TumaColors c, {
    required IconData icon,
    required Color accent,
    required Color bg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withValues(alpha: 0.4)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: c.textPrimary)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: TextStyle(fontSize: 11.5, color: c.textSecondary)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 14, color: accent),
          ],
        ),
      ),
    );
  }

  Widget _modeChip(
    TumaColors c, {
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? c.primary : c.canvas,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? c.primary : c.borderSubtle),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13.5, color: selected ? c.textOnPrimary : c.textSecondary),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: selected ? c.textOnPrimary : c.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySuggestions(TumaColors c, bool ar) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        if (_recentQueries.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                ar ? 'عمليات البحث الأخيرة' : 'Recent Searches',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => setState(() => _recentQueries.clear()),
                child: Text(ar ? 'مسح' : 'Clear', style: TextStyle(fontSize: 11.5, color: c.textSecondary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _recentQueries.map((q) {
              return InkWell(
                onTap: () => _applyQuery(q),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: c.surfaceGold,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.history_rounded, size: 14, color: c.accentGold),
                      const SizedBox(width: 5),
                      Text(q, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: c.textPrimary)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
        ],
        Text(
          ar ? 'جرّب البحث الذكي (سورة، آية، صفحة، جزء، أو كلمة)' : 'Try Smart Search (Surah, Ayah, Page, Juz, or Word)',
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickSuggestionsAr.map((q) {
            return InkWell(
              onTap: () => _applyQuery(q),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                decoration: BoxDecoration(
                  color: c.canvas,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: c.borderSubtle),
                ),
                child: Text(
                  q,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: c.primary),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.surfaceEmerald.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Icon(Icons.tips_and_updates_rounded, size: 19, color: c.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  ar
                      ? 'شريط واحد يفهم قصدك تلقائياً: اكتب «البقرة 255» أو «ص 167» أو «جزء 30» أو اسم سورة أو أي كلمة من الآية بدون تشكيل.'
                      : 'One smart bar understands everything: type "2:255", "p 167", "juz 30", a Surah name, or any Arabic word.',
                  style: TextStyle(fontSize: 12, color: c.textPrimary, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNoMatches(TumaColors c, bool ar) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 42, color: c.textSecondary.withValues(alpha: 0.55)),
            const SizedBox(height: 10),
            Text(
              ar ? 'لا توجد نتائج مطابقة لهذا البحث' : 'No matching results found',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              ar ? 'جرّب التبديل إلى «الكل (ذكي)» أو تقليل عدد الكلمات' : 'Try switching to “All (Smart)” or using fewer words',
              style: TextStyle(fontSize: 12.5, color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(
    TumaColors c,
    bool ar,
    QuranSearchResult res,
    String query, {
    String? badgeOverride,
  }) {
    final a = res.ayah;
    final words = res.cleanUthmaniText.split(' ');

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        if (query.isNotEmpty) _recordRecent(query);
        Navigator.pop(context);
        widget.onSelectAyah(a);
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.canvas,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: (res.isStartMatch || badgeOverride != null) ? c.primary.withValues(alpha: 0.4) : c.borderSubtle,
            width: (res.isStartMatch || badgeOverride != null) ? 1.2 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: c.surfaceEmerald,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    ar
                        ? '${TajweedParser.cleanArabicTitle(a.surahNameAr)} • آية ${TajweedParser.toArabicDigits(a.numberInSurah)}'
                        : '${a.surahNameEn} • Ayah ${a.numberInSurah}',
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.primary),
                  ),
                ),
                if (badgeOverride != null || res.isStartMatch) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: c.surfaceGold,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badgeOverride ?? (ar ? 'بداية آية' : 'Start'),
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: c.accentGold),
                    ),
                  ),
                ],
                const Spacer(),
                Text(
                  ar
                      ? 'ص ${TajweedParser.toArabicDigits(a.page)} • ج ${TajweedParser.toArabicDigits(a.juz)}'
                      : 'p. ${a.page} • J${a.juz}',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: c.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            RichText(
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'UthmanicHafs',
                  fontSize: 19.5,
                  height: 1.75,
                  color: c.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  for (int i = 0; i < words.length; i++) ...[
                    if (i > 0) const TextSpan(text: ' '),
                    TextSpan(
                      text: words[i],
                      style: query.isNotEmpty && QuranSearchService.wordMatchesQuery(words[i], query)
                          ? TextStyle(
                              color: c.primary,
                              fontWeight: FontWeight.w700,
                              backgroundColor: c.accentGold.withValues(alpha: 0.24),
                            )
                          : null,
                    ),
                  ],
                  TextSpan(
                    text: '  ﴿${TajweedParser.toArabicDigits(a.numberInSurah)}﴾',
                    style: TextStyle(
                      fontFamily: 'UthmanicHafs',
                      fontSize: 16,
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
    );
  }
}
