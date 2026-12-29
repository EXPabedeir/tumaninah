import 'package:flutter/services.dart';
import '../services/quran_repository.dart';
import '../utils/tajweed_parser.dart';

/// Syncs last reading page, Surah name, and today's Adhkar count to the native
/// Android Home Screen Widget (and iOS WidgetKit via MethodChannel when configured).
class WidgetSyncService {
  static const MethodChannel _channel = MethodChannel('com.tumaninah/widget');

  static Future<void> sync({
    required int lastPage,
    required int todayAdhkar,
    required int dailyGoal,
  }) async {
    try {
      String surahName = 'سورة الملك';
      if (QuranRepository.instance.isLoaded) {
        final ayahs = QuranRepository.instance.ayahsForPage(lastPage);
        if (ayahs.isNotEmpty) {
          surahName = TajweedParser.cleanArabicTitle(ayahs.first.surahNameAr);
        }
      }
      await _channel.invokeMethod('updateWidget', {
        'lastPage': lastPage,
        'surahName': surahName,
        'todayAdhkar': todayAdhkar,
        'dailyGoal': dailyGoal,
      });
    } catch (_) {
      // Safely ignored on Web, Windows, and unit tests where no native widget channel exists.
    }
  }
}
