import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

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

/// Checks GitHub Releases (`EXPabedeir/tumaninah`) periodically for newer Android APK versions,
/// silently pre-downloads the APK into app cache in the background, and launches Android's
/// native installer instantly with zero wait when ready.
class UpdateService {
  static const String repoOwner = 'EXPabedeir';
  static const String repoName = 'tumaninah';
  static const MethodChannel _channel = MethodChannel('com.tumaninah/updater');
  static const String _lastCheckKey = 'tumaninah_last_update_check_ms';
  static const Duration _periodicInterval = Duration(hours: 4);

  static bool _isSilentDownloading = false;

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

  static Future<String> getDeviceAbi() async {
    if (!isSupportedPlatform) return 'universal';
    try {
      final abi = await _channel.invokeMethod<String>('getDeviceAbi');
      return (abi ?? 'universal').toLowerCase();
    } catch (_) {
      return 'universal';
    }
  }

  /// Returns true if enough time has elapsed since the last periodic check (4 hours).
  static Future<bool> shouldRunPeriodicCheck() async {
    if (!isSupportedPlatform) return false;
    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_lastCheckKey) ?? 0;
    final elapsed = DateTime.now().millisecondsSinceEpoch - lastMs;
    return elapsed >= _periodicInterval.inMilliseconds;
  }

  static Future<void> markCheckedNow() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastCheckKey, DateTime.now().millisecondsSinceEpoch);
  }

  /// Returns [AppUpdateInfo] if a newer GitHub Release with an `.apk` asset exists, else `null`.
  static Future<AppUpdateInfo?> checkForUpdate() async {
    if (!isSupportedPlatform) return null;
    try {
      await markCheckedNow();
      final current = await getCurrentVersion();
      final uri = Uri.parse('https://api.github.com/repos/$repoOwner/$repoName/releases/latest');
      final res = await http.get(uri, headers: {'Accept': 'application/vnd.github+json'}).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final rawTag = (data['tag_name'] as String?) ?? '';
      final latest = rawTag.replaceFirst(RegExp(r'^[vV]'), '').trim();
      if (latest.isEmpty || !_isNewerVersion(latest, current)) return null;

      final assets = (data['assets'] as List<dynamic>?) ?? [];
      final abi = await getDeviceAbi();
      final preferredToken = abi.contains('arm64')
          ? 'arm64'
          : abi.contains('armeabi')
              ? 'armeabi-v7a'
              : 'universal';

      Map<String, dynamic>? apkAsset;
      Map<String, dynamic>? universalFallback;
      Map<String, dynamic>? anyApkFallback;

      for (final a in assets) {
        final m = a as Map<String, dynamic>;
        final name = (m['name'] as String?)?.toLowerCase() ?? '';
        if (!name.endsWith('.apk')) continue;
        anyApkFallback ??= m;
        if (name.contains('universal')) universalFallback ??= m;
        if (name.contains(preferredToken)) {
          apkAsset = m;
          break;
        }
      }
      apkAsset ??= universalFallback ?? anyApkFallback;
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

  /// Silently downloads the APK in the background to cache (reuses already-downloaded file if intact).
  /// Returns the local file path when ready, or `null` if download failed/busy.
  static Future<String?> downloadSilentlyToCache(AppUpdateInfo info) async {
    if (!isSupportedPlatform || _isSilentDownloading) return null;
    _isSilentDownloading = true;
    try {
      final cacheDir = await _channel.invokeMethod<String>('getUpdateCacheDir');
      if (cacheDir == null || cacheDir.isEmpty) return null;

      final filePath = '$cacheDir/tumaninah_${info.latestVersion}.apk';
      final file = File(filePath);

      // Reuse already-downloaded APK if file size matches!
      if (await file.exists()) {
        final len = await file.length();
        if (info.apkSizeBytes > 0 && len == info.apkSizeBytes) {
          return filePath;
        }
        await file.delete();
      }

      final client = http.Client();
      try {
        final request = http.Request('GET', Uri.parse(info.apkDownloadUrl));
        final response = await client.send(request);
        if (response.statusCode != 200) return null;
        final sink = file.openWrite();
        await for (final chunk in response.stream) {
          sink.add(chunk);
        }
        await sink.flush();
        await sink.close();
        return filePath;
      } finally {
        client.close();
      }
    } catch (_) {
      return null;
    } finally {
      _isSilentDownloading = false;
    }
  }

  /// Launches Android's native installer directly on a pre-downloaded APK file.
  static Future<void> installDownloadedApk(String filePath) async {
    await _channel.invokeMethod('installApk', {'path': filePath});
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
      final len = await file.length();
      if (info.apkSizeBytes > 0 && len == info.apkSizeBytes) {
        onProgress(1.0);
        await installDownloadedApk(filePath);
        return;
      }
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

    await installDownloadedApk(filePath);
  }

  /// Compares semantic versions like "1.0.3" > "1.0.2".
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
