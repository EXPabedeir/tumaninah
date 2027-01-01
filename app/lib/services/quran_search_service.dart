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

/// Lightning-fast, 100% offline, Arabic-smart Quran search engine across all 6,236 Ayahs.
/// Handles harakat stripping, hamza/alif/taa-marbuta/ya normalization, and Uthmani dagger-alif
/// spelling variants (e.g. الرحمن/الرحمان, الصلاة/الصلوة, السماوات/السموات, يا أيها/يايها).
class QuranSearchService {
  static final QuranSearchService instance = QuranSearchService._();
  QuranSearchService._();

  final List<_IndexedAyah> _index = [];
  bool _built = false;

  static final RegExp _diacriticsRe = RegExp(r'[\u0610-\u061A\u064B-\u065F\u06D6-\u06ED\u0640\u0670]');
  static final RegExp _diacriticsKeepDaggerRe = RegExp(r'[\u0610-\u061A\u064B-\u065F\u06D6-\u06ED\u0640]');
  static final RegExp _nonArabicSpaceRe = RegExp(r'[^\u0621-\u064A0-9\s]');
  static final RegExp _multiSpaceRe = RegExp(r'\s+');

  /// Normalizes Arabic user input or Quran text for forgiving, diacritic-free matching.
  static String normalizeArabic(String input, {bool expandDaggerAlif = false}) {
    String s = TajweedParser.stripTags(input);
    if (expandDaggerAlif) {
      // Handle Uthmani وٰ -> ا (e.g. الصلوٰة -> الصلاة، الزكوٰة -> الزكاة، الحيوٰة -> الحياة)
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

  /// Searches all 6,236 Ayahs offline with smart ranking (Ayah-start matches first!).
  List<QuranSearchResult> search(
    String rawQuery, {
    QuranSearchMode mode = QuranSearchMode.all,
    int limit = 80,
  }) {
    ensureBuilt();
    final q = normalizeArabic(rawQuery, expandDaggerAlif: false);
    if (q.isEmpty) return const [];

    // Also build a variant removing "يا " space for Uthmani "يأيها" -> "يايها" vs user "يا ايها"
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

      // Check whole-word or consecutive-words match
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

      // Substring match (handles prefixes like "وال..." or "ف..." or partial typing!)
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
    if (merged.length > limit) {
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
    // Also check "يا أيها" -> "يأيها"
    if (q.startsWith('يا ') && q.length > 3) {
      final joined = 'يا${q.substring(3).split(' ').first}';
      if (wCompact.contains(joined) || wExpanded.contains(joined)) return true;
    }
    return false;
  }
}
