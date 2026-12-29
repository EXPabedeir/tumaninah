import 'package:flutter/material.dart';
import '../services/update_service.dart';
import '../theme/app_theme.dart';
import 'tuma_toast.dart';

/// Modern in-app update sheet showing release notes, live download progress bar
/// (or instant 1-tap install if already silently pre-downloaded in the background!).
void showUpdateAvailableSheet(
  BuildContext context,
  AppUpdateInfo info, {
  required bool isAr,
  String? preDownloadedApkPath,
}) {
  final c = TumaColors.of(context);

  showModalBottomSheet(
    context: context,
    isDismissible: true,
    backgroundColor: c.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => _UpdateSheetContent(
      info: info,
      isAr: isAr,
      preDownloadedApkPath: preDownloadedApkPath,
    ),
  );
}

class _UpdateSheetContent extends StatefulWidget {
  final AppUpdateInfo info;
  final bool isAr;
  final String? preDownloadedApkPath;

  const _UpdateSheetContent({
    required this.info,
    required this.isAr,
    this.preDownloadedApkPath,
  });

  @override
  State<_UpdateSheetContent> createState() => _UpdateSheetContentState();
}

class _UpdateSheetContentState extends State<_UpdateSheetContent> {
  bool _downloading = false;
  double _progress = 0.0;
  String? _error;

  bool get _isReadyInstant => widget.preDownloadedApkPath != null;

  Future<void> _startDownload() async {
    if (_isReadyInstant) {
      try {
        await UpdateService.installDownloadedApk(widget.preDownloadedApkPath!);
        if (mounted) Navigator.pop(context);
      } catch (_) {
        if (mounted) {
          TumaToast.show(context, widget.isAr ? 'تعذّر فتح المثبّت، حاول مجدداً.' : 'Could not open installer.', icon: Icons.error_outline_rounded, isWarning: true);
        }
      }
      return;
    }

    setState(() {
      _downloading = true;
      _progress = 0.0;
      _error = null;
    });
    try {
      await UpdateService.downloadAndInstall(
        widget.info,
        onProgress: (p) {
          if (mounted) setState(() => _progress = p);
        },
      );
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _downloading = false;
          _error = widget.isAr ? 'تعذّر تحميل التحديث، حاول مرة أخرى.' : 'Update download failed. Please try again.';
        });
        TumaToast.show(context, _error!, icon: Icons.error_outline_rounded, isWarning: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = TumaColors.of(context);
    final ar = widget.isAr;

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 26),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Container(width: 44, height: 5, decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(99)))),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: c.surfaceEmerald, borderRadius: BorderRadius.circular(15)),
                child: Icon(Icons.system_update_rounded, color: c.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? 'يتوفر تحديث جديد لطمأنينة! ✨' : 'New Update Available! ✨', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: c.textPrimary)),
                    Text(
                      ar
                          ? 'الإصدار ${widget.info.latestVersion} • الحجم ${widget.info.sizeLabelMB}'
                          : 'Version ${widget.info.latestVersion} • ${widget.info.sizeLabelMB}',
                      style: TextStyle(fontSize: 12, color: c.accentGold, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (widget.info.releaseNotes.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              constraints: const BoxConstraints(maxHeight: 160),
              decoration: BoxDecoration(
                color: c.canvas,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: c.borderSubtle),
              ),
              child: SingleChildScrollView(
                child: Text(widget.info.releaseNotes, style: TextStyle(fontSize: 12.5, color: c.textSecondary, height: 1.55)),
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (_downloading) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: _progress > 0 ? _progress : null,
                minHeight: 10,
                backgroundColor: c.surfaceSubtle,
                color: c.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ar ? 'جاري تحميل التحديث... ${(_progress * 100).round()}٪' : 'Downloading update... ${(_progress * 100).round()}%',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: c.primary),
            ),
          ] else ...[
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: c.primary,
                foregroundColor: c.textOnPrimary,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: _startDownload,
              icon: Icon(_isReadyInstant ? Icons.bolt_rounded : Icons.download_rounded),
              label: Text(
                _isReadyInstant
                    ? (ar ? 'تثبيت التحديث فوراً (تم التحميل بالخلفية) ⚡' : 'Install Now (Pre-downloaded) ⚡')
                    : (ar ? 'تحميل وتحديث الآن' : 'Download & Update Now'),
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(ar ? 'لاحقاً' : 'Later', style: TextStyle(color: c.textSecondary)),
            ),
          ],
        ],
      ),
    );
  }
}
