import '../models/quran_models.dart';
import '../utils/tajweed_parser.dart';
import 'quran_repository.dart';

class MutashabihMatch {
  final AyahModel similarAyah;
  final String sharedPrefix;
  final String thisDiffWord;
  final String otherDiffWord;
  final int diffWordIndex;

  const MutashabihMatch({
    required this.similarAyah,
    required this.sharedPrefix,
    required this.thisDiffWord,
    required this.otherDiffWord,
    required this.diffWordIndex,
  });
}

/// Offline Mutashabihat (متشابهات القرآن) analyzer:
/// Scans all 6,236 ayahs on-device to detect ayahs with similar openings and pinpoints
/// the exact word where the two verses diverge (بداية الاختلاف).
class MutashabihatService {
  static final MutashabihatService instance = MutashabihatService._();
  MutashabihatService._();

  bool _built = false;
  final Map<int, List<MutashabihMatch>> _cache = {};

  static String _normWord(String w) {
    return w
        .replaceAll('ٱ', 'ا')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640\u200C۞]'), '')
        .trim();
  }

  static List<String> _displayWords(AyahModel a) {
    return TajweedParser.stripTags(a.rawTajweedText)
        .replaceAll('۞', '')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  void ensureBuilt() {
    if (_built || !QuranRepository.instance.isLoaded) return;
    _built = true;
    _cache.clear();

    final allAyahs = <AyahModel>[];
    final normWordsByGlobal = <int, List<String>>{};
    final dispWordsByGlobal = <int, List<String>>{};
    final prefixBuckets = <String, List<AyahModel>>{};

    for (final s in QuranRepository.instance.surahs) {
      for (final a in s.ayahs) {
        allAyahs.add(a);
        final disp = _displayWords(a);
        final norm = disp.map(_normWord).where((w) => w.isNotEmpty).toList();
        dispWordsByGlobal[a.globalNumber] = disp;
        normWordsByGlobal[a.globalNumber] = norm;
        if (norm.length >= 3) {
          final key = '${norm[0]} ${norm[1]} ${norm[2]}';
          prefixBuckets.putIfAbsent(key, () => []).add(a);
        }
      }
    }

    for (final group in prefixBuckets.values) {
      if (group.length < 2 || group.length > 18) continue; // Skip ultra-generic openings
      for (final a in group) {
        final aNorm = normWordsByGlobal[a.globalNumber]!;
        final aDisp = dispWordsByGlobal[a.globalNumber]!;
        final matches = <MutashabihMatch>[];

        for (final other in group) {
          if (other.globalNumber == a.globalNumber) continue;
          final oNorm = normWordsByGlobal[other.globalNumber]!;
          final oDisp = dispWordsByGlobal[other.globalNumber]!;

          int diffIdx = 0;
          final minLen = aNorm.length < oNorm.length ? aNorm.length : oNorm.length;
          while (diffIdx < minLen && aNorm[diffIdx] == oNorm[diffIdx]) {
            diffIdx++;
          }
          if (diffIdx < 3) continue;

          final sharedCount = diffIdx.clamp(1, aDisp.length);
          final sharedPrefix = aDisp.take(sharedCount).join(' ');
          final thisDiff = diffIdx < aDisp.length ? aDisp[diffIdx] : '﴿نهاية الآية﴾';
          final otherDiff = diffIdx < oDisp.length ? oDisp[diffIdx] : '﴿نهاية الآية﴾';

          matches.add(MutashabihMatch(
            similarAyah: other,
            sharedPrefix: sharedPrefix,
            thisDiffWord: thisDiff,
            otherDiffWord: otherDiff,
            diffWordIndex: diffIdx,
          ));
        }

        if (matches.isNotEmpty) {
          // Sort by closest shared prefix length descending, cap at top 6
          matches.sort((x, y) => y.diffWordIndex.compareTo(x.diffWordIndex));
          _cache[a.globalNumber] = matches.take(6).toList();
        }
      }
    }
  }

  bool hasMatches(AyahModel ayah) {
    ensureBuilt();
    return (_cache[ayah.globalNumber]?.isNotEmpty ?? false);
  }

  List<MutashabihMatch> matchesFor(AyahModel ayah) {
    ensureBuilt();
    return _cache[ayah.globalNumber] ?? const [];
  }
}
