import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../services/quran_repository.dart';
import '../services/quran_search_service.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';

/// Unified Smart Index & Search Sheet — ONE single search box for EVERYTHING:
/// Surah name or number, Page number (`167`, `ص 50`), Juz (`جزء 30`), Surah:Ayah (`البقرة 255`),
/// Ayah opening, or any word! Shows full Surah Cards first + paginated matching Ayahs right below.
/// When empty, shows the clean 3-tab Mushaf Index (Surahs | 30 Juz | Bookmarks).
Future<void> showQuranSearchSheet(
  BuildContext context, {
  required bool isAr,
  required List<int> bookmarkedPages,
  int initialTab = 0,
  bool autofocusSearch = true,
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
    builder: (_) => _UnifiedMushafSearchBody(
      isAr: isAr,
      bookmarkedPages: bookmarkedPages,
      initialTab: initialTab,
      autofocusSearch: autofocusSearch,
      onSelectAyah: onSelectAyah,
      onJumpToPage: onJumpToPage,
    ),
  );
}

class _UnifiedMushafSearchBody extends StatefulWidget {
  final bool isAr;
  final List<int> bookmarkedPages;
  final int initialTab;
  final bool autofocusSearch;
  final void Function(AyahModel ayah) onSelectAyah;
  final void Function(int page) onJumpToPage;

  const _UnifiedMushafSearchBody({
    required this.isAr,
    required this.bookmarkedPages,
    required this.initialTab,
    required this.autofocusSearch,
    required this.onSelectAyah,
    required this.onJumpToPage,
  });

  @override
  State<_UnifiedMushafSearchBody> createState() => _UnifiedMushafSearchBodyState();
}

class _UnifiedMushafSearchBodyState extends State<_UnifiedMushafSearchBody> {
  static const int _pageSize = 20;

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  late int _browseTab;
  Timer? _debounce;
  QuranSearchMode _mode = QuranSearchMode.all;
  SmartSearchResponse _response = const SmartSearchResponse();
  int _visibleAyahCount = _pageSize;

