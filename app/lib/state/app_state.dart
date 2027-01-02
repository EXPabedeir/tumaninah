import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/adhkar_models.dart';
import '../services/widget_sync_service.dart';

enum PersonaMode { kids, youth, seniors }
enum MushafViewMode { verseByVerse, fullPage }
enum TajweedDisplayMode { coloredOnly, textOnly, coloredAndText }

class GiftItem {
  final String id;
  final String emoji;
  final String nameAr;
  final String nameEn;
  final int cost;

  const GiftItem({
    required this.id,
    required this.emoji,
    required this.nameAr,
    required this.nameEn,
    required this.cost,
  });

  static List<GiftItem> forGender(bool isBoy) => [
        const GiftItem(id: 'candy', emoji: '🍭', nameAr: 'مصاصة أو كاندي', nameEn: 'Lollipop or Candy', cost: 20),
        const GiftItem(id: 'choco', emoji: '🍫', nameAr: 'شوكولاتة لذيذة', nameEn: 'Chocolate Bar', cost: 30),
        const GiftItem(id: 'cake', emoji: '🍰', nameAr: 'قطعة كيكة', nameEn: 'Slice of Cake', cost: 50),
        GiftItem(
          id: 'toy',
          emoji: isBoy ? '🦸‍♂️' : '🪆',
          nameAr: isBoy ? 'لعبة بطل خارق' : 'عروسة لعبة جميلة',
          nameEn: isBoy ? 'Superhero Toy' : 'Pretty Doll',
          cost: 150,
        ),
      ];
}

