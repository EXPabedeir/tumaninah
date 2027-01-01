import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/adhkar_models.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/tajweed_parser.dart';
import '../widgets/tuma_motion.dart';
import '../widgets/tuma_toast.dart';

class AdhkarScreen extends StatefulWidget {
  final AppState state;
  final ValueNotifier<String?>? categoryNotifier;
  const AdhkarScreen({super.key, required this.state, this.categoryNotifier});

  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  String _selectedCategoryId = 'after_prayer';
  int _activeIndex = 0;
  int _currentCount = 0;
  bool _burstTrigger = false;

  @override
  void initState() {
    super.initState();
    widget.categoryNotifier?.addListener(_onExternalCategoryRequest);
  }

  @override
  void dispose() {
    widget.categoryNotifier?.removeListener(_onExternalCategoryRequest);
    super.dispose();
  }

  void _onExternalCategoryRequest() {
    final target = widget.categoryNotifier?.value;
    if (target != null && mounted) {
      _selectCategory(target);
    }
  }

  List<DhikrItem> _itemsFor(String catId) {
    if (catId == 'custom') return widget.state.customAdhkar;
    final cat = DefaultAdhkarData.categories.firstWhere(
      (c) => c.id == catId,
      orElse: () => DefaultAdhkarData.categories.first,
    );
    return cat.items;
  }

  void _selectCategory(String id) {
    setState(() {
      _selectedCategoryId = id;
      _activeIndex = 0;
      _currentCount = 0;
    });
  }

  void _handleTap(List<DhikrItem> list) {
    if (list.isEmpty) return;
    final idx = _activeIndex.clamp(0, list.length - 1);
    final item = list[idx];

    HapticFeedback.lightImpact();
    widget.state.recordDhikrTap(item.textAr);

    final nextCount = _currentCount + 1;
    if (nextCount >= item.targetCount) {
      HapticFeedback.mediumImpact();
      setState(() => _burstTrigger = true);
      Future.delayed(const Duration(milliseconds: 750), () {
        if (mounted) setState(() => _burstTrigger = false);
      });
      if (widget.state.autoAdvance) {
        if (idx + 1 < list.length) {
          setState(() {
            _activeIndex = idx + 1;
            _currentCount = 0;
          });
          TumaToast.show(
            context,
            widget.state.isAr ? 'تم! انتقل تلقائياً للذكر التالي' : 'Done! Auto-advanced to next Dhikr',
            icon: Icons.auto_awesome_rounded,
            duration: const Duration(milliseconds: 1300),
          );
        } else {
          setState(() {
            _activeIndex = 0;
            _currentCount = 0;
          });
          _showCompletionDialog();
        }
      } else {
        setState(() => _currentCount = nextCount);
      }
    } else {
      setState(() => _currentCount = nextCount);
    }
  }

