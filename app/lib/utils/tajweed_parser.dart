import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Parses AlQuran Cloud `quran-tajweed` bracket markup `[code:id[text]` into
/// rich colored [TextSpan]s, or clean plain text when Tajweed coloring is OFF.
class TajweedParser {
  static final RegExp _tagRegex = RegExp(r'\[([a-z])(?::\d+)?\[([^\]]+)\]');

  static Color _colorForCode(String code, TumaColors c) {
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
      case 'n': // Madd 2 Normal
        return c.tajweedMadd;
      case 'h': // Hamzat Wasl
      case 'l': // Lam Shamsiyyah
      case 's': // Silent letter
        return c.tajweedSilent;
      default:
        return c.textPrimary;
    }
  }

  /// Strips all Tajweed markup brackets and returns pure Uthmani text.
  static String stripTags(String raw) {
    return raw.replaceAllMapped(_tagRegex, (m) => m.group(2) ?? '');
  }

  /// Converts a raw Tajweed-tagged ayah string into inline styled [TextSpan]s.
  static List<TextSpan> parse(
    String raw, {
    required TumaColors colors,
    required bool tajweedEnabled,
    required TextStyle baseStyle,
  }) {
    if (!tajweedEnabled) {
      return [TextSpan(text: stripTags(raw), style: baseStyle)];
    }

    final spans = <TextSpan>[];
    int lastIndex = 0;

    for (final match in _tagRegex.allMatches(raw)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: raw.substring(lastIndex, match.start),
          style: baseStyle,
        ));
      }
      final code = match.group(1) ?? '';
      final text = match.group(2) ?? '';
      spans.add(TextSpan(
        text: text,
        style: baseStyle.copyWith(color: _colorForCode(code, colors)),
      ));
      lastIndex = match.end;
    }

    if (lastIndex < raw.length) {
      spans.add(TextSpan(
        text: raw.substring(lastIndex),
        style: baseStyle,
      ));
    }
    return spans;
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
