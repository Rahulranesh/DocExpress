import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Centralized Analytics & Campaign Event Tracking Service for Docxpress.
///
/// Tracks standard GA4 / Google Ads / Meta campaign events (app_open,
/// tutorial_begin, tutorial_complete, view_promotion, select_promotion,
/// begin_checkout, start_trial, purchase, ad_impression) as well as custom
/// product engagement events for funnel optimization and ROAS bidding.
class AnalyticsService {
  AnalyticsService._internal();
  static final AnalyticsService instance = AnalyticsService._internal();
  factory AnalyticsService() => instance;

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Navigator observer for GoRouter to automatically track screen_view events
  FirebaseAnalyticsObserver get observer => FirebaseAnalyticsObserver(
        analytics: _analytics,
        nameExtractor: (settings) => settings.name ?? 'unknown_screen',
      );

  /// Initialize analytics collection and log initial app_open
  Future<void> initialize() async {
    try {
      await _analytics.setAnalyticsCollectionEnabled(true);
      await logAppOpen();
      debugPrint('📊 [ANALYTICS] AnalyticsService initialized');
    } catch (e) {
      debugPrint('⚠️ [ANALYTICS] Init failed: $e');
    }
  }

  // ── 1. Acquisition & Onboarding Funnel Events ─────────────────────────────

  Future<void> logAppOpen() async {
    await _safeLog(() => _analytics.logAppOpen());
  }

  Future<void> logTutorialBegin() async {
    await _safeLog(() => _analytics.logTutorialBegin());
  }