  void _showCompletionDialog() {
    final ar = widget.state.isAr;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ar ? 'تقبّل الله منك! ✨' : 'Well Done! ✨', textAlign: TextAlign.center),
        content: Text(
          ar
              ? 'أتممت قائمة الأذكار بنجاح — إجمالي أذكارك اليوم الآن ${TajweedParser.toArabicDigits(widget.state.totalAdhkarToday)} ذكراً.'
              : 'You completed this Adhkar list! Total today: ${widget.state.totalAdhkarToday}.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(ar ? 'الحمد لله' : 'Alhamdulillah'),
          ),
        ],
      ),
    );
  }

  void _openAddCustomDhikrSheet() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final textCtrl = TextEditingController();
    final customCountCtrl = TextEditingController();
    int selectedTarget = 33;
    final staged = <({String text, int targetCount})>[];

    final suggestions = [
      (text: ar ? 'أستغفر الله العظيم وأتوب إليه' : 'Astaghfirullah al-Azim', count: 100),
      (text: ar ? 'اللهم صلِّ وسلِّم على نبينا محمد' : 'Allahumma salli ala Muhammad', count: 100),
      (text: ar ? 'لا حول ولا قوة إلا بالله' : 'La hawla wa la quwwata illa billah', count: 33),
      (text: ar ? 'سبحان الله وبحمده، سبحان الله العظيم' : 'SubhanAllahi wa bihamdihi', count: 100),
      (text: ar ? 'لا إله إلا أنت سبحانك إني كنت من الظالمين' : 'La ilaha illa Anta Subhanaka', count: 33),
    ];

    void addCurrentToStage(StateSetter setSheetState) {
      final txt = textCtrl.text.trim();
      if (txt.isEmpty) return;
      final customNum = int.tryParse(customCountCtrl.text.trim());
      final finalTarget = (customNum != null && customNum > 0) ? customNum : selectedTarget;
      setSheetState(() {
        staged.add((text: txt, targetCount: finalTarget));
        textCtrl.clear();
        customCountCtrl.clear();
      });
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.84,
          maxChildSize: 0.94,
          minChildSize: 0.55,
          builder: (_, scrollCtrl) => Padding(
            padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(ctx).viewInsets.bottom + 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(14)),
                      child: Icon(Icons.playlist_add_rounded, color: c.primary, size: 22),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ar ? 'أنشئ قائمة أذكارك الخاصة' : 'Build Your Custom Adhkar List',
                            style: TextStyle(fontSize: 17.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                          ),
                          Text(
                            ar ? 'أضف ذكراً أو أكثر وسينتقل العداد بينهم تلقائياً' : 'Add one or multiple Dhikr — auto-advances smoothly',
                            style: TextStyle(fontSize: 11.5, color: c.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    children: [
                      // Quick 1-Tap Luxury Suggestions
                      Text(
                        ar ? 'إضافة سريعة بلمسة واحدة:' : 'Quick 1-Tap Suggestions:',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.accentGold),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 7,
                        runSpacing: 7,
                        children: suggestions.map((s) {
                          return InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => setSheetState(() => staged.add((text: s.text, targetCount: s.count))),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                              decoration: BoxDecoration(
                                color: c.surfaceGold,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: c.accentGold.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.add_circle_outline_rounded, size: 15, color: c.primary),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      '${s.text} (${ar ? TajweedParser.toArabicDigits(s.count) : s.count})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: c.textPrimary),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Custom Dhikr Input Card
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: c.canvas,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: c.borderSubtle),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(ar ? 'أو اكتب ذكرك وحدد عدده:' : 'Or write your own Dhikr & target:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textPrimary)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: textCtrl,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => addCurrentToStage(setSheetState),
                              decoration: InputDecoration(
                                hintText: ar ? 'اكتب الذكر هنا...' : 'Type your Dhikr here...',
                                filled: true,
                                fillColor: c.surface,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: c.borderSubtle)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: Wrap(
                                    spacing: 6,
                                    children: [7, 33, 100, 1000].map((cnt) {
                                      final sel = selectedTarget == cnt && customCountCtrl.text.isEmpty;
                                      return ChoiceChip(
                                        label: Text(ar ? TajweedParser.toArabicDigits(cnt) : '$cnt', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: sel ? c.textOnPrimary : c.textPrimary)),
                                        selected: sel,
                                        selectedColor: c.primary,
                                        backgroundColor: c.surface,
                                        onSelected: (_) => setSheetState(() {
                                          selectedTarget = cnt;
                                          customCountCtrl.clear();
                                        }),
                                      );
                                    }).toList(),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: customCountCtrl,
                                    keyboardType: TextInputType.number,
                                    onChanged: (_) => setSheetState(() {}),
                                    decoration: InputDecoration(
                                      hintText: ar ? 'عدد مخصص (مثلاً ٤٠)' : 'Custom count (e.g. 40)',
                                      filled: true,
                                      fillColor: c.surface,
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.borderSubtle)),
                                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c.borderSubtle)),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.tonalIcon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: c.surfaceEmerald,
                                    foregroundColor: c.primary,
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: () => addCurrentToStage(setSheetState),
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: Text(ar ? 'أضف للقائمة' : 'Add to List', style: const TextStyle(fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Live Staged List Preview
                      if (staged.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              ar ? 'الأذكار الجاهزة للحفظ (${TajweedParser.toArabicDigits(staged.length)})' : 'Ready to Save (${staged.length})',
                              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: c.primary),
                            ),
                            TextButton(
                              onPressed: () => setSheetState(() => staged.clear()),
                              child: Text(ar ? 'مسح الكل' : 'Clear', style: TextStyle(fontSize: 12, color: c.danger)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...staged.asMap().entries.map((entry) {
                          final i = entry.key;
                          final item = entry.value;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: c.surfaceEmerald.withValues(alpha: 0.6),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: c.primary.withValues(alpha: 0.25)),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 13,
                                  backgroundColor: c.primary,
                                  child: Text(
                                    ar ? TajweedParser.toArabicDigits(i + 1) : '${i + 1}',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: c.textOnPrimary),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(item.text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: c.textPrimary)),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: c.surfaceGold, borderRadius: BorderRadius.circular(999)),
                                  child: Text(
                                    ar ? '${TajweedParser.toArabicDigits(item.targetCount)}×' : '${item.targetCount}×',
                                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.accentGold),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => setSheetState(() => staged.removeAt(i)),
                                  child: Icon(Icons.close_rounded, size: 18, color: c.textSecondary),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: c.primary,
                    foregroundColor: c.textOnPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    // Also include whatever is currently typed in the text box!
                    if (textCtrl.text.trim().isNotEmpty) {
                      final customNum = int.tryParse(customCountCtrl.text.trim());
                      final finalTarget = (customNum != null && customNum > 0) ? customNum : selectedTarget;
                      staged.add((text: textCtrl.text.trim(), targetCount: finalTarget));
                    }
                    if (staged.isEmpty) return;
                    widget.state.addCustomAdhkarBatch(staged);
                    Navigator.pop(ctx);
                    _selectCategory('custom');
                    TumaToast.show(
                      context,
                      ar
                          ? 'تمت إضافة ${TajweedParser.toArabicDigits(staged.length)} إلى أذكارك المخصصة ✨'
                          : 'Added ${staged.length} items to Custom Adhkar ✨',
                      icon: Icons.playlist_add_check_rounded,
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: Text(
                    staged.isNotEmpty
                        ? (ar
                            ? 'حفظ القائمة وبدء التسبيح (${TajweedParser.toArabicDigits(staged.length)})'
                            : 'Save List & Start (${staged.length})')
                        : (ar ? 'حفظ وبدء التسبيح الآن' : 'Save & Start Counting'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDailyLogSheet() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    showModalBottomSheet(
      context: context,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 14),
            Text(ar ? 'سجل أذكار آخر اليوم' : 'Today’s Adhkar Log', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: c.textPrimary)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(18)),
              child: Column(
                children: [
                  Text(
                    ar ? '${TajweedParser.toArabicDigits(widget.state.totalAdhkarToday)} ذكراً' : '${widget.state.totalAdhkarToday} Total',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: c.primary),
                  ),
                  Text(ar ? 'إجمالي تسبيحاتك وأذكارك المسجّلة اليوم' : 'Total Dhikr logged today', style: TextStyle(fontSize: 12, color: c.textSecondary)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (widget.state.todayCounts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(ar ? 'ابدأ التسبيح ليظهر سجل أذكارك اليوم هنا.' : 'Start counting to see your daily breakdown here.', textAlign: TextAlign.center, style: TextStyle(color: c.textSecondary)),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: widget.state.todayCounts.entries
                      .map((e) => ListTile(
                            dense: true,
                            title: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w600)),
                            trailing: Chip(
                              label: Text(ar ? TajweedParser.toArabicDigits(e.value) : '${e.value}'),
                              backgroundColor: c.surfaceGold,
                            ),
                          ))
                      .toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;
    final isTablet = MediaQuery.of(context).size.width >= 820;
    final items = _itemsFor(_selectedCategoryId);
    final activeIdx = items.isEmpty ? 0 : _activeIndex.clamp(0, items.length - 1);
    final current = items.isNotEmpty ? items[activeIdx] : null;
    final nextItem = (items.length > 1 && activeIdx + 1 < items.length) ? items[activeIdx + 1] : null;

    if (isTablet) {
      // Tablet Split-View: Sidebar Categories + Log | Giant Counter Stage
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SizedBox(width: 340, child: _buildSidebar(c, ar)),
              const SizedBox(width: 20),
              Expanded(child: _buildCounterStage(c, ar, items, current, nextItem, activeIdx)),
            ],
          ),
        ),
      );
    }

    // Mobile Clean Layout: Top Category Chips + Giant Auto-Advance Counter
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(ar ? 'الأذكار الذكية' : 'Smart Adhkar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.textPrimary)),
                Row(
                  children: [
                    IconButton(onPressed: _openDailyLogSheet, icon: Icon(Icons.bar_chart_rounded, color: c.primary), tooltip: ar ? 'سجل اليوم' : 'Daily Log'),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: c.primary,
                        foregroundColor: c.textOnPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
                      ),
                      onPressed: _openAddCustomDhikrSheet,
                      icon: const Icon(Icons.playlist_add_rounded, size: 17),
                      label: Text(ar ? 'قائمة أذكار' : 'Add List', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Modern Full-Width Pill Selector (never clips!) + "..." Sheet for all categories
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: c.surfaceSubtle,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.borderSubtle),
              ),
              child: Row(
                children: [
                  Expanded(child: _modernPill(c, 'after_prayer', ar ? 'بعد الصلاة' : 'Prayer')),
                  const SizedBox(width: 4),
                  Expanded(child: _modernPill(c, 'morning', ar ? 'الصباح' : 'Morning')),
                  const SizedBox(width: 4),
                  Expanded(child: _modernPill(c, 'evening', ar ? 'المساء' : 'Evening')),
                  const SizedBox(width: 4),
                  // More categories button ("•••") -> opens full luxury category picker dialog/sheet!
                  InkWell(
                    onTap: _openAllCategoriesSheet,
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: (_selectedCategoryId == 'custom' || _selectedCategoryId == 'kids')
                            ? c.primary
                            : c.surface,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.more_horiz_rounded,
                            size: 19,
                            color: (_selectedCategoryId == 'custom' || _selectedCategoryId == 'kids')
                                ? c.textOnPrimary
                                : c.primary,
                          ),
                          if (_selectedCategoryId == 'custom' || _selectedCategoryId == 'kids') ...[
                            const SizedBox(width: 4),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(color: c.accentGold, shape: BoxShape.circle),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(child: _buildCounterStage(c, ar, items, current, nextItem, activeIdx)),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar(TumaColors c, bool ar) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ar ? 'الأذكار وسجل اليوم' : 'Adhkar & Daily Log', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: c.textPrimary)),
          const SizedBox(height: 12),
          InkWell(
            onTap: _openDailyLogSheet,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Text(
                    ar ? '${TajweedParser.toArabicDigits(widget.state.totalAdhkarToday)} ذكراً اليوم' : '${widget.state.totalAdhkarToday} Today',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: c.primary),
                  ),
                  Text(ar ? 'اضغط لعرض التفصيل الكامل' : 'Tap to view breakdown', style: TextStyle(fontSize: 11.5, color: c.textSecondary)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Expanded(
            child: ListView(
              children: [
                ...DefaultAdhkarData.categories.map((cat) => _sidebarTile(c, cat.id, ar ? cat.titleAr : cat.titleEn, ar ? cat.subtitleAr : cat.subtitleEn)),
                _sidebarTile(c, 'custom', ar ? 'قائمة أذكاري المخصصة' : 'My Custom Adhkar', ar ? '${widget.state.customAdhkar.length} أذكار' : '${widget.state.customAdhkar.length} items'),
              ],
            ),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.textOnPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: _openAddCustomDhikrSheet,
            icon: const Icon(Icons.add_rounded),
            label: Text(ar ? 'اكتب ذكراً مخصصاً' : 'Write Custom Dhikr'),
          ),
        ],
      ),
    );
  }

  Widget _sidebarTile(TumaColors c, String id, String title, String sub) {
    final sel = _selectedCategoryId == id;
    return InkWell(
      onTap: () => _selectCategory(id),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: sel ? c.surfaceGold : c.canvas,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: sel ? c.accentGold : c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: sel ? c.primary : c.textPrimary)),
            Text(sub, style: TextStyle(fontSize: 11, color: c.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildCounterStage(TumaColors c, bool ar, List<DhikrItem> items, DhikrItem? current, DhikrItem? nextItem, int activeIdx) {
    if (current == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ar ? 'لا توجد أذكار مخصصة بعد' : 'No custom Adhkar yet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: c.textPrimary)),
            const SizedBox(height: 10),
            FilledButton(onPressed: _openAddCustomDhikrSheet, child: Text(ar ? 'اكتب أول ذكر الآن' : 'Write Your First Dhikr')),
          ],
        ),
      );
    }

    final ratio = (_currentCount / current.targetCount).clamp(0.0, 1.0);
    final isBig = widget.state.persona == PersonaMode.seniors || widget.state.persona == PersonaMode.kids;
    final textLen = (ar ? current.textAr : current.textEn).length;
    final double adaptiveDhikrFont = ar
        ? (textLen > 240
            ? (isBig ? 21.0 : 18.5)
            : textLen > 120
                ? (isBig ? 23.0 : 20.5)
                : textLen > 50
                    ? (isBig ? 26.0 : 23.0)
                    : (isBig ? 30.0 : 27.0))
        : (textLen > 150 ? 16.5 : 20.0);
    final String? dhikrTitle = ar ? current.titleAr : current.titleEn;
    final String? dhikrNote = ar ? current.noteAr : current.noteEn;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.borderSubtle),
      ),
      child: Column(
        children: [
          // Top Playlist Counter + Interactive Prev/Next Navigation
          Row(
            children: [
              InkWell(
                onTap: activeIdx > 0
                    ? () => setState(() {
                          _activeIndex = activeIdx - 1;
                          _currentCount = 0;
                        })
                    : null,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                  child: Icon(Icons.chevron_right_rounded, size: 18, color: activeIdx > 0 ? c.primary : c.textTertiary),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ar
                      ? 'الذكر ${TajweedParser.toArabicDigits(activeIdx + 1)} من ${TajweedParser.toArabicDigits(items.length)}'
                      : 'Dhikr ${activeIdx + 1} of ${items.length}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: activeIdx < items.length - 1
                    ? () => setState(() {
                          _activeIndex = activeIdx + 1;
                          _currentCount = 0;
                        })
                    : null,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: c.surfaceSubtle, shape: BoxShape.circle),
                  child: Icon(Icons.chevron_left_rounded, size: 18, color: activeIdx < items.length - 1 ? c.primary : c.textTertiary),
                ),
              ),
            ],
          ),

          // Scrollable Dhikr Reading Area (handles Ayat al-Kursi & Al-Baqarah 285-286 with ZERO overflow!)
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: Center(
                key: ValueKey(current.id),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (dhikrTitle != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
                          decoration: BoxDecoration(
                            color: c.surfaceGold,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: c.accentGold.withValues(alpha: 0.45)),
                          ),
                          child: Text(
                            dhikrTitle,
                            style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: c.accentGold),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Text(
                        ar ? current.textAr : current.textEn,
                        textAlign: TextAlign.center,
                        textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
                        style: TextStyle(
                          fontFamily: ar ? 'UthmanicHafs' : null,
                          fontSize: adaptiveDhikrFont,
                          fontWeight: ar ? FontWeight.w600 : FontWeight.bold,
                          color: c.primary,
                          height: ar ? 1.88 : 1.5,
                        ),
                      ),
                      if (dhikrNote != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          dhikrNote,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11.5, color: c.textSecondary, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Giant Calm Tap Counter Circle with Breathing Ring, Pressable Spring & Star Burst!
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Stack(
              alignment: Alignment.center,
              children: [
                TumaStarBurst(trigger: _burstTrigger, color: c.accentGold),
                TumaBreathingRing(
                  active: true,
                  glowColor: c.accentGold,
                  padding: 10,
                  child: TumaPressable(
                    onTap: () => _handleTap(items),
                    pressedScale: 0.94,
                    haptic: false,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: isBig ? 186 : 168,
                          height: isBig ? 186 : 168,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: ratio),
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutCubic,
                            builder: (_, val, _) => CircularProgressIndicator(
                              value: val,
                              strokeWidth: 7,
                              backgroundColor: c.surfaceGold,
                              color: c.primary,
                            ),
                          ),
                        ),
                        Container(
                          width: isBig ? 164 : 148,
                          height: isBig ? 164 : 148,
                          decoration: BoxDecoration(
                            color: c.surfaceEmerald,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.accentGold, width: 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              TumaAnimatedCounter(
                                text: ar ? TajweedParser.toArabicDigits(_currentCount) : '$_currentCount',
                                style: TextStyle(fontSize: isBig ? 54 : 48, fontWeight: FontWeight.bold, color: c.primary),
                              ),
                              Text(
                                ar ? 'من ${TajweedParser.toArabicDigits(current.targetCount)}' : 'of ${current.targetCount}',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.accentGold),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Next-Up Auto-Advance Preview + Reset
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(color: c.canvas, borderRadius: BorderRadius.circular(14)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    nextItem != null
                        ? (ar ? 'التالي تلقائياً: ${nextItem.textAr} (${TajweedParser.toArabicDigits(nextItem.targetCount)})' : 'Up next: ${nextItem.textEn} (${nextItem.targetCount})')
                        : (ar ? 'آخر ذكر في القائمة • انقر للإتمام ✨' : 'Final Dhikr in list • Tap to finish ✨'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.textPrimary),
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (current.isCustom)
                      IconButton(
                        tooltip: ar ? 'حذف هذا الذكر' : 'Delete Dhikr',
                        onPressed: () {
                          widget.state.deleteCustomDhikr(current.id);
                          setState(() {
                            _activeIndex = 0;
                            _currentCount = 0;
                          });
                        },
                        icon: Icon(Icons.delete_outline_rounded, size: 19, color: c.danger),
                      ),
                    TextButton(
                      onPressed: () => setState(() => _currentCount = 0),
                      child: Text(ar ? 'تصفير' : 'Reset', style: TextStyle(color: c.primary, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _modernPill(TumaColors c, String id, String label) {
    final sel = _selectedCategoryId == id;
    return InkWell(
      onTap: () => _selectCategory(id),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: sel ? c.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          boxShadow: sel
              ? [BoxShadow(color: c.primary.withValues(alpha: 0.22), blurRadius: 8, offset: const Offset(0, 3))]
              : null,
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: sel ? FontWeight.bold : FontWeight.w600,
            color: sel ? c.textOnPrimary : c.textSecondary,
          ),
        ),
      ),
    );
  }

  void _openAllCategoriesSheet() {
    final c = TumaColors.of(context);
    final ar = widget.state.isAr;

    final entries = [
      (
        id: 'after_prayer',
        title: ar ? 'أذكار بعد الصلاة' : 'After Prayer Adhkar',
        subtitle: ar ? 'سبحان الله • الحمد لله • الله أكبر' : 'SubhanAllah • Alhamdulillah • Allahu Akbar',
        count: _itemsFor('after_prayer').length,
        icon: Icons.mosque_rounded,
      ),
      (
        id: 'morning',
        title: ar ? 'أذكار الصباح' : 'Morning Adhkar',
        subtitle: ar ? 'حصن المسلم في بداية اليوم' : 'Peace & protection for your morning',
        count: _itemsFor('morning').length,
        icon: Icons.wb_sunny_rounded,
      ),
      (
        id: 'evening',
        title: ar ? 'أذكار المساء' : 'Evening Adhkar',
        subtitle: ar ? 'سكينة وطمأنينة آخر اليوم' : 'Calm & serenity for your evening',
        count: _itemsFor('evening').length,
        icon: Icons.nights_stay_rounded,
      ),
      (
        id: 'custom',
        title: ar ? 'أذكاري المخصصة' : 'My Custom Adhkar',
        subtitle: ar ? 'الأذكار التي أضفتها بعددك الخاص' : 'Your personal custom Dhikr list',
        count: widget.state.customAdhkar.length,
        icon: Icons.edit_note_rounded,
      ),
      (
        id: 'kids',
        title: ar ? 'أذكار البطل الصغير ⭐' : 'Kids Easy Adhkar ⭐',
        subtitle: ar ? 'أذكار قصيرة ومحببة للأطفال' : 'Short joyful Dhikr for kids',
        count: _itemsFor('kids').length,
        icon: Icons.stars_rounded,
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: c.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
            const SizedBox(height: 16),
            Text(
              ar ? 'اختر باقة الأذكار' : 'Choose Adhkar Collection',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: c.textPrimary),
            ),
            const SizedBox(height: 14),
            ...entries.map((e) {
              final sel = _selectedCategoryId == e.id;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    Navigator.pop(ctx);
                    _selectCategory(e.id);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                    decoration: BoxDecoration(
                      color: sel ? c.surfaceEmerald : c.canvas,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: sel ? c.primary : c.borderSubtle, width: sel ? 1.6 : 1),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: sel ? c.primary : c.surfaceGold,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(e.icon, size: 20, color: sel ? c.textOnPrimary : c.accentGold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.title, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold, color: sel ? c.primary : c.textPrimary)),
                              const SizedBox(height: 2),
                              Text(e.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: c.textSecondary)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: sel ? c.primary.withValues(alpha: 0.14) : c.surfaceSubtle,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            ar ? '${TajweedParser.toArabicDigits(e.count)} ذكر' : '${e.count}',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: sel ? c.primary : c.textSecondary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 4),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: c.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                _openAddCustomDhikrSheet();
              },
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(ar ? 'اكتب ذكراً خاصاً جديداً' : 'Create Custom Dhikr', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
