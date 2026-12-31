import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';

/// Loads all 114 Surahs and 6,236 Tajweed-tagged Ayahs from the bundled offline asset.
class QuranRepository {
  static final QuranRepository instance = QuranRepository._();
  QuranRepository._();

  List<SurahModel> _surahs = [];
  final List<AyahModel> _allAyahs = [];
  final Map<int, List<AyahModel>> _pages = {};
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
    _pages.clear();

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

    _surahs = parsedSurahs;
    _loaded = true;
  }

  List<AyahModel> ayahsForPage(int page) => _pages[page.clamp(1, 604)] ?? [];

  SurahModel? surahByNumber(int number) {
    if (number < 1 || number > _surahs.length) return null;
    return _surahs[number - 1];
  }
}
