import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../providers/premium_provider.dart';
import 'analytics_service.dart';

/// Real Apple StoreKit & Google Play In-App Purchase Service
/// Resolves Apple Guideline 2.1(b) (App Completeness / StoreKit implementation)
class IAPService {
  IAPService._internal();
  static final IAPService instance = IAPService._internal();
  factory IAPService() => instance;

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  // Exact Product IDs configured in App Store Connect
  static const String weeklyPlanId = 'weekly';
  static const String annualPlanId = 'annual';
  static const String lifetimePlanId = 'lifetime';
  static const String elitePlanId = 'elite';

  static const Set<String> allProductIds = {
    weeklyPlanId,
    annualPlanId,
    lifetimePlanId,
    elitePlanId,
  };

  Map<String, ProductDetails> _products = {};
  Map<String, ProductDetails> get products => _products;

  bool _isAvailable = false;
  bool get isAvailable => _isAvailable;

  WidgetRef? _ref;

  /// Initialize StoreKit purchase stream and query product details
  Future<void> initialize(WidgetRef ref) async {
    _ref = ref;

    if (Platform.isIOS) {
      debugPrint('ℹ️ [IAP] iOS is 100% free; skipping StoreKit initialization');
      _isAvailable = false;
      return;
    }

    _isAvailable = await _iap.isAvailable();
    if (!_isAvailable) {
      debugPrint('⚠️ [IAP] StoreKit / In-App Purchase not available on this device');
      return;
    }

    _subscription?.cancel();
    _subscription = _iap.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () => _subscription?.cancel(),
      onError: (error) {
        debugPrint('⚠️ [IAP] Purchase stream error: $error');
      },
    );

    await queryProducts();
  }

  /// Query product details from Apple App Store
  Future<void> queryProducts() async {
    try {
      final response = await _iap.queryProductDetails(allProductIds);
      if (response.error != null) {
        debugPrint('⚠️ [IAP] Query products error: ${response.error}');
      }
      _products = {for (var p in response.productDetails) p.id: p};
      debugPrint('✅ [IAP] Loaded ${_products.length} products from App Store');
    } catch (e) {
      debugPrint('⚠️ [IAP] Failed to query product details: $e');
    }
  }

  /// Purchase a plan using official Apple StoreKit
  Future<bool> buyPlan({
    required String productId,
    required String internalPlanId,
    required int trialDays,
    required double priceValue,
    String? sourceFeature,
  }) async {
    if (!_isAvailable) {
      throw 'In-App Purchases are not available on this device. Please check your App Store settings.';
    }

    final productDetails = _products[productId];

    if (productDetails == null) {
      // Products might not be returned if not yet attached in App Store Connect
      // or if sandbox configuration is pending
      debugPrint('⚠️ [IAP] Product $productId not found in loaded store products');
      throw 'Product "$productId" is currently being reviewed by Apple or unavailable. Please try again later.';
    }

    final purchaseParam = PurchaseParam(productDetails: productDetails);

    AnalyticsService.instance.logBeginCheckout(
      planId: internalPlanId,
      priceValue: priceValue,
      sourceFeature: sourceFeature,
    );

    // Subscriptions & lifetime plans are non-consumable
    final success = await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    return success;
  }

  /// Restore purchases for returning users or re-installs
  Future<void> restorePurchases() async {
    if (!_isAvailable) {
      throw 'App Store is unavailable to restore purchases.';
    }
    await _iap.restorePurchases();
  }

  /// Handle updates from StoreKit payment queue
  Future<void> _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) async {
    for (final purchaseDetails in purchaseDetailsList) {
      switch (purchaseDetails.status) {
        case PurchaseStatus.pending:
          debugPrint('⏳ [IAP] Purchase pending for ${purchaseDetails.productID}');
          break;

        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          debugPrint('🎉 [IAP] Purchase successful: ${purchaseDetails.productID}');
          await _verifyAndDeliverProduct(purchaseDetails);
          break;

        case PurchaseStatus.error:
          debugPrint('❌ [IAP] Purchase error: ${purchaseDetails.error}');
          break;

        case PurchaseStatus.canceled:
          debugPrint('ℹ️ [IAP] Purchase canceled by user');
          break;
      }

      if (purchaseDetails.pendingCompletePurchase) {
        await _iap.completePurchase(purchaseDetails);
      }
    }
  }

  /// Unlock Pro only when StoreKit confirms valid payment/restoration
  Future<void> _verifyAndDeliverProduct(PurchaseDetails purchaseDetails) async {
    final productId = purchaseDetails.productID;
    String planId = 'annual';
    int trialDays = 0;

    if (productId == weeklyPlanId) {
      planId = 'weekly';
      trialDays = 5;
    } else if (productId == annualPlanId) {
      planId = 'annual';
      trialDays = 7;
    } else if (productId == lifetimePlanId) {
      planId = 'lifetime';
      trialDays = 0;
    } else if (productId == elitePlanId) {
      planId = 'elite';
      trialDays = 0;
    }

    if (_ref != null) {
      await _ref!.read(premiumProvider.notifier).startSubscription(
            planId: planId,
            trialDays: trialDays,
          );
      debugPrint('👑 [IAP] Docxpress PRO activated for plan: $planId');
    }

    AnalyticsService.instance.logPurchaseOrTrial(
      planId: planId,
      priceValue: 0.0,
      trialDays: trialDays,
    );
  }

  void dispose() {
    _subscription?.cancel();
  }
}

final iapServiceProvider = Provider<IAPService>((ref) {
  return IAPService.instance;
});
