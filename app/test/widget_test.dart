import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tumaninah/state/app_state.dart';
import 'package:tumaninah/theme/app_theme.dart';
import 'package:tumaninah/utils/tajweed_parser.dart';

void main() {
  test('TajweedParser strips markup, normalizes Uthmani KFGQPC marks, and produces colored spans accurately', () {
    const sample = 'قُلْ هُوَ [h:8078[ٱ]للَّهُ أَحَ[q[د]ٌ';
    expect(TajweedParser.stripTags(sample), 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ');

    // Verify U+0672 and U+06DF (dotted-circle glyphs in KFGQPC v18) never appear in output!
    const baqarahSample = 'ذ[n[َ\u0672]لِكَ [h:11[ٱ]لْكِتَ[n[ـٰ]بُ قَالُو[s[اْ] أَنَا\u06DF';
    final normalized = TajweedParser.stripTags(baqarahSample);
    expect(normalized.contains('\u0672'), isFalse);
    expect(normalized.contains('\u06DF'), isFalse);
    expect(normalized.contains('\u0670'), isTrue);
    expect(normalized.contains('\u06E1'), isTrue);
    expect(normalized.contains('\u0627\u0652'), isTrue);

    final spans = TajweedParser.parse(
      sample,
      colors: TumaColors.light,
      tajweedEnabled: true,
      baseStyle: const TextStyle(color: Colors.black),
    );
    expect(spans.length, greaterThan(1));
    expect(spans.any((s) => s.style?.color == TumaColors.light.tajweedQalqalah), isTrue);

    // Regression test: leading harakah after a colored Tajweed tag must NOT bleed color into following plain words!
    const bleedSample = '[g[نّ]َارِ هُمْ فِيهَا خَٰلِدُونَ';
    final bleedSpans = TajweedParser.parse(
      bleedSample,
      colors: TumaColors.light,
      tajweedEnabled: true,
      baseStyle: const TextStyle(color: Colors.black),
    );
    expect(bleedSpans.length, 2);
    expect(bleedSpans[0].style?.color, TumaColors.light.tajweedIdgham);
    expect(bleedSpans[1].style?.color, Colors.black);
    expect(bleedSpans[1].text?.contains('خَٰلِدُونَ'), isTrue);
  });

  test('Arabic digits conversion works properly', () {
    expect(TajweedParser.toArabicDigits(604), '٦٠٤');
    expect(TajweedParser.toArabicDigits(33), '٣٣');
  });

  test('AppState adaptive personas configure font size, view mode, and reciter', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();

    state.setPersona(PersonaMode.kids);
    expect(state.mushafViewMode, MushafViewMode.verseByVerse);
    expect(state.fontSize, 28.0);
    expect(state.reciterId, 'minshawi_murattal');
    expect(state.repeatCount, 3);

    state.setPersona(PersonaMode.seniors);
    expect(state.fontSize, 32.0);
    expect(state.mushafViewMode, MushafViewMode.verseByVerse);
  });

  test('Kids gift redemption and Parent approval workflow works end-to-end', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();

    final gifts = GiftItem.forGender(true);
    final choco = gifts.firstWhere((g) => g.id == 'choco'); // 30 pts
    expect(state.kidsPoints, 65);

    final ok = state.requestGift(choco);
    expect(ok, isTrue);
    expect(state.kidsPoints, 35);
    expect(state.requestedGifts.length, 1);

    state.approveAndDeliverGift(0);
    expect(state.requestedGifts, isEmpty);
  });

  test('Custom Dhikr creation, daily count log, and deletion work cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();

    final initialLen = state.customAdhkar.length;
    state.addCustomDhikr('لا إله إلا الله', 50);
    expect(state.customAdhkar.length, initialLen + 1);
    expect(state.customAdhkar.last.targetCount, 50);

    state.recordDhikrTap('لا إله إلا الله');
    state.recordDhikrTap('لا إله إلا الله');
    expect(state.totalAdhkarToday, 2);

    state.deleteCustomDhikr(state.customAdhkar.last.id);
    expect(state.customAdhkar.length, initialLen);
  });

  test('Full 6,236-ayah Mushaf integrity audit: zero leftover brackets, zero broken glyphs, zero color bleed', () {
    final raw = File('assets/data/quran_tajweed.json').readAsStringSync();
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final surahs = data['surahs'] as List<dynamic>;
    expect(surahs.length, 114);

    int totalAyahs = 0;
    final pages = <int>{};
    const baseStyle = TextStyle(color: Colors.black);

    for (final s in surahs) {
      final ayahs = (s as Map<String, dynamic>)['ayahs'] as List<dynamic>;
      for (final a in ayahs) {
        final m = a as Map<String, dynamic>;
        totalAyahs++;
        pages.add(m['p'] as int);
        final rawText = m['t'] as String;

        final stripped = TajweedParser.stripTags(rawText);
        expect(stripped.contains('['), isFalse, reason: 'Leftover [ in ${s['n']}:${m['n']}');
        expect(stripped.contains(']'), isFalse, reason: 'Leftover ] in ${s['n']}:${m['n']}');
        expect(stripped.contains('\u0672'), isFalse, reason: 'Unnormalized U+0672 in ${s['n']}:${m['n']}');
        expect(stripped.contains('\u06DF'), isFalse, reason: 'Unnormalized U+06DF in ${s['n']}:${m['n']}');

        final spans = TajweedParser.parse(
          rawText,
          colors: TumaColors.light,
          tajweedEnabled: true,
          baseStyle: baseStyle,
        );
        final joined = spans.map((sp) => sp.text ?? '').join();
        expect(joined, stripped, reason: 'Parse mismatch in ${s['n']}:${m['n']}');
      }
    }

    expect(totalAyahs, 6236);
    expect(pages.length, 604);
  });
}
