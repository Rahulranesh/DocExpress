import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/localization/app_translations.dart';
import '../core/theme/app_theme.dart';
import '../services/analytics_service.dart';
import '../services/iap_service.dart';

class DocExpressProPaywallModal extends ConsumerStatefulWidget {
  final String? featureTag;

  const DocExpressProPaywallModal({super.key, this.featureTag});

  static Future<void> show(BuildContext context, {String? featureTag}) {
    if (Platform.isIOS) {
      // iOS is 100% free with all PRO capabilities permanently unlocked
      return Future.value();
    }
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true, // Covers bottom navigation bar completely
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DocExpressProPaywallModal(featureTag: featureTag),
    );
  }

  @override
  ConsumerState<DocExpressProPaywallModal> createState() =>
      _DocExpressProPaywallModalState();
}

class _DocExpressProPaywallModalState
    extends ConsumerState<DocExpressProPaywallModal> {
  int _selectedPlanIndex = 1; // Default to Annual (BEST VALUE)

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logPaywallViewed(sourceFeature: widget.featureTag);
    // Initialize real Apple StoreKit
    IAPService.instance.initialize(ref);
  }

  List<Map<String, dynamic>> get _plans {
    final isIOS = Platform.isIOS;
    return [
      {
        'id': 'weekly',
        'productId': IAPService.weeklyPlanId,
        'title': 'Weekly',
        'badge': '5 days free',
        'badgeColor': const Color(0xFFE0EDFF),
        'badgeTextColor': const Color(0xFF2563EB),
        'duration': '1 Week',
        'subtitle': '5 days free • Auto-renews weekly',
        'price': isIOS ? '₹49.00' : '₹35.00',
        'numericPrice': isIOS ? 49.0 : 35.0,
        'originalPrice': null,
        'trialDays': 5,
        'isSubscription': true,
      },
      {
        'id': 'annual',
        'productId': IAPService.annualPlanId,
        'title': 'Annual',
        'badge': 'BEST VALUE • SAVE 50%',
        'badgeColor': const Color(0xFFF59E0B),
        'badgeTextColor': Colors.white,
        'duration': '1 Year',
        'subtitle': isIOS ? '7 days free • ₹16.50/mo (Auto-renews yearly)' : '7 days free • ₹12.50/mo',
        'price': isIOS ? '₹199.00' : '₹150.00',
        'numericPrice': isIOS ? 199.0 : 150.0,
        'originalPrice': isIOS ? '₹399.00' : '₹300.00',
        'trialDays': 7,
        'isSubscription': true,
      },
      {
        'id': 'lifetime',
        'productId': IAPService.lifetimePlanId,
        'title': 'Lifetime',
        'badge': 'SAVE 50%',
        'badgeColor': const Color(0xFF10B981),
        'badgeTextColor': Colors.white,
        'duration': 'One-Time',
        'subtitle': 'One-time payment • Pay once, own forever',
        'price': isIOS ? '₹599.00' : '₹500.00',
        'numericPrice': isIOS ? 599.0 : 500.0,
        'originalPrice': isIOS ? '₹1,199.00' : '₹1,000.00',
        'trialDays': 0,
        'isSubscription': false,
      },
      {
        'id': 'elite',
        'productId': IAPService.elitePlanId,
        'title': 'Elite Lifetime Plan',
        'badge': null,
        'badgeColor': null,
        'badgeTextColor': null,
        'duration': 'One-Time',
        'subtitle': 'One-time • All future AI & Pro features',
        'price': isIOS ? '₹799.00' : '₹650.00',
        'numericPrice': isIOS ? 799.0 : 650.0,
        'originalPrice': isIOS ? '₹1,599.00' : '₹1,300.00',
        'trialDays': 0,
        'isSubscription': false,
      },
    ];
  }

  Future<void> _processPayment(Map<String, dynamic> selectedPlan, {bool isRestore = false}) async {
    final planId = selectedPlan['id'] as String;
    final productId = selectedPlan['productId'] as String;
    final trialDays = selectedPlan['trialDays'] as int;
    final numericPrice = (selectedPlan['numericPrice'] as num?)?.toDouble() ?? 199.0;

    if (isRestore) {
      AnalyticsService.instance.logRestorePurchase(planId);
      try {
        await IAPService.instance.restorePurchases();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checking Apple App Store for active purchases...'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        _showErrorDialog('Restore Purchase', e.toString());
      }
      return;
    }

    // Real Apple StoreKit Purchase Flow
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(kRadius),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    ref.tr('paywall_processing_payment'),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Contacting Apple StoreKit...',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      );

      // Trigger StoreKit payment request
      await IAPService.instance.buyPlan(
        productId: productId,
        internalPlanId: planId,
        trialDays: trialDays,
        priceValue: numericPrice,
        sourceFeature: widget.featureTag,
      );

      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // Close loader dialog
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context, rootNavigator: true).pop(); // Close loader dialog
      _showErrorDialog('App Store Purchase', e.toString());
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _launchLegalUrl(String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('Error launching url: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final mediaQuery = MediaQuery.of(context);

    final cardBg = isDark ? const Color(0xFF181C26) : Colors.white;
    final surfaceBg = isDark ? const Color(0xFF10131B) : const Color(0xFFF8F9FC);
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;
    final borderColor = isDark ? const Color(0xFF272C3A) : const Color(0xFFE5E7EB);

    final selectedPlan = _plans[_selectedPlanIndex];
    final bool hasTrial = (selectedPlan['trialDays'] as int) > 0;
    final String ctaText = hasTrial
        ? 'Start ${selectedPlan['trialDays']}-Day Free Trial'
        : 'Unlock Lifetime PRO (${selectedPlan['price']})';

    final primaryColor = theme.primaryColor;

    return Container(
      constraints: BoxConstraints(
        maxHeight: mediaQuery.size.height * 0.92,
      ),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // Drag Handle Bar
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF333A4A) : const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Top Left Close X Button & Centered Title Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF222734) : const Color(0xFFE5E7EB),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        color: inkColor,
                        size: 18,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      ref.tr('paywall_title'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: inkColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                ],
              ),
            ),

            // Scrollable Content Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Safe Payment Guarantee Banner
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(kRadius),
                        border: Border.all(
                          color: primaryColor.withOpacity(0.25),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.shield_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ref.tr('paywall_safe_payment'),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: primaryColor,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ref.tr('paywall_safe_payment_sub'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: ink2Color,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Subscription Plans Container
                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(kRadius),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        children: List.generate(_plans.length, (index) {
                          final plan = _plans[index];
                          final isSelected = _selectedPlanIndex == index;
                          final isLast = index == _plans.length - 1;

                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedPlanIndex = index;
                              });
                              AnalyticsService.instance.logPlanSelected(
                                planId: plan['id'] as String,
                                priceLabel: plan['price'] as String,
                                trialDays: plan['trialDays'] as int,
                              );
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor.withOpacity(0.08)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.vertical(
                                  top: index == 0
                                      ? const Radius.circular(kRadius)
                                      : Radius.zero,
                                  bottom: isLast
                                      ? const Radius.circular(kRadius)
                                      : Radius.zero,
                                ),
                                border: isSelected
                                    ? Border.all(
                                        color: primaryColor,
                                        width: 1.8,
                                      )
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  // Radio Circle
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryColor
                                            : (isDark
                                                ? Colors.white38
                                                : Colors.black38),
                                        width: isSelected ? 6.5 : 1.8,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Plan Title & Subtitle
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Text(
                                              plan['title'],
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                                color: inkColor,
                                              ),
                                            ),
                                            if (plan['badge'] != null) ...[
                                              const SizedBox(width: 8),
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 7,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: plan['badgeColor'],
                                                  borderRadius:
                                                      BorderRadius.circular(kRadius),
                                                ),
                                                child: Text(
                                                  plan['badge'],
                                                  style: TextStyle(
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                    color:
                                                        plan['badgeTextColor'],
                                                    letterSpacing: 0.2,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          plan['subtitle'],
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: ink2Color,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Price
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (plan['originalPrice'] != null)
                                        Text(
                                          plan['originalPrice'],
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey,
                                            decoration:
                                                TextDecoration.lineThrough,
                                          ),
                                        ),
                                      Text(
                                        plan['price'],
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: inkColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Restore Purchase Link & Social Proof Trust Pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 15),
                            const SizedBox(width: 4),
                            Text(
                              '4.9★ Rated • Cancel in 1-Tap',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: ink2Color,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () async {
                            await _processPayment(selectedPlan, isRestore: true);
                          },
                          child: Text(
                            ref.tr('paywall_restore'),
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: primaryColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // 3. Feature List Header & Card
                    Text(
                      ref.tr('paywall_unlock_header'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: ink2Color,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),

                    Container(
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(kRadius),
                        border: Border.all(color: borderColor, width: 1),
                      ),
                      child: Column(
                        children: [
                          _buildFeatureRow(
                            icon: Icons.all_inclusive_rounded,
                            iconBg: const Color(0xFF2563EB), // Blue
                            title: ref.tr('paywall_feat_conversions'),
                            subtitle: ref.tr('paywall_feat_conversions_sub'),
                            inkColor: inkColor,
                            ink2Color: ink2Color,
                            showBorder: true,
                            borderColor: borderColor,
                          ),
                          _buildFeatureRow(
                            icon: Icons.compress_rounded,
                            iconBg: const Color(0xFF059669), // Emerald Green
                            title: ref.tr('paywall_feat_compression'),
                            subtitle: ref.tr('paywall_feat_compression_sub'),
                            inkColor: inkColor,
                            ink2Color: ink2Color,
                            showBorder: true,
                            borderColor: borderColor,
                          ),
                          _buildFeatureRow(
                            icon: Icons.palette_rounded,
                            iconBg: const Color(0xFF7C3AED), // Vibrant Violet
                            title: ref.tr('paywall_feat_accents'),
                            subtitle: ref.tr('paywall_feat_accents_sub'),
                            inkColor: inkColor,
                            ink2Color: ink2Color,
                            showBorder: true,
                            borderColor: borderColor,
                          ),
                          _buildFeatureRow(
                            icon: Icons.document_scanner_rounded,
                            iconBg: const Color(0xFFD97706), // Amber Orange
                            title: ref.tr('paywall_feat_ocr'),
                            subtitle: ref.tr('paywall_feat_ocr_sub'),
                            inkColor: inkColor,
                            ink2Color: ink2Color,
                            showBorder: true,
                            borderColor: borderColor,
                          ),
                          _buildFeatureRow(
                            icon: Icons.bolt_rounded,
                            iconBg: const Color(0xFFDC2626), // Crimson Red
                            title: ref.tr('paywall_feat_speed'),
                            subtitle: ref.tr('paywall_feat_speed_sub'),
                            inkColor: inkColor,
                            ink2Color: ink2Color,
                            showBorder: false,
                            borderColor: borderColor,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Guideline 3.1.2(c) Auto-Renewable Subscription Disclosures
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141722) : const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? const Color(0xFF242A38) : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.info_outline_rounded, size: 14, color: ink2Color),
                              const SizedBox(width: 6),
                              Text(
                                'Subscription Terms & Auto-Renewal',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: inkColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '• Weekly: ₹49/week after 5-day free trial. Auto-renews weekly.\n'
                            '• Annual: ₹199/year after 7-day free trial. Auto-renews yearly.\n'
                            '• Lifetime / Elite: One-time payment, lifetime access.\n\n'
                            'Payment is charged to your Apple ID account at confirmation of purchase. '
                            'Subscriptions automatically renew unless canceled at least 24 hours before the end of the current period. '
                            'You can manage or cancel your subscription anytime in your App Store Account Settings.',
                            style: TextStyle(
                              fontSize: 10,
                              color: ink2Color,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // Sticky Bottom Payment CTA Bar with Required Legal Links
            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 14),
              decoration: BoxDecoration(
                color: cardBg,
                border: Border(
                  top: BorderSide(color: borderColor, width: 1),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(kRadius),
                        ),
                        elevation: 0,
                      ),
                      onPressed: () => _processPayment(selectedPlan),
                      child: Text(
                        ctaText,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Guideline 3.1.2(c) Functional Links: EULA, Privacy Policy, Restore
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () => _launchLegalUrl('https://www.apple.com/legal/internet-services/itunes/dev/stdeula/'),
                        child: Text(
                          'Terms of Use (EULA)',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text('•', style: TextStyle(color: ink2Color, fontSize: 11)),
                      ),
                      GestureDetector(
                        onTap: () => _launchLegalUrl('https://docxpress-4ca3f.web.app/privacy-policy'),
                        child: Text(
                          'Privacy Policy',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: primaryColor,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text('•', style: TextStyle(color: ink2Color, fontSize: 11)),
                      ),
                      GestureDetector(
                        onTap: () => _processPayment(selectedPlan, isRestore: true),
                        child: Text(
                          'Restore',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: ink2Color,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow({
    required IconData icon,
    required Color iconBg,
    required String title,
    required String subtitle,
    required Color inkColor,
    required Color ink2Color,
    required bool showBorder,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: showBorder
            ? Border(bottom: BorderSide(color: borderColor, width: 0.8))
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: inkColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: ink2Color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