class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;
  bool _initialized = false;

  bool get initialized => _initialized;

  // Onboarding & Core Preferences
  bool onboardingDone = false;
  ThemeMode themeMode = ThemeMode.light;
  String languageCode = 'ar'; // 'ar' or 'en'
  PersonaMode persona = PersonaMode.youth;
  bool childIsBoy = true;

  // Mushaf Preferences
  MushafViewMode mushafViewMode = MushafViewMode.fullPage;
  double fontSize = 24.0;
  double fontHeightScale = 1.0; // 0.90..1.18 vertical glyph height stretch
  double tajweedLabelOffset = 0.0; // -12..+12 px vertical fine-tune for written Tajweed labels (+ = higher)
  String mushafFontFamily = 'UthmanicHafs'; // 'UthmanicHafs' (KFGQPC Uthman Taha) or 'AmiriQuran'
  bool showOrnateBorder = false; // false = full-width edge-to-edge max readability; true = ornate chain border
  TajweedDisplayMode tajweedMode = TajweedDisplayMode.coloredOnly;
  bool get tajweedEnabled => tajweedMode != TajweedDisplayMode.textOnly;
  String reciterId = 'husary_muallim';
  double playbackSpeed = 1.0; // 0.25, 0.50, 0.75, 1.0, 1.25, 1.5
  int repeatCount = 0; // 0 = continuous recitation (no repeat); 3 in Kids mode
  bool repeatPromptShown = false;
  int lastPage = 1; // Starts on Surah Al-Fatiha (Page 1)
  List<int> bookmarkedPages = [1, 293, 562];

  // Mutashabihat, Sticky Notes, Ayah Highlighter & Freehand Pen Ink
  bool showMutashabihat = true;
  bool showNotes = true;
  Map<int, String> ayahNotes = {}; // globalAyahNumber -> note text
  Map<int, int> ayahHighlights = {}; // globalAyahNumber -> color index (0..3)
  Map<int, List<Map<String, dynamic>>> pageInkStrokes = {}; // pageNum -> normalized strokes

  // Adhkar & Daily Count Log
  List<DhikrItem> customAdhkar = [];
  Map<String, int> todayCounts = {}; // dhikrText -> count completed today
  int dailyAdhkarGoal = 300;
  bool autoAdvance = true;

  // Kids Points & Requested Gifts (v2 Ready)
  int kidsPoints = 65;
  List<String> requestedGifts = [];

  bool get isAr => languageCode == 'ar';
  Locale get locale => Locale(languageCode);

  int get totalAdhkarToday => todayCounts.values.fold(0, (a, b) => a + b);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    onboardingDone = _prefs.getBool('onboardingDone') ?? false;
    final tm = _prefs.getString('themeMode') ?? 'light';
    themeMode = tm == 'dark'
        ? ThemeMode.dark
        : tm == 'system'
            ? ThemeMode.system
            : ThemeMode.light;
    languageCode = _prefs.getString('languageCode') ?? 'ar';
    final pIdx = _prefs.getInt('persona') ?? PersonaMode.youth.index;
    persona = PersonaMode.values[pIdx.clamp(0, PersonaMode.values.length - 1)];
    childIsBoy = _prefs.getBool('childIsBoy') ?? true;

    final vmIdx = _prefs.getInt('mushafViewMode') ?? MushafViewMode.fullPage.index;
    mushafViewMode = MushafViewMode.values[vmIdx.clamp(0, 1)];
    fontSize = _prefs.getDouble('fontSize') ?? 24.0;
    fontHeightScale = (_prefs.getDouble('fontHeightScale') ?? 1.0).clamp(0.90, 1.18);
    tajweedLabelOffset = (_prefs.getDouble('tajweedLabelOffset') ?? 0.0).clamp(-12.0, 12.0);
    final savedFont = _prefs.getString('mushafFontFamily');
    mushafFontFamily = (savedFont == 'UthmanicHafs' || savedFont == 'AmiriQuran') ? savedFont! : 'UthmanicHafs';
    showOrnateBorder = _prefs.getBool('showOrnateBorder') ?? false;
    final tmModeIdx = _prefs.getInt('tajweedMode');
    if (tmModeIdx != null) {
      tajweedMode = TajweedDisplayMode.values[tmModeIdx.clamp(0, TajweedDisplayMode.values.length - 1)];
    } else {
      final legacyEnabled = _prefs.getBool('tajweedEnabled') ?? true;
      tajweedMode = legacyEnabled ? TajweedDisplayMode.coloredOnly : TajweedDisplayMode.textOnly;
    }
    reciterId = _prefs.getString('reciterId') ?? 'husary_muallim';
    playbackSpeed = (_prefs.getDouble('playbackSpeed') ?? 1.0).clamp(0.25, 1.0);
    repeatCount = _prefs.getInt('repeatCount') ?? (persona == PersonaMode.kids ? 3 : 0);
    repeatPromptShown = _prefs.getBool('repeatPromptShown') ?? false;
    lastPage = _prefs.getInt('lastPage') ?? 1;
    autoAdvance = _prefs.getBool('autoAdvance') ?? true;
    kidsPoints = _prefs.getInt('kidsPoints') ?? 65;
    showMutashabihat = _prefs.getBool('showMutashabihat') ?? true;
    showNotes = _prefs.getBool('showNotes') ?? true;

    final notesRaw = _prefs.getString('ayahNotes');
    if (notesRaw != null) {
      final m = jsonDecode(notesRaw) as Map<String, dynamic>;
      ayahNotes = m.map((k, v) => MapEntry(int.parse(k), v.toString()));
    }
    final hlRaw = _prefs.getString('ayahHighlights');
    if (hlRaw != null) {
      final m = jsonDecode(hlRaw) as Map<String, dynamic>;
      ayahHighlights = m.map((k, v) => MapEntry(int.parse(k), v as int));
    }
    final inkRaw = _prefs.getString('pageInkStrokes');
    if (inkRaw != null) {
      final m = jsonDecode(inkRaw) as Map<String, dynamic>;
      pageInkStrokes = m.map((k, v) => MapEntry(
            int.parse(k),
            (v as List<dynamic>).map((e) => Map<String, dynamic>.from(e as Map)).toList(),
          ));
    }

    final bmRaw = _prefs.getStringList('bookmarkedPages');
    if (bmRaw != null) {
      bookmarkedPages = bmRaw.map((e) => int.tryParse(e) ?? 1).toList();
    }

    final customRaw = _prefs.getString('customAdhkar');
    if (customRaw != null) {
      final list = jsonDecode(customRaw) as List<dynamic>;
      customAdhkar = list.map((e) => DhikrItem.fromJson(e as Map<String, dynamic>)).toList();
    } else {
      customAdhkar = const [
        DhikrItem(id: 'c1', textAr: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ', textEn: 'SubhanAllahi wa bihamdihi', targetCount: 33, categoryId: 'custom', isCustom: true),
        DhikrItem(id: 'c2', textAr: 'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ وَأَتُوبُ إِلَيْهِ', textEn: 'Astaghfirullaha al-Azim', targetCount: 100, categoryId: 'custom', isCustom: true),
      ];
    }

    final todayKey = _todayDateKey();
    final countsRaw = _prefs.getString('counts_$todayKey');
    if (countsRaw != null) {
      final map = jsonDecode(countsRaw) as Map<String, dynamic>;
      todayCounts = map.map((k, v) => MapEntry(k, v as int));
    }

    requestedGifts = _prefs.getStringList('requestedGifts') ?? [];
    _initialized = true;
    notifyListeners();
    _syncNativeWidget();
  }

  void _syncNativeWidget() {
    WidgetSyncService.sync(
      lastPage: lastPage,
      todayAdhkar: totalAdhkarToday,
      dailyGoal: dailyAdhkarGoal,
    );
  }

  String _todayDateKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  void completeOnboarding() {
    onboardingDone = true;
    _prefs.setBool('onboardingDone', true);
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _prefs.setString('themeMode', mode == ThemeMode.dark ? 'dark' : mode == ThemeMode.system ? 'system' : 'light');
    notifyListeners();
  }

  void setLanguage(String code) {
    languageCode = code;
    _prefs.setString('languageCode', code);
    notifyListeners();
  }

  void setPersona(PersonaMode mode) {
    persona = mode;
    _prefs.setInt('persona', mode.index);
    // Apply smart UX presets automatically!
    if (mode == PersonaMode.kids) {
      mushafViewMode = MushafViewMode.verseByVerse;
      fontSize = 28.0;
      tajweedMode = TajweedDisplayMode.coloredAndText;
      reciterId = 'minshawi_murattal';
      repeatCount = 3;
    } else if (mode == PersonaMode.seniors) {
      mushafViewMode = MushafViewMode.verseByVerse;
      fontSize = 32.0;
      tajweedMode = TajweedDisplayMode.coloredOnly;
      repeatCount = 0;
    } else {
      fontSize = 24.0;
      repeatCount = 0;
    }
    _prefs.setInt('mushafViewMode', mushafViewMode.index);
    _prefs.setDouble('fontSize', fontSize);
    _prefs.setInt('tajweedMode', tajweedMode.index);
    _prefs.setBool('tajweedEnabled', tajweedEnabled);
    _prefs.setString('reciterId', reciterId);
    _prefs.setInt('repeatCount', repeatCount);
    notifyListeners();
  }

  void setChildGender(bool isBoy) {
    childIsBoy = isBoy;
    _prefs.setBool('childIsBoy', isBoy);
    notifyListeners();
  }

  void setMushafViewMode(MushafViewMode mode) {
    mushafViewMode = mode;
    _prefs.setInt('mushafViewMode', mode.index);
    notifyListeners();
  }

  void setFontSize(double size) {
    fontSize = size.clamp(18.0, 52.0);
    _prefs.setDouble('fontSize', fontSize);
    notifyListeners();
  }

  void setFontHeightScale(double scale) {
    fontHeightScale = scale.clamp(0.90, 1.18);
    _prefs.setDouble('fontHeightScale', fontHeightScale);
    notifyListeners();
  }

  void setTajweedLabelOffset(double offset) {
    tajweedLabelOffset = offset.clamp(-12.0, 12.0);
    _prefs.setDouble('tajweedLabelOffset', tajweedLabelOffset);
    notifyListeners();
  }

  void setMushafFontFamily(String family) {
    if (family != 'AmiriQuran' && family != 'UthmanicHafs') return;
    mushafFontFamily = family;
    _prefs.setString('mushafFontFamily', family);
    notifyListeners();
  }

  void setShowOrnateBorder(bool val) {
    showOrnateBorder = val;
    _prefs.setBool('showOrnateBorder', val);
    notifyListeners();
  }

  void setTajweedMode(TajweedDisplayMode mode) {
    tajweedMode = mode;
    _prefs.setInt('tajweedMode', mode.index);
    _prefs.setBool('tajweedEnabled', tajweedEnabled);
    notifyListeners();
  }

  void setTajweedEnabled(bool val) {
    setTajweedMode(val ? TajweedDisplayMode.coloredOnly : TajweedDisplayMode.textOnly);
  }

  void setReciter(String id) {
    reciterId = id;
    _prefs.setString('reciterId', id);
    notifyListeners();
  }

  void setPlaybackSpeed(double speed) {
    playbackSpeed = speed.clamp(0.25, 1.0);
    _prefs.setDouble('playbackSpeed', playbackSpeed);
    notifyListeners();
  }

  void setShowMutashabihat(bool val) {
    showMutashabihat = val;
    _prefs.setBool('showMutashabihat', val);
    notifyListeners();
  }

  void setShowNotes(bool val) {
    showNotes = val;
    _prefs.setBool('showNotes', val);
    notifyListeners();
  }

  void setAyahNote(int globalAyah, String? note) {
    final trimmed = (note ?? '').trim();
    if (trimmed.isEmpty) {
      ayahNotes.remove(globalAyah);
    } else {
      ayahNotes[globalAyah] = trimmed;
    }
    _prefs.setString('ayahNotes', jsonEncode(ayahNotes.map((k, v) => MapEntry(k.toString(), v))));
    notifyListeners();
  }

  void setAyahHighlight(int globalAyah, int? colorIndex) {
    if (colorIndex == null) {
      ayahHighlights.remove(globalAyah);
    } else {
      ayahHighlights[globalAyah] = colorIndex;
    }
    _prefs.setString('ayahHighlights', jsonEncode(ayahHighlights.map((k, v) => MapEntry(k.toString(), v))));
    notifyListeners();
  }

  void addPageInkStroke(int page, Map<String, dynamic> stroke) {
    final existing = List<Map<String, dynamic>>.from(pageInkStrokes[page] ?? const []);
    existing.add(stroke);
    pageInkStrokes[page] = existing;
    _savePageInk();
    notifyListeners();
  }

  void undoPageInkStroke(int page) {
    final existing = pageInkStrokes[page];
    if (existing == null || existing.isEmpty) return;
    final copy = List<Map<String, dynamic>>.from(existing)..removeLast();
    if (copy.isEmpty) {
      pageInkStrokes.remove(page);
    } else {
      pageInkStrokes[page] = copy;
    }
    _savePageInk();
    notifyListeners();
  }

  void clearPageInkStrokes(int page) {
    pageInkStrokes.remove(page);
    _savePageInk();
    notifyListeners();
  }

  void _savePageInk() {
    _prefs.setString('pageInkStrokes', jsonEncode(pageInkStrokes.map((k, v) => MapEntry(k.toString(), v))));
  }

  void setRepeatCount(int count) {
    repeatCount = count;
    _prefs.setInt('repeatCount', count);
    notifyListeners();
  }

  void markRepeatPromptShown() {
    repeatPromptShown = true;
    _prefs.setBool('repeatPromptShown', true);
    notifyListeners();
  }

  Timer? _widgetSyncDebounce;

  void setLastPage(int page, {bool silent = false}) {
    lastPage = page.clamp(1, 604);
    _prefs.setInt('lastPage', lastPage);
    if (!silent) {
      notifyListeners();
    }
    // Debounce Android Home Widget broadcast so rapid page swiping has ZERO platform channel jank!
    _widgetSyncDebounce?.cancel();
    _widgetSyncDebounce = Timer(const Duration(seconds: 2), _syncNativeWidget);
  }

  void toggleBookmark(int page) {
    if (bookmarkedPages.contains(page)) {
      bookmarkedPages.remove(page);
    } else {
      bookmarkedPages.add(page);
      bookmarkedPages.sort();
    }
    _prefs.setStringList('bookmarkedPages', bookmarkedPages.map((e) => e.toString()).toList());
    notifyListeners();
  }

  void addCustomDhikr(String text, int targetCount) {
    final item = DhikrItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      textAr: text.trim(),
      textEn: text.trim(),
      targetCount: targetCount,
      categoryId: 'custom',
      isCustom: true,
    );
    customAdhkar = [...customAdhkar, item];
    _prefs.setString('customAdhkar', jsonEncode(customAdhkar.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  void addCustomAdhkarBatch(List<({String text, int targetCount})> entries) {
    if (entries.isEmpty) return;
    final baseTs = DateTime.now().millisecondsSinceEpoch;
    final newItems = <DhikrItem>[];
    for (int i = 0; i < entries.length; i++) {
      final t = entries[i].text.trim();
      if (t.isEmpty) continue;
      newItems.add(DhikrItem(
        id: 'custom_${baseTs}_$i',
        textAr: t,
        textEn: t,
        targetCount: entries[i].targetCount.clamp(1, 100000),
        categoryId: 'custom',
        isCustom: true,
      ));
    }
    if (newItems.isEmpty) return;
    customAdhkar = [...customAdhkar, ...newItems];
    _prefs.setString('customAdhkar', jsonEncode(customAdhkar.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  void deleteCustomDhikr(String id) {
    customAdhkar = customAdhkar.where((e) => e.id != id).toList();
    _prefs.setString('customAdhkar', jsonEncode(customAdhkar.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  void recordDhikrTap(String dhikrLabel) {
    todayCounts[dhikrLabel] = (todayCounts[dhikrLabel] ?? 0) + 1;
    if (persona == PersonaMode.kids) {
      kidsPoints += 1;
      _prefs.setInt('kidsPoints', kidsPoints);
    }
    _prefs.setString('counts_${_todayDateKey()}', jsonEncode(todayCounts));
    notifyListeners();
    _syncNativeWidget();
  }

  void recordWidgetTasbihDelta(int delta) {
    if (delta <= 0) return;
    final label = isAr ? 'التسبيح السريع (الويدجت)' : 'Quick Tasbih (Widget)';
    todayCounts[label] = (todayCounts[label] ?? 0) + delta;
    if (persona == PersonaMode.kids) {
      kidsPoints += delta;
      _prefs.setInt('kidsPoints', kidsPoints);
    }
    _prefs.setString('counts_${_todayDateKey()}', jsonEncode(todayCounts));
    notifyListeners();
    _syncNativeWidget();
  }

  void addKidsPoints(int delta) {
    kidsPoints += delta;
    _prefs.setInt('kidsPoints', kidsPoints);
    notifyListeners();
  }

  bool requestGift(GiftItem gift) {
    if (kidsPoints < gift.cost) return false;
    kidsPoints -= gift.cost;
    requestedGifts = [...requestedGifts, '${gift.emoji} ${isAr ? gift.nameAr : gift.nameEn}'];
    _prefs.setInt('kidsPoints', kidsPoints);
    _prefs.setStringList('requestedGifts', requestedGifts);
    notifyListeners();
    return true;
  }

  void approveAndDeliverGift(int index) {
    if (index < 0 || index >= requestedGifts.length) return;
    final copy = [...requestedGifts]..removeAt(index);
    requestedGifts = copy;
    _prefs.setStringList('requestedGifts', requestedGifts);
    notifyListeners();
  }

  void setAutoAdvance(bool val) {
    autoAdvance = val;
    _prefs.setBool('autoAdvance', val);
    notifyListeners();
  }
}
