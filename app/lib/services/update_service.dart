import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class AppUpdateInfo {
  final String latestVersion;
  final String currentVersion;
  final String releaseNotes;
  final String apkDownloadUrl;
  final int apkSizeBytes;

  const AppUpdateInfo({
    required this.latestVersion,
    required this.currentVersion,
    required this.releaseNotes,
    required this.apkDownloadUrl,
    required this.apkSizeBytes,
  });

  String get sizeLabelMB => '${(apkSizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// Checks GitHub Releases (`EXPabedeir/tumaninah`) for newer Android APK versions,
/// streams the APK into app cache with live progress, and launches the native Android installer.
class UpdateService {
  static const String repoOwner = 'EXPabedeir';
  static const String repoName = 'tumaninah';
  static const MethodChannel _channel = MethodChannel('com.tumaninah/updater');

  static bool get isSupportedPlatform => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<String> getCurrentVersion() async {
    if (!isSupportedPlatform) return '1.0.0';
    try {
      final v = await _channel.invokeMethod<String>('getAppVersion');
      return v ?? '1.0.0';
    } catch (_) {
      return '1.0.0';
    }
  }

  /// Returns [AppUpdateInfo] if a newer GitHub Release with an `.apk` asset exists, else `null`.
  static Future<AppUpdateInfo?> checkForUpdate() async {
    if (!isSupportedPlatform) return null;
    try {
      final current = await getCurrentVersion();
      final uri = Uri.parse('https://api.github.com/repos/$repoOwner/$repoName/releases/latest');
      final res = await http.get(uri, headers: {'Accept': 'application/vnd.github+json'}).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] as String?) ?? '';
      final latest = rawTag.replaceFirst(RegExp(r'^[vV]'), '').trim();
      if (latest.isEmpty || !_isNewerVersion(latest, current)) return null;

      final assets = (data['assets'] as List<dynamic>?) ?? [];
      Map<String, dynamic>? apkAsset;
      for (final a in assets) {
        final m = a as Map<String, dynamic>;
        final name = (m['name'] as String?)?.toLowerCase() ?? '';
        if (name.endsWith('.apk')) {
          apkAsset = m;
          break;
        }
      }
      if (apkAsset == null) return null;

      return AppUpdateInfo(
        latestVersion: latest,
        currentVersion: current,
        releaseNotes: ((data['body'] as String?) ?? '').trim(),
        apkDownloadUrl: apkAsset['browser_download_url'] as String,
        apkSizeBytes: (apkAsset['size'] as int?) ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  /// Downloads the APK with streaming progress (0.0 .. 1.0) and triggers Android's native installer.
  static Future<void> downloadAndInstall(
    AppUpdateInfo info, {
    required void Function(double progress) onProgress,
  }) async {
    final cacheDir = await _channel.invokeMethod<String>('getUpdateCacheDir');
    if (cacheDir == null || cacheDir.isEmpty) {
      throw Exception('Cache directory unavailable');
    }

    final filePath = '$cacheDir/tumaninah_${info.latestVersion}.apk';
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }

    final client = http.Client();
    try {
      final request = http.Request('GET', Uri.parse(info.apkDownloadUrl));
      final response = await client.send(request);
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final total = response.contentLength ?? info.apkSizeBytes;
      int received = 0;
      final sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (total > 0) {
          onProgress((received / total).clamp(0.0, 1.0));
        }
      }
      await sink.flush();
      await sink.close();
      onProgress(1.0);
    } finally {
      client.close();
    }

    await _channel.invokeMethod('installApk', {'path': filePath});
  }

  /// Compares semantic versions like "1.0.1" > "1.0.0".
  static bool _isNewerVersion(String latest, String current) {
    final lParts = latest.split('.').map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0).toList();
    final cParts = current.split('.').map((e) => int.tryParse(e.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0).toList();
    final len = lParts.length > cParts.length ? lParts.length : cParts.length;
    for (int i = 0; i < len; i++) {
      final l = i < lParts.length ? lParts[i] : 0;
      final c = i < cParts.length ? cParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}
