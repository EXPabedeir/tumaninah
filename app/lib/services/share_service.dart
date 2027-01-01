import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/tuma_toast.dart';

/// Native Share & Copy-Link service for sharing the official GitHub download link.
/// Uses Android's built-in `Intent.ACTION_SEND` chooser via MethodChannel (zero plugin bloat)
/// and gracefully falls back to clipboard copy on Web/Desktop/iOS.
class ShareService {
  static const _channel = MethodChannel('com.tumaninah/updater');

  /// Always redirects to the newest GitHub release (APKs + iOS .ipa).
  static const String downloadUrl = 'https://github.com/EXPabedeir/tumaninah/releases/latest';

  static String buildShareMessage({required bool isAr}) {
    if (isAr) {
      return '✨ تطبيق «طمأنينة» — مصحف تفاعلي كامل (مصحف المدينة ١٥ سطر) بالتجويد الملوّن والمكتوب، وأذكار الصباح والمساء وبعد الصلاة بدون إنترنت أو إعلانات، مجاني ومفتوح المصدر 🕌📖\n\n'
          'حمّل أحدث نسخة مباشرة من GitHub:\n'
          '$downloadUrl';
    }
    return '✨ Tuma’ninah — Calm interactive 15-line Madinah Mushaf with color-coded & inline Tajweed, verse-by-verse reciters, and authentic daily Adhkar. 100% offline, ad-free & open-source 🕌📖\n\n'
        'Download the latest release from GitHub:\n'
        '$downloadUrl';
  }

  /// Opens the native Android share sheet with the invitation & GitHub download URL.
  /// Falls back to copying the link to clipboard if native share isn't available.
  static Future<void> shareApp(BuildContext context, {required bool isAr}) async {
    final message = buildShareMessage(isAr: isAr);
    final subject = isAr ? 'تطبيق طمأنينة — المصحف والأذكار' : 'Tuma’ninah — Quran & Adhkar';
    final chooserTitle = isAr ? 'مشاركة رابط تحميل طمأنينة' : 'Share Tuma’ninah Download Link';

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final ok = await _channel.invokeMethod<bool>('shareText', {
          'text': message,
          'subject': subject,
          'chooserTitle': chooserTitle,
        });
        if (ok == true) return;
      } catch (_) {
        // Fall through to clipboard fallback
      }
    }

    await Clipboard.setData(ClipboardData(text: message));
    if (!context.mounted) return;
    TumaToast.show(
      context,
      isAr ? 'تم نسخ رسالة ورابط التحميل ✓' : 'Download link & message copied ✓',
      icon: Icons.check_circle_rounded,
    );
  }

  /// Copies just the clean GitHub latest release URL to clipboard.
  static Future<void> copyDownloadLink(BuildContext context, {required bool isAr}) async {
    await Clipboard.setData(const ClipboardData(text: downloadUrl));
    if (!context.mounted) return;
    TumaToast.show(
      context,
      isAr ? 'تم نسخ رابط التحميل (GitHub) ✓' : 'GitHub download link copied ✓',
      icon: Icons.link_rounded,
    );
  }
}