  Future<void> logTutorialSlide(int slideIndex, String slideTitle) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'onboarding_slide_view',
          parameters: {
            'slide_index': slideIndex,
            'slide_title': slideTitle,
          },
        ));
  }

  Future<void> logTutorialSkip(int fromSlideIndex) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'onboarding_skipped',
          parameters: {
            'from_slide_index': fromSlideIndex,
          },
        ));
  }

  Future<void> logTutorialComplete({String? userName}) async {
    await _safeLog(() async {
      await _analytics.logTutorialComplete();
      await _analytics.logEvent(
        name: 'onboarding_completed',
        parameters: {
          'has_custom_name': (userName != null && userName.isNotEmpty) ? 1 : 0,
        },
      );
    });
  }

  // ── 2. Core Feature & Tool Engagement Events ──────────────────────────────

  Future<void> logBannerClicked(String bannerTag) async {
    await _safeLog(() => _analytics.logSelectPromotion(
          promotionId: 'home_banner_${bannerTag.toLowerCase()}',
          promotionName: bannerTag,
          creativeName: 'home_3d_metric_banner',
        ));
  }

  Future<void> logCampaignOfferClicked(String placement) async {
    await _safeLog(() => _analytics.logSelectPromotion(
          promotionId: 'campaign_free_trial_offer',
          promotionName: '7-Day Free PRO Trial Offer',
          locationId: placement,
        ));
  }

  Future<void> logToolOpened(String toolKey) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'tool_opened',
          parameters: {
            'tool_key': toolKey,
          },
        ));
  }

  Future<void> logToolUsed({
    required String toolKey,
    required bool isPro,
    required int remainingFreeToday,
  }) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'tool_used',
          parameters: {
            'tool_key': toolKey,
            'is_pro_user': isPro ? 1 : 0,
            'remaining_free_quota': remainingFreeToday,
          },
        ));
  }

  Future<void> logToolCompleted({
    required String toolKey,
    String? outputFormat,
    int? bytesSaved,
  }) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'tool_completed',
          parameters: {
            'tool_key': toolKey,
            if (outputFormat != null) 'output_format': outputFormat,
            if (bytesSaved != null) 'bytes_saved': bytesSaved,
          },
        ));
  }

  Future<void> logDocumentScanned({int pageCount = 1}) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'document_scanned',
          parameters: {
            'page_count': pageCount,
          },
        ));
  }

  Future<void> logFileImported({
    required String fileExtension,
    required int fileSizeBytes,
  }) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'file_imported',
          parameters: {
            'file_extension': fileExtension.toLowerCase(),
            'file_size_kb': (fileSizeBytes / 1024).round(),
          },
        ));
  }

  Future<void> logFileShared(String fileExtension) async {
    await _safeLog(() => _analytics.logShare(
          contentType: fileExtension.toLowerCase(),
          itemId: 'document_file',
          method: 'native_share_sheet',
        ));
  }

  Future<void> logSearch(String searchTerm) async {
    if (searchTerm.trim().length < 2) return;
    await _safeLog(() => _analytics.logSearch(searchTerm: searchTerm.trim()));
  }

  // ── 3. Monetization, Paywall & Campaign Conversion Events ─────────────────

  Future<void> logPaywallViewed({String? sourceFeature}) async {
    final source = sourceFeature ?? 'direct_pro_badge';
    await _safeLog(() async {
      await _analytics.logViewPromotion(
        promotionId: 'docxpress_pro_paywall',
        promotionName: 'Docxpress PRO Paywall',
        locationId: source,
      );
      await _analytics.logEvent(
        name: 'paywall_viewed',
        parameters: {
          'trigger_source': source,
        },
      );
    });
  }

  Future<void> logDailyLimitReached(String toolKey) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'free_limit_reached',
          parameters: {
            'tool_key': toolKey,
          },
        ));
  }

  Future<void> logPlanSelected({
    required String planId,
    required String priceLabel,
    required int trialDays,
  }) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'paywall_plan_selected',
          parameters: {
            'plan_id': planId,
            'price_label': priceLabel,
            'trial_days': trialDays,
          },
        ));
  }

  Future<void> logBeginCheckout({
    required String planId,
    required double priceValue,
    String currency = 'INR',
    String? sourceFeature,
  }) async {
    await _safeLog(() => _analytics.logBeginCheckout(
          value: priceValue,
          currency: currency,
          items: [
            AnalyticsEventItem(
              itemId: 'docxpress_pro_$planId',
              itemName: 'Docxpress PRO ($planId)',
              itemCategory: 'subscription',
              price: priceValue,
              quantity: 1,
            ),
          ],
          parameters: {
            if (sourceFeature != null) 'source_feature': sourceFeature,
          },
        ));
  }

  Future<void> logPurchaseOrTrial({
    required String planId,
    required double priceValue,
    required int trialDays,
    String currency = 'INR',
    String? sourceFeature,
  }) async {
    await _safeLog(() async {
      final isTrial = trialDays > 0;
      if (isTrial) {
        await _analytics.logEvent(
          name: 'start_trial',
          parameters: {
            'plan_id': planId,
            'trial_days': trialDays,
            'value': priceValue,
            'currency': currency,
            if (sourceFeature != null) 'source_feature': sourceFeature,
          },
        );
      }
      await _analytics.logPurchase(
        value: priceValue,
        currency: currency,
        transactionId: 'tx_${planId}_${DateTime.now().millisecondsSinceEpoch}',
        items: [
          AnalyticsEventItem(
            itemId: 'docxpress_pro_$planId',
            itemName: 'Docxpress PRO ($planId)',
            itemCategory: isTrial ? 'trial_subscription' : 'lifetime_unlock',
            price: priceValue,
            quantity: 1,
          ),
        ],
      );
      await setUserProStatus(true, planId: planId);
    });
  }

  Future<void> logRestorePurchase(String planId) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'restore_purchase_clicked',
          parameters: {
            'selected_plan_id': planId,
          },
        ));
  }

  Future<void> logAdImpression({required String adFormat}) async {
    await _safeLog(() => _analytics.logEvent(
          name: 'ad_impression_shown',
          parameters: {
            'ad_format': adFormat,
          },
        ));
  }

  // ── 4. User Properties for Audience Segmentation ──────────────────────────

  Future<void> setUserProStatus(bool isPro, {String? planId}) async {
    await _safeLog(() async {
      await _analytics.setUserProperty(
        name: 'user_tier',
        value: isPro ? 'pro' : 'free',
      );
      if (planId != null) {
        await _analytics.setUserProperty(
          name: 'subscription_plan',
          value: planId,
        );
      }
    });
  }

  Future<void> _safeLog(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      debugPrint('⚠️ [ANALYTICS] Event log error: $e');
    }
  }
}

final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  return AnalyticsService.instance;
});
