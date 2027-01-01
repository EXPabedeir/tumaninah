import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tumaninah/models/quran_models.dart';
import 'package:tumaninah/services/quran_search_service.dart';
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
        expect(stripped.contains('\u06ED'), isFalse, reason: 'Unnormalized low Iqlab meem U+06ED in ${s['n']}:${m['n']}');
        expect(stripped.contains('\u0670\u06E4'), isFalse, reason: 'Broken flat-bar U+06E4 after dagger-alif in ${s['n']}:${m['n']}');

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

  test('v1.1.0 features: 16 reciters, word audio URL, 3 Tajweed modes, speed, notes, highlights & ink strokes', () async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.init();

    // 16 reciters including Abdul Basit Murattal & Mujawwad
    expect(ReciterModel.all.length, greaterThanOrEqualTo(16));
    expect(ReciterModel.all.any((r) => r.id == 'abdul_basit'), isTrue);
    expect(ReciterModel.all.any((r) => r.id == 'abdul_basit_mujawwad'), isTrue);

    // Word-by-word CDN audio URL format
    const sampleAyah = AyahModel(
      globalNumber: 1,
      numberInSurah: 1,
      surahNumber: 1,
      surahNameAr: 'سورة الفاتحة',
      surahNameEn: 'Al-Fatihah',
      page: 1,
      juz: 1,
      hizbQuarter: 1,
      rawTajweedText: 'بِسْمِ [h:1[ٱ]للَّهِ',
    );
    expect(sampleAyah.wordAudioUrl(2), 'https://audio.qurancdn.com/wbw/001_001_002.mp3');

    // 3 Tajweed display modes + written rules summary
    state.setTajweedMode(TajweedDisplayMode.textOnly);
    expect(state.tajweedMode, TajweedDisplayMode.textOnly);
    state.setTajweedMode(TajweedDisplayMode.coloredAndText);
    expect(state.tajweedMode, TajweedDisplayMode.coloredAndText);
    final rules = TajweedParser.extractRulesSummary('قُلْ هُوَ ٱللَّهُ أَحَ[q[د]ٌ [g[نّ]َارِ', colors: TumaColors.light, isAr: true);
    expect(rules.length, 2);

    // Playback speed capped at 1.0x (slow-down only: 0.25x..1.0x)
    state.setPlaybackSpeed(0.25);
    expect(state.playbackSpeed, 0.25);
    state.setPlaybackSpeed(0.75);
    expect(state.playbackSpeed, 0.75);
    state.setPlaybackSpeed(1.5);
    expect(state.playbackSpeed, 1.0);

    // 604-page 15-line Madinah Mushaf map integrity + Tajweed word splitter
    final linesJson = jsonDecode(File('assets/data/mushaf_lines.json').readAsStringSync()) as List<dynamic>;
    expect(linesJson.length, 604);
    expect((linesJson[12] as List<dynamic>).length, 15); // Page 13 has exact 15 lines!
    final splitWords = TajweedParser.splitTajweedWords('قُلْ هُوَ [h:8078[ٱ]للَّهُ أَحَ[q[د]ٌ');
    expect(splitWords.length, 4);
    expect(splitWords.map((w) => w.map((t) => t.text).join()).join(' '), 'قُلۡ هُوَ ٱللَّهُ أَحَدٌ');

    // Sticky Notes, Ayah Highlights & Freehand Ink Strokes persistence
    state.setAyahNote(7, 'تدبّر عظيم');
    expect(state.ayahNotes[7], 'تدبّر عظيم');
    state.setAyahHighlight(7, 0x33C6A15B);
    expect(state.ayahHighlights[7], 0x33C6A15B);
    state.addPageInkStroke(1, {'color': 0x55C6A15B, 'width': 12.0, 'points': [[0.1, 0.2], [0.5, 0.6]]});
    expect(state.pageInkStrokes[1]?.length, 1);
    state.undoPageInkStroke(1);
    expect(state.pageInkStrokes[1], isNull);
  });

  test('QuranSearchService normalizes Arabic harakat, dagger alif, and detects smart intents', () {
    expect(QuranSearchService.normalizeArabic('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ'), 'بسم الله الرحمن');
    expect(QuranSearchService.normalizeArabic('ٱلصَّلَوٰةَ', expandDaggerAlif: true), 'الصلاه');
    expect(QuranSearchService.toAsciiDigits('ص ١٦٧'), 'ص 167');
    expect(QuranSearchService.wordMatchesQuery('ٱلرَّحۡمَٰنِ', 'الرحمن'), isTrue);
    expect(QuranSearchService.wordMatchesQuery('ٱلصَّلَوٰةَ', 'الصلاة'), isTrue);
    expect(QuranSearchService.wordMatchesQuery('يَٰٓأَيُّهَا', 'يا أيها'), isTrue);

    final pageIntent = QuranSearchService.instance.smartSearch('ص ١٦٧');
    expect(pageIntent.directPage, 167);
    final juzIntent = QuranSearchService.instance.smartSearch('جزء ٣٠');
    expect(juzIntent.directJuz?.juz, 30);
    expect(juzIntent.directJuz?.startPage, 582);
  });
}
