import 'package:flutter/services.dart';
import '../services/quran_repository.dart';
import '../utils/tajweed_parser.dart';

/// Syncs last reading page, Surah name, and today's Adhkar count with the native
/// Android Home Screen Widgets (Mushaf + Interactive Tasbih) and handles deep-link tabs.
class WidgetSyncService {
  static const MethodChannel _channel = MethodChannel('com.tumaninah/widget');

  static void setOnOpenTabHandler(void Function(int tab) onOpenTab) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onOpenTab' && call.arguments is int) {
        onOpenTab(call.arguments as int);
      }
    });
  }

  static Future<int?> consumePendingTab() async {
    try {
      final res = await _channel.invokeMethod<int>('consumePendingTab');
      return res;
    } catch (_) {
      return null;
    }
  }

  static Future<int> consumeWidgetTasbihDelta() async {
    try {
      final res = await _channel.invokeMethod<int>('consumeWidgetTasbihDelta');
      return res ?? 0;
    } catch (_) {
      return 0;
    }
  }

  /// Requests Android (8+) to pin either the `"mushaf"` or `"tasbih"` widget directly to the Home Screen.
  static Future<bool> pinWidget(String type) async {
    try {
      final res = await _channel.invokeMethod<bool>('pinWidget', {'type': type});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Opens Xiaomi MIUI App Permissions (or Android App Settings) so user can allow "Home screen shortcuts".
  static Future<void> openWidgetPermissions() async {
    try {
      await _channel.invokeMethod('openWidgetPermissions');
    } catch (_) {}
  }

  static Future<void> sync({
    required int lastPage,
    required int todayAdhkar,
    required int dailyGoal,
  }) async {
    try {
      String surahName = 'سورة الفاتحة';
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
