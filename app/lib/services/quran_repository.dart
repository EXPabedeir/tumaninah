import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';

class MushafLineSegment {
  final int globalAyahNumber;
  final int startWord;
  final int endWord;
  final bool hasEndMarker;

  const MushafLineSegment({
    required this.globalAyahNumber,
    required this.startWord,
    required this.endWord,
    required this.hasEndMarker,
  });
}

class MushafPageLine {
  final int lineNumber; // 1..15
  final List<MushafLineSegment> segments;

  const MushafPageLine({required this.lineNumber, required this.segments});
}

/// Loads all 114 Surahs and 6,236 Tajweed-tagged Ayahs from the bundled offline asset,
/// plus the canonical 604-page 15-line King Fahd Madinah Mushaf line map.
class QuranRepository {
  static final QuranRepository instance = QuranRepository._();
  QuranRepository._();

  List<SurahModel> _surahs = [];
  final List<AyahModel> _allAyahs = [];
  final Map<int, AyahModel> _ayahByGlobal = {};
  final Map<int, List<AyahModel>> _pages = {};
  final Map<int, List<MushafPageLine>> _pageLines = {};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  List<SurahModel> get surahs => _surahs;
  List<AyahModel> get allAyahs => _allAyahs;

  Future<void> load() async {
    if (_loaded) return;
    final raw = await rootBundle.loadString('assets/data/quran_tajweed.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final surahList = decoded['surahs'] as List<dynamic>;

    final parsedSurahs = <SurahModel>[];
    _allAyahs.clear();
    _ayahByGlobal.clear();
    _pages.clear();
    _pageLines.clear();

    for (final s in surahList) {
      final sNum = s['n'] as int;
      final ar = s['ar'] as String;
      final en = s['en'] as String;
      final enT = s['enT'] as String;
      final rev = s['rev'] as String;
      final rawAyahs = s['ayahs'] as List<dynamic>;

      final ayahs = <AyahModel>[];
      for (final a in rawAyahs) {
        final model = AyahModel(
          surahNumber: sNum,
          surahNameAr: ar,
          surahNameEn: en,
          numberInSurah: a['n'] as int,
          globalNumber: a['g'] as int,
          rawTajweedText: a['t'] as String,
          page: a['p'] as int,
          juz: a['j'] as int,
          hizbQuarter: a['h'] as int,
        );
        ayahs.add(model);
        _allAyahs.add(model);
        _ayahByGlobal[model.globalNumber] = model;
        _pages.putIfAbsent(model.page, () => []).add(model);
      }

      parsedSurahs.add(SurahModel(
        number: sNum,
        nameAr: ar,
        nameEn: en,
        englishTranslation: enT,
        revelationType: rev,
        ayahs: ayahs,
      ));
    }

    // Load canonical 15-line Madinah Mushaf line breaks (237 KB offline asset)
    try {
      final linesRaw = await rootBundle.loadString('assets/data/mushaf_lines.json');
      final linesList = jsonDecode(linesRaw) as List<dynamic>;
      for (int pIdx = 0; pIdx < linesList.length; pIdx++) {
        final pageNum = pIdx + 1;
        final rawPageLines = linesList[pIdx] as List<dynamic>;
        final parsedLines = <MushafPageLine>[];
        for (final rawLine in rawPageLines) {
          final pair = rawLine as List<dynamic>;
          final lineNum = pair[0] as int;
          final rawSegs = pair[1] as List<dynamic>;
          final segs = rawSegs.map((s) {
            final arr = s as List<dynamic>;
            return MushafLineSegment(
              globalAyahNumber: arr[0] as int,
              startWord: arr[1] as int,
              endWord: arr[2] as int,
              hasEndMarker: (arr[3] as int) == 1,
            );
          }).toList();
          parsedLines.add(MushafPageLine(lineNumber: lineNum, segments: segs));
        }
        _pageLines[pageNum] = parsedLines;
      }
    } catch (_) {
      // Graceful fallback if line map is unavailable in minimal unit tests
    }

    _surahs = parsedSurahs;
    _loaded = true;
  }

  List<AyahModel> ayahsForPage(int page) => _pages[page.clamp(1, 604)] ?? [];

  List<MushafPageLine> linesForPage(int page) => _pageLines[page.clamp(1, 604)] ?? const [];

  AyahModel? ayahByGlobal(int globalNumber) => _ayahByGlobal[globalNumber];

  SurahModel? surahByNumber(int number) {
    if (number < 1 || number > _surahs.length) return null;
    return _surahs[number - 1];
  }
}
