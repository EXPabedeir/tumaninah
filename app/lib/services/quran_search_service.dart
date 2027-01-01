import '../models/quran_models.dart';
import '../utils/tajweed_parser.dart';
import 'quran_repository.dart';

enum QuranSearchMode {
  all, // Ranked: Ayah start first, then exact word, then substring
  ayahStart, // Strictly ayahs starting with the query
  exactWord, // Complete word(s) match anywhere in the ayah
}

class QuranSearchResult {
  final AyahModel ayah;
  final String cleanUthmaniText;
  final bool isStartMatch;
  final int matchTier; // 0 = start, 1 = whole word, 2 = substring

  const QuranSearchResult({
    required this.ayah,
    required this.cleanUthmaniText,
    required this.isStartMatch,
    required this.matchTier,
  });
}

class SmartSearchResponse {
  final int? directPage;
  final ({int juz, int startPage})? directJuz;
  final AyahModel? directAyah;
  final List<SurahModel> matchingSurahs;
  final List<QuranSearchResult> ayahResults;

  const SmartSearchResponse({
    this.directPage,
    this.directJuz,
    this.directAyah,
    this.matchingSurahs = const [],
    this.ayahResults = const [],
  });

  bool get isEmpty =>
      directPage == null &&
      directJuz == null &&
      directAyah == null &&
      matchingSurahs.isEmpty &&
      ayahResults.isEmpty;
}

class _IndexedAyah {
  final AyahModel ayah;
  final String cleanUthmani;
  final String normCompact; // dagger alif stripped (e.g. الرحمن، ذلك)
  final String normExpanded; // dagger alif -> ا (e.g. الرحمان، السماوات، الصلاة)
  final List<String> wordsCompact;
  final List<String> wordsExpanded;

  const _IndexedAyah({
    required this.ayah,
    required this.cleanUthmani,
    required this.normCompact,
    required this.normExpanded,
    required this.wordsCompact,
    required this.wordsExpanded,
  });
}