  @override
  void initState() {
    super.initState();
    _browseTab = widget.initialTab.clamp(0, 2);
    QuranSearchService.instance.ensureBuilt();
    _scrollController.addListener(_onScrollPagination);
    if (widget.autofocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNode.requestFocus();
      });
    }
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

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.isAr;
    final query = _controller.text.trim();
    final isSearching = query.isNotEmpty;
    final maxSheetHeight = MediaQuery.of(context).size.height * 0.88;

    return SizedBox(
      height: maxSheetHeight,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          ar ? 'فهرس المصحف والبحث الذكي' : 'Mushaf Index & Smart Search',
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

            // ONE SINGLE UNIFIED SMART SEARCH BOX (Surah / Number / Page / Juz / Ayah / Word)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
                textInputAction: TextInputAction.search,
                onChanged: _scheduleSearch,
                onSubmitted: _runSearchNow,
                style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: ar
                      ? 'ابحث باسم سورة أو رقمها، صفحة، جزء، أو كلمة من آية...'
                      : 'Search Surah, number, page, Juz, or Ayah word...',
                  hintStyle: TextStyle(fontSize: 12.8, color: c.textSecondary),
                  prefixIcon: Icon(Icons.search_rounded, color: c.primary),
                  suffixIcon: isSearching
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

            if (!isSearching) ...[
              // Clean 3-Tab Index Selector when search box is empty
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SegmentedButton<int>(
                  segments: [
                    ButtonSegment(value: 0, label: Text(ar ? 'السور' : 'Surahs')),
                    ButtonSegment(value: 1, label: Text(ar ? 'الأجزاء ٣٠' : '30 Juz')),
                    ButtonSegment(value: 2, label: Text(ar ? 'العلامات' : 'Saved')),
                  ],
                  selected: {_browseTab},
                  onSelectionChanged: (s) => setState(() => _browseTab = s.first),
                ),
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: c.borderSubtle),
              Expanded(child: _buildBrowseTabContent(c, ar)),
            ] else ...[
              // Smart Search Filter Pills + Total Count when user is typing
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
                    if (_response.ayahResults.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: c.surfaceEmerald,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          ar
                              ? '${TajweedParser.toArabicDigits(_response.ayahResults.length)} آية'
                              : '${_response.ayahResults.length}',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.primary),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Divider(height: 1, color: c.borderSubtle),
              Expanded(
                child: _response.isEmpty
                    ? _buildNoMatches(c, ar)
                    : _buildUnifiedResultsList(c, ar, query),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBrowseTabContent(TumaColors c, bool ar) {
    if (_browseTab == 0) {
      final surahs = QuranRepository.instance.surahs;
      return ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: surahs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, i) => _buildSurahCard(c, ar, surahs[i]),
      );
    }
    if (_browseTab == 1) {
      return GridView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.55,
        ),
        itemCount: 30,
        itemBuilder: (_, idx) {
          final juzNum = idx + 1;
          final startPg = QuranSearchService.juzStartPages[idx];
          return InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              Navigator.pop(context);
              widget.onJumpToPage(startPg);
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
      );
    }
    if (widget.bookmarkedPages.isEmpty) {
      return Center(
        child: Text(
          ar ? 'لا توجد علامات محفوظة بعد' : 'No bookmarks saved yet',
          style: TextStyle(color: c.textSecondary),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: widget.bookmarkedPages.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, i) {
        final pg = widget.bookmarkedPages[i];
        final ayahs = QuranRepository.instance.ayahsForPage(pg);
        final sTitle = ayahs.isNotEmpty
            ? (ar ? TajweedParser.cleanArabicTitle(ayahs.first.surahNameAr) : ayahs.first.surahNameEn)
            : '';
        return InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            Navigator.pop(context);
            widget.onJumpToPage(pg);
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
    );
  }

  /// Full, refined Surah Card widget — used BOTH in the Surahs browse list AND in smart search results!
  Widget _buildSurahCard(TumaColors c, bool ar, SurahModel s, {bool highlightBorder = false}) {
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        Navigator.pop(context);
        widget.onJumpToPage(s.startPage);
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: highlightBorder ? c.surfaceEmerald.withValues(alpha: 0.45) : c.canvas,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: highlightBorder ? c.primary.withValues(alpha: 0.4) : c.borderSubtle,
            width: highlightBorder ? 1.2 : 1.0,
          ),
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
  }

  Widget _buildUnifiedResultsList(TumaColors c, bool ar, String query) {
    final hasSmartTop = _response.directPage != null ||
        _response.directJuz != null ||
        _response.directAyah != null ||
        _response.matchingSurahs.isNotEmpty;
    final totalAyahs = _response.ayahResults.length;
    final shownAyahs = math.min(_visibleAyahCount, totalAyahs);
    final hasMore = shownAyahs < totalAyahs;

    final itemCount = (hasSmartTop ? 1 : 0) + (totalAyahs > 0 && hasSmartTop ? 1 : 0) + shownAyahs + (hasMore ? 1 : 0);

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, idx) {
        int cursor = idx;
        if (hasSmartTop) {
          if (cursor == 0) {
            return _buildSmartTopSection(c, ar);
          }
          cursor -= 1;
          if (totalAyahs > 0) {
            if (cursor == 0) {
              return Row(
                children: [
                  Icon(Icons.format_quote_rounded, size: 15, color: c.primary),
                  const SizedBox(width: 5),
                  Text(
                    ar
                        ? 'الآيات والكلمات المطابقة (${TajweedParser.toArabicDigits(totalAyahs)})'
                        : 'Matching Ayahs ($totalAyahs)',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
                  ),
                ],
              );
            }
            cursor -= 1;
          }
        }
        if (cursor < shownAyahs) {
          return _buildResultCard(c, ar, _response.ayahResults[cursor], query);
        }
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

  Widget _buildSmartTopSection(TumaColors c, bool ar) {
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
              Navigator.pop(context);
              widget.onJumpToPage(_response.directJuz!.startPage);
            },
          ),
          const SizedBox(height: 8),
        ],
        if (_response.matchingSurahs.isNotEmpty) ...[
          Row(
            children: [
              Icon(Icons.menu_book_rounded, size: 15, color: c.primary),
              const SizedBox(width: 5),
              Text(
                ar ? 'السور المطابقة' : 'Matching Surahs',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (int i = 0; i < _response.matchingSurahs.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _buildSurahCard(c, ar, _response.matchingSurahs[i], highlightBorder: true),
          ],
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
