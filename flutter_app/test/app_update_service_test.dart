import 'package:flutter_test/flutter_test.dart';
import 'package:docxpress/services/app_update_service.dart';

void main() {
  group('AppUpdateService Semantic Version Comparison Tests', () {
    final service = AppUpdateService.instance;

    test('isNewerVersion correctly identifies newer versions', () {
      expect(service.isNewerVersion('1.0.13', '1.0.12'), isTrue);
      expect(service.isNewerVersion('1.1.0', '1.0.12'), isTrue);
      expect(service.isNewerVersion('2.0.0', '1.9.9'), isTrue);
      expect(service.isNewerVersion('1.0.12.1', '1.0.12'), isTrue);
    });

    test('isNewerVersion returns false for equal or older versions', () {
      expect(service.isNewerVersion('1.0.12', '1.0.12'), isFalse);
      expect(service.isNewerVersion('1.0.11', '1.0.12'), isFalse);
      expect(service.isNewerVersion('1.0.9', '1.0.10'), isFalse);
      expect(service.isNewerVersion('0.9.9', '1.0.0'), isFalse);
    });

    test('isNewerVersion handles messy versions and build metadata cleanly', () {
      expect(service.isNewerVersion('v1.0.13+32', '1.0.12+31'), isTrue);
      expect(service.isNewerVersion('1.0.12+35', '1.0.12+31'), isFalse);
      expect(service.isNewerVersion('invalid', '1.0.12'), isFalse);
      expect(service.isNewerVersion('', ''), isFalse);
    });
  });

  group('Release Highlights Feature Count', () {
    test('Returns rich curated features for What\'s New', () {
      final features = AppUpdateService.instance.getReleaseFeatures('1.0.12');
      expect(features.isNotEmpty, isTrue);
      expect(features.length, greaterThanOrEqualTo(4));
    });
  });
}