/// Lightning-fast, 100% offline, Arabic-smart unified Quran search engine across all 6,236 Ayahs.
/// Automatically detects user intent: Page number, Juz number, Surah:Ayah reference, Surah name,
/// Ayah opening, or any word — without requiring diacritics or exact hamzas!
class QuranSearchService {
  static final QuranSearchService instance = QuranSearchService._();
  QuranSearchService._();

  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182,
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382,
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582,
  ];

  final List<_IndexedAyah> _index = [];
  bool _built = false;

  static final RegExp _diacriticsRe = RegExp(r'[\u0610-\u061A\u064B-\u065F\u06D6-\u06ED\u0640\u0670]');
  static final RegExp _diacriticsKeepDaggerRe = RegExp(r'[\u0610-\u061A\u064B-\u065F\u06D6-\u06ED\u0640]');
  static final RegExp _nonArabicSpaceRe = RegExp(r'[^\u0621-\u064A0-9\s]');
  static final RegExp _multiSpaceRe = RegExp(r'\s+');

  /// Converts Arabic-Indic (`٠..٩`) and Persian (`۰..۹`) digits into ASCII `0..9`.
  static String toAsciiDigits(String input) {
    const ar = '٠١٢٣٤٥٦٧٨٩';
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    final sb = StringBuffer();
    for (int i = 0; i < input.length; i++) {
      final ch = input[i];
      final aIdx = ar.indexOf(ch);
      if (aIdx >= 0) {
        sb.write(aIdx);
      } else {
        final fIdx = fa.indexOf(ch);
        sb.write(fIdx >= 0 ? fIdx : ch);
      }
    }
    return sb.toString();
  }

  /// Normalizes Arabic user input or Quran text for forgiving, diacritic-free matching.
  static String normalizeArabic(String input, {bool expandDaggerAlif = false}) {
    String s = TajweedParser.stripTags(toAsciiDigits(input));
    if (expandDaggerAlif) {
      s = s.replaceAll('و\u0670', 'ا');
      s = s.replaceAll('ى\u0670', 'ا');
      s = s.replaceAll('\u0670', 'ا');
      s = s.replaceAll(_diacriticsKeepDaggerRe, '');
    } else {
      s = s.replaceAll(_diacriticsRe, '');
    }
    s = s
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ٱ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي')
        .replaceAll('ؤ', 'و')
        .replaceAll('ئ', 'ي')
        .replaceAll('ء', '');
    s = s.replaceAll(_nonArabicSpaceRe, ' ');
    s = s.replaceAll(_multiSpaceRe, ' ').trim();
    return s;
  }

  /// Ensures the 6,236-ayah search index is built (takes ~20ms once, cached in RAM).
  void ensureBuilt() {
    if (_built && _index.isNotEmpty) return;
    final all = QuranRepository.instance.allAyahs;
    if (all.isEmpty) return;
    _index.clear();
    for (final a in all) {
      final clean = TajweedParser.stripTags(a.rawTajweedText).trim();
      final compact = normalizeArabic(clean, expandDaggerAlif: false);
      final expanded = normalizeArabic(clean, expandDaggerAlif: true);
      _index.add(_IndexedAyah(
        ayah: a,
        cleanUthmani: clean,
        normCompact: compact,
        normExpanded: expanded,
        wordsCompact: compact.split(' '),
        wordsExpanded: expanded.split(' '),
      ));
    }
    _built = true;
  }

  /// Unified smart search: understands Page numbers (`167`, `ص 50`), Juz (`جزء 30`),
  /// Surah:Ayah (`2:255`, `البقرة 255`), Surah names (`الكهف`), and Ayah words/openings!
  SmartSearchResponse smartSearch(
    String rawQuery, {
    QuranSearchMode mode = QuranSearchMode.all,
  }) {
    ensureBuilt();
    final ascii = toAsciiDigits(rawQuery).trim();
    if (ascii.isEmpty) return const SmartSearchResponse();

    int? directPage;
    ({int juz, int startPage})? directJuz;
    AyahModel? directAyah;
    final matchingSurahs = <SurahModel>[];
    final surahs = QuranRepository.instance.surahs;

    // 1. Check Surah:Ayah numeric format (e.g. "2:255" or "2 255")
    final colonMatch = RegExp(r'^(\d{1,3})\s*[:\-]\s*(\d{1,3})$').firstMatch(ascii);
    if (colonMatch != null) {
      final sNum = int.tryParse(colonMatch.group(1)!);
      final aNum = int.tryParse(colonMatch.group(2)!);
      if (sNum != null && aNum != null && sNum >= 1 && sNum <= 114) {
        final surah = QuranRepository.instance.surahByNumber(sNum);
        if (surah != null && aNum >= 1 && aNum <= surah.ayahs.length) {
          directAyah = surah.ayahs[aNum - 1];
        }
      }
      return SmartSearchResponse(directAyah: directAyah);
    }

    // 2. Check Juz intent (e.g. "جزء 30", "الجزء 15", "juz 2")
    final juzMatch = RegExp(r'^(?:الجزء|جزء|juz|j)\s*(\d{1,2})$', caseSensitive: false).firstMatch(ascii);
    if (juzMatch != null) {
      final j = int.tryParse(juzMatch.group(1)!);
      if (j != null && j >= 1 && j <= 30) {
        directJuz = (juz: j, startPage: juzStartPages[j - 1]);
      }
      return SmartSearchResponse(directJuz: directJuz);
    }

    // 3. Check explicit Page intent (e.g. "ص 167", "صفحة 167", "p 50", "page 50")
    final pagePrefixMatch = RegExp(r'^(?:صفح[ةه]|ص|page|p\.?)\s*(\d{1,3})$', caseSensitive: false).firstMatch(ascii);
    if (pagePrefixMatch != null) {
      final p = int.tryParse(pagePrefixMatch.group(1)!);
      if (p != null && p >= 1 && p <= 604) {
        directPage = p;
      }
      return SmartSearchResponse(directPage: directPage);
    }

    // 4. Pure number (1..604 -> Page jump; if 1..114 -> also Surah #; if 1..30 -> also Juz #)
    final pureNum = int.tryParse(ascii);
    if (pureNum != null) {
      if (pureNum >= 1 && pureNum <= 604) directPage = pureNum;
      if (pureNum >= 1 && pureNum <= 30) directJuz = (juz: pureNum, startPage: juzStartPages[pureNum - 1]);
      if (pureNum >= 1 && pureNum <= 114) {
        final s = QuranRepository.instance.surahByNumber(pureNum);
        if (s != null) matchingSurahs.add(s);
      }
      return SmartSearchResponse(
        directPage: directPage,
        directJuz: directJuz,
        matchingSurahs: matchingSurahs,
      );
    }

    // 5. Check "SurahName AyahNumber" (e.g. "البقرة 255", "الكهف 10", "سورة يس 12")
    final surahAyahMatch = RegExp(r'^(.+?)\s+(\d{1,3})$').firstMatch(ascii);
    if (surahAyahMatch != null) {
      final namePart = normalizeArabic(surahAyahMatch.group(1)!).replaceFirst(RegExp(r'^سوره\s*'), '').trim();
      final aNum = int.tryParse(surahAyahMatch.group(2)!);
      if (namePart.isNotEmpty && aNum != null && aNum >= 1) {
        for (final s in surahs) {
          final normTitle = normalizeArabic(TajweedParser.cleanArabicTitle(s.nameAr)).replaceFirst(RegExp(r'^سوره\s*'), '').trim();
          if (normTitle == namePart || normTitle.contains(namePart) || s.nameEn.toLowerCase().contains(surahAyahMatch.group(1)!.toLowerCase())) {
            if (aNum <= s.ayahs.length) {
              directAyah = s.ayahs[aNum - 1];
              break;
            }
          }
        }
      }
      if (directAyah != null) {
        return SmartSearchResponse(directAyah: directAyah);
      }
    }

    // 6. Match Surah names (Arabic normalized or English)
    final normQuery = normalizeArabic(ascii).replaceFirst(RegExp(r'^سوره\s*'), '').trim();
    final lowerAscii = ascii.toLowerCase();
    if (normQuery.length >= 2 || lowerAscii.length >= 2) {
      for (final s in surahs) {
        final normTitle = normalizeArabic(TajweedParser.cleanArabicTitle(s.nameAr)).replaceFirst(RegExp(r'^سوره\s*'), '').trim();
        if ((normQuery.length >= 2 && normTitle.contains(normQuery)) ||
            (lowerAscii.length >= 2 && s.nameEn.toLowerCase().contains(lowerAscii))) {
          matchingSurahs.add(s);
          if (matchingSurahs.length >= 5) break;
        }
      }
    }

    // 7. Full-text Ayah search (all matches returned; UI paginates smoothly 20 at a time!)
    final ayahs = search(ascii, mode: mode);
    return SmartSearchResponse(
      matchingSurahs: matchingSurahs,
      ayahResults: ayahs,
    );
  }

  /// Searches all 6,236 Ayahs offline with smart ranking (Ayah-start matches first!).
  /// Pass `limit: null` to return the full ranked list for smooth UI pagination.
  List<QuranSearchResult> search(
    String rawQuery, {
    QuranSearchMode mode = QuranSearchMode.all,
    int? limit,
  }) {
    ensureBuilt();
    final q = normalizeArabic(rawQuery, expandDaggerAlif: false);
    if (q.isEmpty) return const [];

    final qNoYaSpace = q.startsWith('يا ') ? 'يا${q.substring(3)}' : q;
    final qTokens = q.split(' ').where((t) => t.isNotEmpty).toList();

    final tier0 = <QuranSearchResult>[]; // Ayah starts with query
    final tier1 = <QuranSearchResult>[]; // Exact word / phrase boundary match
    final tier2 = <QuranSearchResult>[]; // Substring match

    for (final item in _index) {
      final startsMatch = item.normCompact.startsWith(q) ||
          item.normExpanded.startsWith(q) ||
          (qNoYaSpace != q && (item.normCompact.startsWith(qNoYaSpace) || item.normExpanded.startsWith(qNoYaSpace)));

      if (mode == QuranSearchMode.ayahStart) {
        if (startsMatch) {
          tier0.add(QuranSearchResult(
            ayah: item.ayah,
            cleanUthmaniText: item.cleanUthmani,
            isStartMatch: true,
            matchTier: 0,
          ));
        }
        continue;
      }

      if (startsMatch) {
        tier0.add(QuranSearchResult(
          ayah: item.ayah,
          cleanUthmaniText: item.cleanUthmani,
          isStartMatch: true,
          matchTier: 0,
        ));
        continue;
      }

      final wholeWordMatch = _matchesWholeWords(item.wordsCompact, qTokens) ||
          _matchesWholeWords(item.wordsExpanded, qTokens);

      if (wholeWordMatch) {
        tier1.add(QuranSearchResult(
          ayah: item.ayah,
          cleanUthmaniText: item.cleanUthmani,
          isStartMatch: false,
          matchTier: 1,
        ));
        continue;
      }

      if (mode == QuranSearchMode.exactWord) continue;

      final subMatch = item.normCompact.contains(q) ||
          item.normExpanded.contains(q) ||
          (qNoYaSpace != q && (item.normCompact.contains(qNoYaSpace) || item.normExpanded.contains(qNoYaSpace)));

      if (subMatch) {
        tier2.add(QuranSearchResult(
          ayah: item.ayah,
          cleanUthmaniText: item.cleanUthmani,
          isStartMatch: false,
          matchTier: 2,
        ));
      }
    }

    final merged = <QuranSearchResult>[...tier0, ...tier1, ...tier2];
    if (limit != null && merged.length > limit) {
      return merged.sublist(0, limit);
    }
    return merged;
  }

  static bool _matchesWholeWords(List<String> words, List<String> qTokens) {
    if (qTokens.isEmpty || words.length < qTokens.length) return false;
    final maxStart = words.length - qTokens.length;
    for (int i = 0; i <= maxStart; i++) {
      bool ok = true;
      for (int j = 0; j < qTokens.length; j++) {
        if (words[i + j] != qTokens[j]) {
          ok = false;
          break;
        }
      }
      if (ok) return true;
    }
    return false;
  }

  /// Checks whether a single Uthmani word in an Ayah matches any token of the query,
  /// so the UI can highlight the exact matched word(s) cleanly in Gold/Emerald!
  static bool wordMatchesQuery(String uthmaniWord, String rawQuery) {
    final q = normalizeArabic(rawQuery, expandDaggerAlif: false);
    if (q.isEmpty) return false;
    final tokens = q.split(' ').where((t) => t.length >= 2 || q.length == 1).toList();
    if (tokens.isEmpty) return false;
    final wCompact = normalizeArabic(uthmaniWord, expandDaggerAlif: false);
    final wExpanded = normalizeArabic(uthmaniWord, expandDaggerAlif: true);
    if (wCompact.isEmpty) return false;
    for (final t in tokens) {
      if (wCompact.contains(t) || wExpanded.contains(t)) return true;
    }
    if (q.startsWith('يا ') && q.length > 3) {
      final joined = 'يا${q.substring(3).split(' ').first}';
      if (wCompact.contains(joined) || wExpanded.contains(joined)) return true;
    }
    return false;
  }
}
