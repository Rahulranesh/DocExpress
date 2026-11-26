import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Data model representing the store update evaluation
class AppUpdateResult {
  final bool isUpdateAvailable;
  final String currentVersion;
  final String currentBuild;
  final String storeVersion;
  final String releaseNotes;
  final String storeUrl;

  const AppUpdateResult({
    required this.isUpdateAvailable,
    required this.currentVersion,
    required this.currentBuild,
    required this.storeVersion,
    required this.releaseNotes,
    required this.storeUrl,
  });
}

/// Feature item for "What's New" sheet
class WhatsNewFeature {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const WhatsNewFeature({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
  });
}

/// Complete, automated In-App Update Checker and "What's New" management service.
class AppUpdateService {
  AppUpdateService._internal();
  static final AppUpdateService instance = AppUpdateService._internal();
  factory AppUpdateService() => instance;

  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 6),
      receiveTimeout: const Duration(seconds: 6),
      headers: {
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
      },
    ),
  );

  static const String _keyDismissedTime = 'docxpress_update_dismissed_time';
  static const String _keyLastSeenVersion = 'docxpress_last_seen_version';

  // Official App Identifiers
  static const String appleAppId = '6813131037';
  static const String defaultBundleId = 'com.ranesh.docxpress';

  PackageInfo? _cachedPackageInfo;

  /// Retrieve locally installed package details via package_info_plus
  Future<PackageInfo> getPackageInfo() async {
    if (_cachedPackageInfo != null) return _cachedPackageInfo!;
    try {
      _cachedPackageInfo = await PackageInfo.fromPlatform();
      return _cachedPackageInfo!;
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Error fetching PackageInfo: $e');
      return PackageInfo(
        appName: 'Docxpress',
        packageName: defaultBundleId,
        version: '1.0.12',
        buildNumber: '31',
        buildSignature: '',
      );
    }
  }

  /// Clean, robust semantic version comparison (returns true if storeVersion > localVersion)
  bool isNewerVersion(String storeVersion, String localVersion) {
    try {
      // Separate base semver from build metadata or prerelease tags (e.g., '1.0.12+35' -> '1.0.12')
      final baseStore = storeVersion.split('+')[0].split('-')[0].trim();
      final baseLocal = localVersion.split('+')[0].split('-')[0].trim();

      final cleanStore = baseStore.replaceAll(RegExp(r'[^0-9.]'), '').trim();
      final cleanLocal = baseLocal.replaceAll(RegExp(r'[^0-9.]'), '').trim();

      if (cleanStore.isEmpty || cleanLocal.isEmpty) return false;

      final storeParts = cleanStore.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final localParts = cleanLocal.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      final maxLen = storeParts.length > localParts.length ? storeParts.length : localParts.length;

      for (int i = 0; i < maxLen; i++) {
        final s = i < storeParts.length ? storeParts[i] : 0;
        final l = i < localParts.length ? localParts[i] : 0;

        if (s > l) return true;
        if (s < l) return false;
      }
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Error comparing semver: $e');
    }
    return false;
  }

  /// Check whether the soft update prompt is currently throttled (24-hour cool-down)
  Future<bool> isThrottled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastDismissedMs = prefs.getInt(_keyDismissedTime) ?? 0;
      if (lastDismissedMs <= 0) return false;

      final lastDismissedDate = DateTime.fromMillisecondsSinceEpoch(lastDismissedMs);
      final diff = DateTime.now().difference(lastDismissedDate);
      return diff.inHours < 24;
    } catch (_) {
      return false;
    }
  }

  /// Record user dismissal timestamp ("Maybe Later")
  Future<void> dismissUpdate() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyDismissedTime, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Error saving dismissal timestamp: $e');
    }
  }

  /// Perform live store version checking
  Future<AppUpdateResult> checkForUpdate({bool ignoreThrottle = false}) async {
    final info = await getPackageInfo();
    final localVersion = info.version;
    final localBuild = info.buildNumber;
    final bundleId = info.packageName.isNotEmpty ? info.packageName : defaultBundleId;

    if (!ignoreThrottle && await isThrottled()) {
      debugPrint('ℹ️ [AppUpdateService] Update check throttled (user tapped Maybe Later within 24h)');
      return AppUpdateResult(
        isUpdateAvailable: false,
        currentVersion: localVersion,
        currentBuild: localBuild,
        storeVersion: localVersion,
        releaseNotes: '',
        storeUrl: '',
      );
    }

    if (Platform.isIOS) {
      return _checkAppleAppStore(bundleId, localVersion, localBuild);
    } else {
      return _checkGooglePlayStore(bundleId, localVersion, localBuild);
    }
  }

  /// iOS checking via official Apple iTunes Lookup API
  Future<AppUpdateResult> _checkAppleAppStore(
    String bundleId,
    String localVersion,
    String localBuild,
  ) async {
    const fallbackUrl = 'https://apps.apple.com/app/id$appleAppId';

    try {
      final queryUrl = 'https://itunes.apple.com/lookup?bundleId=$bundleId&_t=${DateTime.now().millisecondsSinceEpoch}';
      final response = await _dio.get<String>(
        queryUrl,
        options: Options(responseType: ResponseType.plain),
      );

      if (response.statusCode == 200 && response.data != null) {
        final Map<String, dynamic> data = jsonDecode(response.data!);
        final int count = data['resultCount'] ?? 0;
        final List results = data['results'] ?? [];

        if (count > 0 && results.isNotEmpty) {
          final first = results.first as Map<String, dynamic>;
          final storeVersion = (first['version'] ?? '').toString();
          final releaseNotes = (first['releaseNotes'] ?? '').toString();
          final trackViewUrl = (first['trackViewUrl'] ?? fallbackUrl).toString();

          final hasUpdate = isNewerVersion(storeVersion, localVersion);

          return AppUpdateResult(
            isUpdateAvailable: hasUpdate,
            currentVersion: localVersion,
            currentBuild: localBuild,
            storeVersion: storeVersion,
            releaseNotes: releaseNotes.isNotEmpty
                ? releaseNotes
                : 'Performance improvements, bug fixes, and new document tools.',
            storeUrl: trackViewUrl,
          );
        }
      }
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] iOS App Store check error: $e');
    }

    return AppUpdateResult(
      isUpdateAvailable: false,
      currentVersion: localVersion,
      currentBuild: localBuild,
      storeVersion: localVersion,
      releaseNotes: '',
      storeUrl: fallbackUrl,
    );
  }

  /// Android checking (Play Store URL / Remote version endpoint)
  Future<AppUpdateResult> _checkGooglePlayStore(
    String bundleId,
    String localVersion,
    String localBuild,
  ) async {
    final playStoreUrl = 'https://play.google.com/store/apps/details?id=$bundleId';

    try {
      // Multi-tier CDN fallback: Firebase Hosting -> GitHub Raw CDN -> Render Backend
      const primaryEndpoint = 'https://docxpress-4ca3f.web.app/version.json';
      const githubEndpoint = 'https://raw.githubusercontent.com/Rahulranesh/DocExpress/main/public_web/version.json';
      final backendEndpoint = 'https://docback-5lxm.onrender.com/api/version?bundleId=$bundleId';

      Response<Map<String, dynamic>>? response;
      try {
        response = await _dio.get<Map<String, dynamic>>(
          primaryEndpoint,
          options: Options(
            responseType: ResponseType.json,
            headers: {'Cache-Control': 'no-cache'},
          ),
        );
      } catch (_) {
        try {
          response = await _dio.get<Map<String, dynamic>>(
            githubEndpoint,
            options: Options(
              responseType: ResponseType.json,
              headers: {'Cache-Control': 'no-cache'},
            ),
          );
        } catch (_) {
          response = await _dio.get<Map<String, dynamic>>(backendEndpoint);
        }
      }

      if (response != null && response.statusCode == 200 && response.data != null) {
        final storeVersion = response.data!['version']?.toString() ??
            response.data!['latest_version']?.toString() ??
            localVersion;
        final notes = response.data!['releaseNotes']?.toString() ??
            response.data!['release_notes']?.toString() ??
            'Fresh document enhancements, faster compression, and bug fixes.';
        final url = response.data!['storeUrl']?.toString() ??
            response.data!['store_url']?.toString() ??
            playStoreUrl;

        final hasUpdate = isNewerVersion(storeVersion, localVersion);

        return AppUpdateResult(
          isUpdateAvailable: hasUpdate,
          currentVersion: localVersion,
          currentBuild: localBuild,
          storeVersion: storeVersion,
          releaseNotes: notes,
          storeUrl: url,
        );
      }
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Android version check note: $e');
    }

    return AppUpdateResult(
      isUpdateAvailable: false,
      currentVersion: localVersion,
      currentBuild: localBuild,
      storeVersion: localVersion,
      releaseNotes: '',
      storeUrl: playStoreUrl,
    );
  }

  /// Determine if "What's New" welcome sheet should be presented
  Future<bool> shouldShowWhatsNew() async {
    try {
      final info = await getPackageInfo();
      final currentVersion = info.version;

      final prefs = await SharedPreferences.getInstance();
      final lastSeenVersion = prefs.getString(_keyLastSeenVersion);

      // First time installation: save current version and do not annoy the user
      if (lastSeenVersion == null) {
        await prefs.setString(_keyLastSeenVersion, currentVersion);
        return false;
      }

      // If user successfully updated to a newer version than last seen
      if (isNewerVersion(currentVersion, lastSeenVersion)) {
        return true;
      }
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Error checking whats new: $e');
    }
    return false;
  }

  /// Mark the current version as seen in SharedPreferences
  Future<void> markWhatsNewSeen() async {
    try {
      final info = await getPackageInfo();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLastSeenVersion, info.version);
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Error saving whats new seen version: $e');
    }
  }

  /// Launch App Store / Google Play Store via url_launcher
  Future<bool> launchStore(String url) async {
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('⚠️ [AppUpdateService] Error launching store URL: $e');
    }
    return false;
  }

  /// Curated release highlights for "What's New" sheet
  List<WhatsNewFeature> getReleaseFeatures(String version) {
    return [
      const WhatsNewFeature(
        icon: Icons.folder_special_rounded,
        color: Color(0xFF1A73E8),
        title: 'All-In-One Document Suite',
        description:
            'Read, convert, and manage PDF, Word (.docx), Excel (.xlsx), and PowerPoint (.pptx) documents offline.',
      ),
      const WhatsNewFeature(
        icon: Icons.document_scanner_rounded,
        color: Color(0xFF34A853),
        title: 'Enhanced HD Document Scanner',
        description:
            'Instant camera-to-PDF scanning with perspective auto-cropping and black & white document filters.',
      ),
      const WhatsNewFeature(
        icon: Icons.speed_rounded,
        color: Color(0xFFF59E0B),
        title: 'Fast Offline Compression & Tools',
        description:
            'Reduce PDF and image sizes without quality loss. Merge, split, protect, and sign documents locally.',
      ),
      const WhatsNewFeature(
        icon: Icons.palette_rounded,
        color: Color(0xFF8B5CF6),
        title: 'Modern Themes & Accent Colors',
        description:
            'Customizable color palettes and fluent dark mode for comfortable reading in any environment.',
      ),
      const WhatsNewFeature(
        icon: Icons.security_rounded,
        color: Color(0xFF10B981),
        title: '100% On-Device Privacy',
        description:
            'Your sensitive files never leave your phone. All document processing takes place completely offline.',
      ),
    ];
  }
}
