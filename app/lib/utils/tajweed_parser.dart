import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Parses AlQuran Cloud `quran-tajweed` bracket markup `[code:id[text]` (including
/// nested tags like `[o[ُوٓ[s[اْ]‌ۚ]` and `[a:4031[[g[مّ]ٌ و]`) using a stack-based
/// parser into grapheme-safe colored [TextSpan]s for King Fahd Complex `UthmanicHafs`,
/// or clean plain Uthmani text when Tajweed coloring is OFF.
class TajweedParser {
  static final RegExp _openTagPrefix = RegExp(r'^\[([a-z])(?::\d+)?\[');
  static final RegExp _leadingMarksRegex = RegExp(r'^[\u064B-\u065F\u0670\u06D6-\u06ED]+');

  static Color? _colorForCode(String code, TumaColors c) {
    switch (code) {
      case 'a': // Idgham with Ghunnah
      case 'u': // Idgham without Ghunnah
      case 'w': // Idgham Shafawi
      case 'd': // Idgham Mutajanisayn
      case 'b': // Idgham Mutaqaribayn
      case 'g': // Ghunnah
        return c.tajweedIdgham;
      case 'f': // Ikhfa
      case 'c': // Ikhfa Shafawi
        return c.tajweedIkhfa;
      case 'i': // Iqlab
        return c.tajweedIqlab;
      case 'q': // Qalqalah
        return c.tajweedQalqalah;
      case 'm': // Madd 6 Lazim
      case 'o': // Madd 4/5 Obligatory
      case 'p': // Madd 2/4/6 Permissible
        return c.tajweedMadd;
      case 'n': // Madd 2 Normal (المد الطبيعي) — kept in base ink to match authentic Tajweed Mushafs
        return null;
      case 'h': // Hamzat Wasl
      case 'l': // Lam Shamsiyyah
      case 's': // Silent letter
        return c.tajweedSilent;
      default:
        return null;
    }
  }

  /// Normalizes AlQuran Cloud `quran-tajweed` Unicode quirks into 100% authentic
  /// King Fahd Complex (مصحف الحرم المكي / المدينة) Uthmani codepoints for `UthmanicHafs1Ver18.ttf`:
  /// - `U+0672` (`ٲ` dotted-circle in KFGQPC v18) -> `U+0670` (`ٰ` authentic dagger-alif)
  /// - `U+0670 U+0653` (`ٰٓ` Madd colliding under Dagger-Alif in v18) -> `U+0670 U+06E4` (`ٰۤ` Small High Madda ABOVE Dagger-Alif!)
  /// - `U+06ED` (`ۭ` low Iqlab meem clipped under kasrah in v18) -> `U+06E2` (`ۢ` crisp Small High Iqlab Meem ABOVE letter!)
  /// - `U+06DF` (`۟` dotted-circle in KFGQPC v18) & silent alif `اْ` -> `U+0652` (clean rounded zero الصفر المستدير)
  /// - Regular sukoon `ْ` (`U+0652`) -> `ۡ` (`U+06E1` authentic Madinah Mushaf رأس الحاء الصغيرة)
  static final RegExp _daggerAlifMaddAcrossTag = RegExp(r'\u0670(\]*)\u0653');

  static String normalizeUthmani(String input) {
    return input
        .replaceAll('\u0672', '\u0670')
        .replaceAllMapped(_daggerAlifMaddAcrossTag, (m) => '\u0670${m.group(1)}\u06E4')
        .replaceAll('\u06ED', '\u06E2')
        .replaceAll('\u06DF', '\uE001')
        .replaceAll('\u0627\u0652', '\u0627\uE001')
        .replaceAll('\u0652', '\u06E1')
        .replaceAll('\uE001', '\u0652');
  }

  /// Tokenizes raw (possibly nested) Tajweed markup into flat `(text, code)` segments
  /// with ZERO leftover `[` or `]` brackets across all 6,236 ayahs.
  static List<({String text, String? code})> _tokenize(String input) {
    final segments = <({String text, String? code})>[];
    final stack = <String>[];
    final buf = StringBuffer();

    void flush() {
      if (buf.isEmpty) return;
      final activeCode = stack.isNotEmpty ? stack.last : null;
      segments.add((text: buf.toString(), code: activeCode));
      buf.clear();
    }

    int i = 0;
    final len = input.length;
    while (i < len) {
      final ch = input[i];
      if (ch == '[') {
        final match = _openTagPrefix.firstMatch(input.substring(i));
        if (match != null) {
          flush();
          stack.add(match.group(1)!);
          i += match.end;
          continue;
        } else {
          // Handle rare malformed single-bracket wrapper in upstream data (e.g. 32:3 `[ٮٰ]`)
          flush();
          stack.add('');
          i++;
          continue;
        }
      } else if (ch == ']' && stack.isNotEmpty) {
        flush();
        stack.removeLast();
        i++;
        continue;
      }
      buf.write(ch);
      i++;
    }
    flush();
    return segments;
  }

  static final RegExp _waqfOnlyToken = RegExp(r'^[\u06D6-\u06ED\u06DE\u06E9\u200C]+$');
  static final Map<String, List<List<({String text, String? code})>>> _splitWordsCache = {};

  /// Splits a raw Tajweed-tagged Ayah into individual words while preserving every
  /// Tajweed color code across spaces and attaching standalone waqf marks (`ۚ`, `ۖ`, `۞`)
  /// onto their neighboring word so word indices align 1:1 with the 15-line Madinah Mushaf.
  /// Results are memoized in memory for instant 0ms page-swipe rendering!
  static List<List<({String text, String? code})>> splitTajweedWords(String raw) {
    final cached = _splitWordsCache[raw];
    if (cached != null) return cached;

    final tokens = _tokenize(normalizeUthmani(raw));
    final rawWords = <List<({String text, String? code})>>[];
    var current = <({String text, String? code})>[];

    for (final tok in tokens) {
      final parts = tok.text.split(' ');
      for (int i = 0; i < parts.length; i++) {
        if (i > 0) {
          if (current.isNotEmpty) {
            rawWords.add(current);
            current = [];
          }
        }
        if (parts[i].isNotEmpty) {
          current.add((text: parts[i], code: tok.code));
        }
      }
    }
    if (current.isNotEmpty) rawWords.add(current);

    // Merge standalone waqf-only tokens onto the previous word (or next if at start, e.g. `۞`)
    final merged = <List<({String text, String? code})>>[];
    for (final w in rawWords) {
      final plain = w.map((e) => e.text).join();
      if (_waqfOnlyToken.hasMatch(plain)) {
        if (merged.isNotEmpty) {
          merged.last.add((text: ' ', code: null));
          merged.last.addAll(w);
        } else {
          // Leading mark like `۞` — keep separate until next word arrives
          merged.add(List.of(w));
        }
      } else {
        if (merged.length == 1 && _waqfOnlyToken.hasMatch(merged.first.map((e) => e.text).join())) {
          merged.first.add((text: ' ', code: null));
          merged.first.addAll(w);
        } else {
          merged.add(List.of(w));
        }
      }
    }
    if (_splitWordsCache.length > 400) {
      _splitWordsCache.remove(_splitWordsCache.keys.first);
    }
    _splitWordsCache[raw] = merged;
    return merged;
  }

  /// Renders a pre-tokenized list of `(text, code)` segments into grapheme-safe [TextSpan]s.
  static List<TextSpan> spansFromTokens(
    List<({String text, String? code})> tokens, {
    required TumaColors colors,
    required bool tajweedEnabled,
    required TextStyle baseStyle,
  }) {
    if (!tajweedEnabled) {
      return [TextSpan(text: tokens.map((t) => t.text).join(), style: baseStyle)];
    }
    final chunks = <({String text, Color? color})>[];
    void pushChunk(String text, Color? color) {
      if (text.isEmpty) return;
      if (chunks.isNotEmpty && color != chunks.last.color) {
        final m = _leadingMarksRegex.firstMatch(text);
        if (m != null) {
          final marks = m.group(0)!;
          final prev = chunks.removeLast();
          chunks.add((text: '${prev.text}$marks', color: prev.color));
          text = text.substring(m.end);
          if (text.isEmpty) return;
        }
      }
      if (chunks.isNotEmpty && chunks.last.color == color) {
        final prev = chunks.removeLast();
        chunks.add((text: '${prev.text}$text', color: color));
      } else {
        chunks.add((text: text, color: color));
      }
    }

    for (final tok in tokens) {
      final col = tok.code != null ? _colorForCode(tok.code!, colors) : null;
      pushChunk(tok.text, col);
    }

    return chunks
        .map((ch) => TextSpan(
              text: ch.text,
              style: ch.color == null ? baseStyle : baseStyle.copyWith(color: ch.color),
            ))
        .toList();
  }

  /// Extracts inline Tajweed micro-labels directly from a pre-tokenized segment slice.
  static List<({int start, int end, String label, Color color})> extractInlineMarksFromTokens(
    List<({String text, String? code})> tokens, {
    required TumaColors colors,
    required bool isAr,
  }) {
    final marks = <({int start, int end, String label, Color color})>[];
    int cursor = 0;
    for (final tok in tokens) {
      final len = tok.text.length;
      if (len == 0) continue;
      final start = cursor;
      final end = cursor + len;
      cursor = end;
      final code = tok.code;
      if (code == null || code.isEmpty) continue;
      final info = _inlineLabelForCode(code, colors, isAr);
      if (info != null) {
        marks.add((start: start, end: end, label: info.label, color: info.color));
      }
    }
    return marks;
  }

  static ({String label, Color color})? _inlineLabelForCode(String code, TumaColors colors, bool isAr) {
    switch (code) {
      case 'a':
      case 'w':
        return (label: isAr ? 'إدغام(٢)' : 'Idgham', color: colors.tajweedIdgham);
      case 'u':
      case 'd':
      case 'b':
        return (label: isAr ? 'إدغام' : 'Idgham', color: colors.tajweedIdgham);
      case 'g':
        return (label: isAr ? 'غنّة(٢)' : 'Ghunnah', color: colors.tajweedIdgham);
      case 'f':
      case 'c':
        return (label: isAr ? 'إخفاء(٢)' : 'Ikhfa', color: colors.tajweedIkhfa);
      case 'i':
        return (label: isAr ? 'إقلاب(٢)' : 'Iqlab', color: colors.tajweedIqlab);
      case 'q':
        return (label: isAr ? 'قلقلة' : 'Qalqalah', color: colors.tajweedQalqalah);
      case 'm':
        return (label: isAr ? 'مد(٦)' : 'Madd 6', color: colors.tajweedMadd);
      case 'o':
        return (label: isAr ? 'مد(٤-٥)' : 'Madd 4-5', color: colors.tajweedMadd);
      case 'p':
        return (label: isAr ? 'مد(٢-٤-٦)' : 'Madd', color: colors.tajweedMadd);
      default:
        return null;
    }
  }

  /// Strips all Tajweed markup brackets (including nested tags) and returns pure King Fahd Uthmani text.
  static String stripTags(String raw) {
    final norm = normalizeUthmani(raw);
    final tokens = _tokenize(norm);
    return tokens.map((t) => t.text).join();
  }

  /// Returns exact character offsets (relative to `stripTags(raw)`) and short Arabic/English
  /// rule labels for every Tajweed rule in [raw], so we can paint crisp micro-labels
  /// DIRECTLY ABOVE the exact Tajweed letters (just like printed Tajweed Mushafs!).
  static List<({int start, int end, String label, Color color})> extractInlineRuleMarks(
    String raw, {
    required TumaColors colors,
    required bool isAr,
  }) {
    final tokens = _tokenize(normalizeUthmani(raw));
    final marks = <({int start, int end, String label, Color color})>[];
    int cursor = 0;

    for (final tok in tokens) {
      final len = tok.text.length;
      if (len == 0) continue;
      final start = cursor;
      final end = cursor + len;
      cursor = end;

      final code = tok.code;
      if (code == null || code.isEmpty) continue;

      String? label;
      Color? color;
      switch (code) {
        case 'a':
        case 'w':
          label = isAr ? 'إدغام(٢)' : 'Idgham';
          color = colors.tajweedIdgham;
          break;
        case 'u':
        case 'd':
        case 'b':
          label = isAr ? 'إدغام' : 'Idgham';
          color = colors.tajweedIdgham;
          break;
        case 'g':
          label = isAr ? 'غنّة(٢)' : 'Ghunnah';
          color = colors.tajweedIdgham;
          break;
        case 'f':
        case 'c':
          label = isAr ? 'إخفاء(٢)' : 'Ikhfa';
          color = colors.tajweedIkhfa;
          break;
        case 'i':
          label = isAr ? 'إقلاب(٢)' : 'Iqlab';
          color = colors.tajweedIqlab;
          break;
        case 'q':
          label = isAr ? 'قلقلة' : 'Qalqalah';
          color = colors.tajweedQalqalah;
          break;
        case 'm':
          label = isAr ? 'مد(٦)' : 'Madd 6';
          color = colors.tajweedMadd;
          break;
        case 'o':
          label = isAr ? 'مد(٤-٥)' : 'Madd 4-5';
          color = colors.tajweedMadd;
          break;
        case 'p':
          label = isAr ? 'مد(٢-٤-٦)' : 'Madd';
          color = colors.tajweedMadd;
          break;
      }

      if (label != null && color != null) {
        marks.add((start: start, end: end, label: label, color: color));
      }
    }
    return marks;
  }

  /// Extracts distinct human-readable Tajweed rule labels present in a raw Tajweed string,
  /// paired with their theme color, for "Text Only" and "Colored + Text" Tajweed modes.
  static List<({String label, Color color})> extractRulesSummary(
    String raw, {
    required TumaColors colors,
    required bool isAr,
  }) {
    final tokens = _tokenize(normalizeUthmani(raw));
    final seen = <String>{};
    final result = <({String label, Color color})>[];

    void addRule(String key, String arLabel, String enLabel, Color color) {
      if (seen.add(key)) {
        result.add((label: isAr ? arLabel : enLabel, color: color));
      }
    }

    for (final tok in tokens) {
      switch (tok.code) {
        case 'a':
        case 'w':
          addRule('idgham_g', 'إدغام بغنّة', 'Idgham w/ Ghunnah', colors.tajweedIdgham);
          break;
        case 'u':
        case 'd':
        case 'b':
          addRule('idgham_n', 'إدغام بغير غنّة', 'Idgham', colors.tajweedIdgham);
          break;
        case 'g':
          addRule('ghunnah', 'غنّة حركتان', 'Ghunnah', colors.tajweedIdgham);
          break;
        case 'f':
        case 'c':
          addRule('ikhfa', 'إخفاء', 'Ikhfa', colors.tajweedIkhfa);
          break;
        case 'i':
          addRule('iqlab', 'إقلاب', 'Iqlab', colors.tajweedIqlab);
          break;
        case 'q':
          addRule('qalqalah', 'قلقلة', 'Qalqalah', colors.tajweedQalqalah);
          break;
        case 'm':
          addRule('madd_l', 'مدّ لازم ٦ حركات', 'Madd Lazim (6)', colors.tajweedMadd);
          break;
        case 'o':
          addRule('madd_o', 'مدّ واجب ٤-٥', 'Madd Wajib (4-5)', colors.tajweedMadd);
          break;
        case 'p':
          addRule('madd_p', 'مدّ جائز ٢-٤-٦', 'Madd Jaiz', colors.tajweedMadd);
          break;
      }
    }
    return result;
  }

  /// Converts a raw Tajweed-tagged ayah string into inline styled [TextSpan]s
  /// while supporting nested tags and guaranteeing Arabic combining marks
  /// are NEVER orphaned from their base letters and NEVER bleed color into plain words.
  static List<TextSpan> parse(
    String raw, {
    required TumaColors colors,
    required bool tajweedEnabled,
    required TextStyle baseStyle,
  }) {
    if (!tajweedEnabled) {
      return [TextSpan(text: stripTags(raw), style: baseStyle)];
    }

    final normalizedRaw = normalizeUthmani(raw);
    final tokens = _tokenize(normalizedRaw);
    final chunks = <({String text, Color? color})>[];

    void pushChunk(String text, Color? color) {
      if (text.isEmpty) return;
      // Pull ONLY the leading combining diacritics (1-2 marks) onto the previous span
      // so HarfBuzz never orphans a harakah, while keeping the rest of `text` in its OWN color!
      if (chunks.isNotEmpty && color != chunks.last.color) {
        final m = _leadingMarksRegex.firstMatch(text);
        if (m != null) {
          final marks = m.group(0)!;
          final prev = chunks.removeLast();
          chunks.add((text: '${prev.text}$marks', color: prev.color));
          text = text.substring(m.end);
          if (text.isEmpty) return;
        }
      }
      if (chunks.isNotEmpty && chunks.last.color == color) {
        final prev = chunks.removeLast();
        chunks.add((text: '${prev.text}$text', color: color));
      } else {
        chunks.add((text: text, color: color));
      }
    }

    for (final tok in tokens) {
      final col = tok.code != null ? _colorForCode(tok.code!, colors) : null;
      pushChunk(tok.text, col);
    }

    return chunks
        .map((ch) => TextSpan(
              text: ch.text,
              style: ch.color == null ? baseStyle : baseStyle.copyWith(color: ch.color),
            ))
        .toList();
  }

  /// Strips Quranic Uthmani harakat & small-high marks so UI Surah titles
  /// render cleanly in Cairo (e.g. `سُورَةُ ٱلۡمُلۡكِ` -> `سورة الملك`).
  static String cleanArabicTitle(String raw) {
    return raw
        .replaceAll('ٱ', 'ا')
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]'), '')
        .trim();
  }

  /// Converts standard digits into Arabic-Indic digits for authentic Mushaf feel.
  static String toArabicDigits(int number) {
    const map = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((ch) {
      final d = int.tryParse(ch);
      return d != null ? map[d] : ch;
    }).join();
  }
}
