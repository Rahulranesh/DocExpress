import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:hive_flutter/hive_flutter.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../services/remote_config_service.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/update_dialog.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeApp();
    });
  }

  Future<void> _initializeApp() async {
    // 1. Short visual delay (200ms) for snappy splash animation
    await Future.delayed(const Duration(milliseconds: 200));

    if (!mounted) return;

    // 2. Read onboarding status instantly from Hive
    bool onboardingCompleted = false;
    try {
      final box = Hive.isBoxOpen('settings')
          ? Hive.box('settings')
          : await Hive.openBox('settings');
      onboardingCompleted = box.get('onboarding_completed', defaultValue: false);
    } catch (e) {
      debugPrint('Error reading onboarding status: $e');
    }

    if (!mounted) return;

    // 3. Navigate instantly to Onboarding or Home
    if (!onboardingCompleted) {
      context.go(AppRoutes.onboarding);
    } else {
      context.go(AppRoutes.home);
    }

    // 4. Check Remote Config updates in background (non-blocking)
    final remoteConfig = ref.read(remoteConfigServiceProvider);
    final updateInfo = remoteConfig.checkUpdateStatus(
      currentBuildNumber: 26,
      currentVersion: '1.0.9',
    );

    if (updateInfo.type == AppUpdateType.force || updateInfo.type == AppUpdateType.soft) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          UpdateDialog.showIfNeeded(context, updateInfo);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Watch palette for reactive color updates
    ref.watch(colorPaletteProvider);

    return Scaffold(
      backgroundColor:
          isDark ? Tone.darkCanvas : Tone.canvas,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              theme.colorScheme.primary.withOpacity(0.12),
              isDark ? Tone.darkCanvas : Tone.canvas,
            ],
          ),
        ),
        child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(flex: 3),

            // Logo — four-quadrant icon, no card wrapper
            const AppLogoIcon(size: 64)
                .animate()
                .scale(
                  begin: const Offset(0.6, 0.6),
                  duration: 600.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),

            const SizedBox(height: 28),

            // App name
            Text(
              'Docxpress',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
                color: isDark
                    ? AppTheme.darkTextPrimary
                    : AppTheme.lightTextPrimary,
              ),
            )
                .animate()
                .fadeIn(delay: 250.ms, duration: 400.ms)
                .slideY(begin: 0.15, duration: 400.ms),

            const SizedBox(height: 10),

            // Tagline
            Text(
              'Scan · Convert · Compress',
              style: theme.textTheme.bodySmall?.copyWith(
                color: isDark
                    ? AppTheme.darkTextSecondary
                    : AppTheme.lightTextSecondary,
                letterSpacing: 1.2,
              ),
            ).animate().fadeIn(delay: 450.ms, duration: 400.ms),

            const Spacer(flex: 3),

            // Progress bar
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                )
                    .animate(onPlay: (c) => c.repeat(reverse: true))
                    .fadeIn(
                      delay: Duration(milliseconds: i * 150),
                      duration: 500.ms,
                    )
                    .scaleXY(begin: 0.5, end: 1.0, duration: 500.ms),
              ),
            ),

            const SizedBox(height: 32),

            Text(
              'v1.0.0',
              style: theme.textTheme.labelSmall?.copyWith(
                color: isDark ? AppTheme.darkTextHint : AppTheme.lightTextHint,
              ),
            ).animate().fadeIn(delay: 800.ms, duration: 400.ms),

            const SizedBox(height: 24),
          ],
        ),
      ),
      ),
    );
  }
}
