import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppUpdateType { none, soft, force }

class AppUpdateInfo {
  final AppUpdateType type;
  final String title;
  final String message;
  final String updateUrl;

  const AppUpdateInfo({
    required this.type,
    required this.title,
    required this.message,
    required this.updateUrl,
  });
}

class RemoteConfigService {
  final FirebaseRemoteConfig _remoteConfig;

  RemoteConfigService({FirebaseRemoteConfig? instance})
      : _remoteConfig = instance ?? FirebaseRemoteConfig.instance;

  static final Map<String, dynamic> _defaults = {
    'free_daily_tool_limit': 3,
    'free_allowed_accent_change': false,
    'pro_unlimited_tools': true,
    'tool_scan_limit': 3,
    'tool_ocr_limit': 3,
    'tool_img_pdf_limit': 3,
    'tool_pdf_img_limit': 3,
    'tool_docx_pdf_limit': 3,
    'tool_pdf_docx_limit': 3,
    'tool_excel_pdf_limit': 3,
    'tool_pdf_pptx_limit': 3,
    'tool_img_docx_limit': 3,
    'tool_compress_limit': 3,
    'tool_compress_img_limit': 3,
    'tool_compress_video_limit': 3,
    'tool_merge_limit': 3,
    'tool_split_limit': 3,
    'tool_reorder_limit': 3,
    'tool_watermark_limit': 3,
    'tool_protect_limit': 3,
    'tool_unlock_limit': 3,
    'tool_format_limit': 3,
    'tool_transform_limit': 3,
    // Update Control Defaults
    'min_version_android': '1.0.0',
    'min_build_android': 1,
    'latest_version_android': '1.0.16',
    'latest_build_android': 35,
    'min_version_ios': '1.0.0',
    'min_build_ios': 1,
    'latest_version_ios': '1.0.16',
    'latest_build_ios': 35,
    'update_title': 'New Update Available',
    'force_update_title': 'Critical Update Required',
    'update_message': 'A new version of Docxpress is available with new features and speed optimizations.',
    'force_update_message': 'Please update Docxpress to the latest version to continue using the app.',
    'store_url_android': 'https://play.google.com/store/apps/details?id=com.ranesh.docxpress',
    'store_url_ios': 'https://apps.apple.com/app/id6813131037',
  };

  Future<void> initialize() async {
    try {
      await _remoteConfig.setDefaults(_defaults);
      await _remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: const Duration(seconds: 10),
        minimumFetchInterval: kDebugMode
            ? const Duration(seconds: 10)
            : const Duration(hours: 1),
      ));
      await _remoteConfig.fetchAndActivate();
    } catch (e) {
      debugPrint('RemoteConfig init note: $e');
    }
  }

  int getDailyToolLimit(String toolKey) {
    try {
      final specificKey = 'tool_${toolKey}_limit';
      if (_remoteConfig.getAll().containsKey(specificKey)) {
        final val = _remoteConfig.getInt(specificKey);
        if (val > 0) return val;
      }
      return _remoteConfig.getInt('free_daily_tool_limit');
    } catch (_) {
      return _defaults['free_daily_tool_limit'] as int;
    }
  }

  bool isAccentChangeAllowedForFree() {
    try {
      return _remoteConfig.getBool('free_allowed_accent_change');
    } catch (_) {
      return false;
    }
  }

  bool isProUnlimited() {
    try {
      return _remoteConfig.getBool('pro_unlimited_tools');
    } catch (_) {
      return true;
    }
  }

  AppUpdateInfo checkUpdateStatus({
    int currentBuildNumber = 17,
    String currentVersion = '1.0.8',
  }) {
    try {
      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      final minBuildKey = isAndroid ? 'min_build_android' : 'min_build_ios';
      final latestBuildKey = isAndroid ? 'latest_build_android' : 'latest_build_ios';
      final minVersionKey = isAndroid ? 'min_version_android' : 'min_version_ios';
      final latestVersionKey = isAndroid ? 'latest_version_android' : 'latest_version_ios';
      final storeUrlKey = isAndroid ? 'store_url_android' : 'store_url_ios';

      final minBuild = _remoteConfig.getInt(minBuildKey);
      final latestBuild = _remoteConfig.getInt(latestBuildKey);
      final minVersion = _remoteConfig.getString(minVersionKey);
      final latestVersion = _remoteConfig.getString(latestVersionKey);
      final updateUrl = _remoteConfig.getString(storeUrlKey).isNotEmpty
          ? _remoteConfig.getString(storeUrlKey)
          : (isAndroid
              ? 'https://play.google.com/store/apps/details?id=com.ranesh.docxpress'
              : 'https://apps.apple.com/app/id6400000000');

      bool isForce = false;
      bool isSoft = false;

      if (minBuild > 0 && currentBuildNumber < minBuild) {
        isForce = true;
      } else if (minVersion.isNotEmpty && _compareSemver(currentVersion, minVersion) < 0) {
        isForce = true;
      }

      if (!isForce) {
        if (latestBuild > 0 && currentBuildNumber < latestBuild) {
          isSoft = true;
        } else if (latestVersion.isNotEmpty && _compareSemver(currentVersion, latestVersion) < 0) {
          isSoft = true;
        }
      }

      if (isForce) {
        return AppUpdateInfo(
          type: AppUpdateType.force,
          title: _remoteConfig.getString('force_update_title').isNotEmpty
              ? _remoteConfig.getString('force_update_title')
              : 'Critical Update Required',
          message: _remoteConfig.getString('force_update_message').isNotEmpty
              ? _remoteConfig.getString('force_update_message')
              : 'Please update Docxpress to the latest version to continue.',
          updateUrl: updateUrl,
        );
      } else if (isSoft) {
        return AppUpdateInfo(
          type: AppUpdateType.soft,
          title: _remoteConfig.getString('update_title').isNotEmpty
              ? _remoteConfig.getString('update_title')
              : 'New Update Available',
          message: _remoteConfig.getString('update_message').isNotEmpty
              ? _remoteConfig.getString('update_message')
              : 'A new version of Docxpress is available. Update now for new tools!',
          updateUrl: updateUrl,
        );
      }
    } catch (e) {
      debugPrint('Error checking update status: $e');
    }

    return const AppUpdateInfo(
      type: AppUpdateType.none,
      title: '',
      message: '',
      updateUrl: '',
    );
  }

  int _compareSemver(String v1, String v2) {
    try {
      final parts1 = v1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final parts2 = v2.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      final len = parts1.length > parts2.length ? parts1.length : parts2.length;
      for (int i = 0; i < len; i++) {
        final p1 = i < parts1.length ? parts1[i] : 0;
        final p2 = i < parts2.length ? parts2[i] : 0;
        if (p1 < p2) return -1;
        if (p1 > p2) return 1;
      }
    } catch (_) {}
    return 0;
  }
}

final remoteConfigServiceProvider = Provider<RemoteConfigService>((ref) {
  return RemoteConfigService();
});

