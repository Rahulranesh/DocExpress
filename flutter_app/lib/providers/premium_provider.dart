import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/analytics_service.dart';
import '../services/remote_config_service.dart';
import '../widgets/pro_paywall_modal.dart';

class PremiumState {
  final bool isPro;
  final Map<String, int> usageMap;
  final String lastResetDate;

  const PremiumState({
    required this.isPro,
    required this.usageMap,
    required this.lastResetDate,
  });

  PremiumState copyWith({
    bool? isPro,
    Map<String, int>? usageMap,
    String? lastResetDate,
  }) {
    return PremiumState(
      isPro: isPro ?? this.isPro,
      usageMap: usageMap ?? this.usageMap,
      lastResetDate: lastResetDate ?? this.lastResetDate,
    );
  }
}

class PremiumNotifier extends StateNotifier<PremiumState> {
  final Ref _ref;

  PremiumNotifier(this._ref)
      : super(PremiumState(
          isPro: Platform.isIOS,
          usageMap: const {},
          lastResetDate: '',
        )) {
    _init();
  }

  static const String _isProKey = 'docxpress_is_pro';
  static const String _usagePrefix = 'docxpress_usage_';
  static const String _resetDateKey = 'docxpress_last_reset_date';

  String _getTodayString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _init() async {
    final today = _getTodayString();

    // iOS is 100% free with all PRO capabilities permanently unlocked
    if (Platform.isIOS) {
      state = PremiumState(
        isPro: true,
        usageMap: const {},
        lastResetDate: today,
      );
      AnalyticsService.instance.setUserProStatus(true);
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final isPro = prefs.getBool(_isProKey) ?? false;
    final savedDate = prefs.getString(_resetDateKey) ?? '';

    final map = <String, int>{};

    if (savedDate != today) {
      // New day, reset all tool counts
      await prefs.setString(_resetDateKey, today);
      for (final key in prefs.getKeys()) {
        if (key.startsWith(_usagePrefix)) {
          await prefs.remove(key);
        }
      }
    } else {
      for (final key in prefs.getKeys()) {
        if (key.startsWith(_usagePrefix)) {
          final toolKey = key.replaceFirst(_usagePrefix, '');
          map[toolKey] = prefs.getInt(key) ?? 0;
        }
      }
    }

    state = PremiumState(
      isPro: isPro,
      usageMap: map,
      lastResetDate: today,
    );
    AnalyticsService.instance.setUserProStatus(isPro);
  }

  bool canUseTool(String toolKey) {
    if (Platform.isIOS || state.isPro) return true;
    final remoteConfig = _ref.read(remoteConfigServiceProvider);
    final limit = remoteConfig.getDailyToolLimit(toolKey);
    final current = state.usageMap[toolKey] ?? 0;
    return current < limit;
  }

  int getRemainingUsages(String toolKey) {
    if (Platform.isIOS || state.isPro) return 999;
    final remoteConfig = _ref.read(remoteConfigServiceProvider);
    final limit = remoteConfig.getDailyToolLimit(toolKey);
    final current = state.usageMap[toolKey] ?? 0;
    final remain = limit - current;
    return remain > 0 ? remain : 0;
  }

  int getDailyLimit(String toolKey) {
    if (Platform.isIOS || state.isPro) return 999;
    final remoteConfig = _ref.read(remoteConfigServiceProvider);
    return remoteConfig.getDailyToolLimit(toolKey);
  }

  Future<void> recordToolUsage(String toolKey) async {
    if (Platform.isIOS || state.isPro) return;
    final prefs = await SharedPreferences.getInstance();
    final current = state.usageMap[toolKey] ?? 0;
    final updated = current + 1;
    final newMap = Map<String, int>.from(state.usageMap);
    newMap[toolKey] = updated;

    await prefs.setInt('$_usagePrefix$toolKey', updated);
    state = state.copyWith(usageMap: newMap);
  }

  bool canChangeAccentColor() {
    if (Platform.isIOS) return true;
    return state.isPro;
  }

  Future<void> toggleProMode() async {
    if (Platform.isIOS) return;
    final prefs = await SharedPreferences.getInstance();
    final newPro = !state.isPro;
    await prefs.setBool(_isProKey, newPro);
    state = state.copyWith(isPro: newPro);
  }

  Future<void> startSubscription({
    required String planId,
    required int trialDays,
  }) async {
    if (Platform.isIOS) return;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();

    await prefs.setBool(_isProKey, true);
    await prefs.setString('docxpress_plan_id', planId);
    await prefs.setInt('docxpress_trial_days', trialDays);
    await prefs.setString('docxpress_trial_start', now.toIso8601String());

    state = state.copyWith(isPro: true);
  }

  Future<void> setProMode(bool isPro) async {
    if (Platform.isIOS) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isProKey, isPro);
    state = state.copyWith(isPro: isPro);
  }
}

final premiumProvider =
    StateNotifierProvider<PremiumNotifier, PremiumState>((ref) {
  return PremiumNotifier(ref);
});

extension PremiumContextExtension on BuildContext {
  bool checkAndEnforceUsage(WidgetRef ref, String toolKey, {required VoidCallback onSuccess}) {
    if (Platform.isIOS) {
      onSuccess();
      return true;
    }
    final notifier = ref.read(premiumProvider.notifier);
    final isPro = ref.read(premiumProvider).isPro;
    if (!notifier.canUseTool(toolKey)) {
      AnalyticsService.instance.logDailyLimitReached(toolKey);
      showUpgradePaywallSheet(this, toolKey: toolKey);
      return false;
    }
    notifier.recordToolUsage(toolKey);
    final remaining = notifier.getRemainingUsages(toolKey);
    AnalyticsService.instance.logToolUsed(
      toolKey: toolKey,
      isPro: isPro,
      remainingFreeToday: remaining,
    );
    onSuccess();
    return true;
  }
}

void showUpgradePaywallSheet(BuildContext context, {String? toolKey}) {
  if (Platform.isIOS) return;
  DocExpressProPaywallModal.show(context, featureTag: toolKey);
}
