import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/router/app_router.dart';
import 'firebase_options.dart';
import 'providers/theme_provider.dart';
import 'services/offline_service_manager.dart';
import 'services/admob_service.dart';
import 'services/ad_counter_service.dart';
import 'services/analytics_service.dart';
import 'services/remote_config_service.dart';
import 'services/server_wakeup_service.dart';
import 'services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Analytics & Campaign Event Tracking
  unawaited(
    AnalyticsService.instance.initialize().catchError((error, stackTrace) {
      debugPrint('⚠️ [STARTUP] Analytics init failed: $error');
    }),
  );

  // Initialize Remote Config
  unawaited(
    RemoteConfigService().initialize().catchError((error, stackTrace) {
      debugPrint('⚠️ [STARTUP] Remote Config init failed: $error');
    }),
  );

  // Initialize Hive for local storage
  await Hive.initFlutter();
  await Hive.openBox('settings');

  // Initialize AdMob in background
  unawaited(
    AdMobService.initialize().catchError((error, stackTrace) {
      debugPrint('⚠️ [STARTUP] AdMob service init failed: $error');
    }),
  );

  // Initialize Ad Counter Service
  await AdCounterService().initialize();

  // Initialize Notification Service
  unawaited(
    NotificationService().initialize().catchError((error, stackTrace) {
      debugPrint('⚠️ [STARTUP] Notification service init failed: $error');
    }),
  );

  // Wake up backend servers in background (don't wait)
  // This ensures servers are ready when user tries to login
  unawaited(
    ServerWakeupService().wakeUpServers().catchError((error, stackTrace) {
      debugPrint('⚠️ [STARTUP] Server wake-up failed: $error');
    }),
  );

  // Initialize offline services in background to avoid blocking first frame
  unawaited(
    offlineServices.init().catchError((error, stackTrace) {
      debugPrint('⚠️ [STARTUP] Offline services init failed: $error');
    }),
  );

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style - transparent for edge-to-edge experience
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    const ProviderScope(
      child: DocXpressApp(),
    ),
  );
}

class DocXpressApp extends ConsumerWidget {
  const DocXpressApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(routerProvider);
    final lightTheme = ref.watch(lightThemeProvider);
    final darkTheme = ref.watch(darkThemeProvider);

    return MaterialApp.router(
      title: 'Docxpress',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: lightTheme,
      darkTheme: darkTheme,
      routerConfig: router,
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.noScaling,
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
