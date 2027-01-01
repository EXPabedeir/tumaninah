import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';
import '../services/quran_search_service.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';

/// Shows a calm, luxury, Arabic-smart Quran Ayah/Word/Opening Search bottom sheet.
/// Supports 3 modes: All (smart-ranked), Ayah Start (`بداية الآية`), and Exact Word (`كلمة كاملة`).
Future<void> showQuranSearchSheet(
  BuildContext context, {
  required bool isAr,
  required void Function(AyahModel ayah) onSelectAyah,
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
    ),
  );
}

class _QuranSearchSheetBody extends StatefulWidget {
  final bool isAr;
  final void Function(AyahModel ayah) onSelectAyah;

  const _QuranSearchSheetBody({
    required this.isAr,
    required this.onSelectAyah,
  });

  @override
  State<_QuranSearchSheetBody> createState() => _QuranSearchSheetBodyState();
}

class _QuranSearchSheetBodyState extends State<_QuranSearchSheetBody> {
  static final List<String> _recentQueries = [];

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  QuranSearchMode _mode = QuranSearchMode.all;
  List<QuranSearchResult> _results = const [];

  static const _quickSuggestionsAr = [
    'الله لا إله إلا هو',
    'إن مع العسر',
    'ربنا آتنا',
    'يا أيها الذين آمنوا',
    'قل هو الله',
    'فبأي آلاء',
    'الصلاة',
    'سبحان الذي',
  ];

  @override
  void initState() {
    super.initState();
    // Pre-warm index cleanly right when sheet opens (~20ms once)
    QuranSearchService.instance.ensureBuilt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _runSearch(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      setState(() => _results = const []);
      return;
    }
    final res = QuranSearchService.instance.search(trimmed, mode: _mode, limit: 80);
    setState(() => _results = res);
  }

  void _applyQuery(String q) {
    HapticFeedback.selectionClick();
    _controller.text = q;
    _controller.selection = TextSelection.collapsed(offset: q.length);
    _runSearch(q);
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
                          ar ? 'البحث في القرآن الكريم' : 'Search the Holy Quran',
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

            // Search Input Box
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                textDirection: TextDirection.rtl,
                textInputAction: TextInputAction.search,
                onChanged: _runSearch,
                onSubmitted: (v) {
                  _recordRecent(v);
                  _runSearch(v);
                },
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
                decoration: InputDecoration(
                  hintText: ar ? 'اكتب كلمة من الآية أو بدايتها (بدون تشكيل)...' : 'Type an Arabic word or Ayah opening...',
                  hintStyle: TextStyle(fontSize: 13.5, color: c.textSecondary),
                  prefixIcon: Icon(Icons.search_rounded, color: c.primary),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.cancel_rounded, size: 19, color: c.textSecondary),
                          onPressed: () {
                            _controller.clear();
                            _runSearch('');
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

            // 3-Mode Filter Pills (All / Ayah Start / Exact Word) + Live Count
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
                            label: ar ? 'الكل' : 'All',
                            icon: Icons.auto_awesome_rounded,
                            selected: _mode == QuranSearchMode.all,
                            onTap: () {
                              setState(() => _mode = QuranSearchMode.all);
                              _runSearch(_controller.text);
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
                              _runSearch(_controller.text);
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
                              _runSearch(_controller.text);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (query.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: c.surfaceEmerald,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        ar
                            ? '${TajweedParser.toArabicDigits(_results.length)}${_results.length >= 80 ? '+' : ''} آية'
                            : '${_results.length}${_results.length >= 80 ? '+' : ''}',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.primary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Divider(height: 1, color: c.borderSubtle),

            // Body: Suggestions (Empty State) OR Search Results
            Expanded(
              child: query.isEmpty
                  ? _buildEmptySuggestions(c, ar)
                  : _results.isEmpty
                      ? _buildNoMatches(c, ar)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: _results.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (_, idx) => _buildResultCard(c, ar, _results[idx], query),
                        ),
            ),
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
          ar ? 'بحث سريع عن آيات وكلمات شائعة' : 'Quick Search Suggestions',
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
                      ? 'ابحث بدون تشكيل أو همزات — مثلاً «الرحمن» أو «الصلاة» أو اختر «بداية الآية» للوصول لأي آية تبدأ بكلمات محددة.'
                      : 'Search without diacritics or hamzas — tap “Ayah Start” to filter verses starting with your exact words.',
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
              ar ? 'لا توجد آيات مطابقة لهذا البحث' : 'No matching verses found',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            const SizedBox(height: 4),
            Text(
              ar ? 'جرّب التبديل إلى «الكل» أو تقليل عدد الكلمات' : 'Try switching to “All” or using fewer words',
              style: TextStyle(fontSize: 12.5, color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(TumaColors c, bool ar, QuranSearchResult res, String query) {
    final a = res.ayah;
    final words = res.cleanUthmaniText.split(' ');

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        _recordRecent(query);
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
            color: res.isStartMatch ? c.primary.withValues(alpha: 0.4) : c.borderSubtle,
            width: res.isStartMatch ? 1.2 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top Meta Row: Surah + Ayah + Optional "بداية آية" badge + Page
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
                if (res.isStartMatch) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: c.surfaceGold,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      ar ? 'بداية آية' : 'Start',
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
            // Highlighted Uthmani Verse Preview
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
                      style: QuranSearchService.wordMatchesQuery(words[i], query)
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
