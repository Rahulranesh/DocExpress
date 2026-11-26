import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../core/theme/app_theme.dart';
import '../providers/premium_provider.dart';
import '../services/admob_service.dart';

/// Beautiful, non-intrusive Native Ad Card that seamlessly blends
/// into the Docxpress list and feed design.
///
/// Automatically bypassed for PRO users and iOS devices.
class NativeAdCard extends ConsumerStatefulWidget {
  const NativeAdCard({super.key});

  @override
  ConsumerState<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends ConsumerState<NativeAdCard> {
  NativeAd? _nativeAd;
  bool _isAdLoaded = false;
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    _loadNativeAd();
  }

  void _loadNativeAd() {
    // Only show ads on Android for non-PRO users
    if (Platform.isIOS) return;

    _nativeAd = NativeAd(
      adUnitId: AdMobService.nativeAdUnitId,
      factoryId: 'listTile',
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (ad) {
          if (mounted) {
            setState(() {
              _isAdLoaded = true;
            });
          }
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('⚠️ [NativeAdCard] Failed to load native ad: $error');
          ad.dispose();
          if (mounted) {
            setState(() {
              _hasFailed = true;
            });
          }
        },
      ),
    );

    _nativeAd?.load();
  }

  @override
  void dispose() {
    _nativeAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPro = ref.watch(premiumProvider).isPro;
    if (isPro || Platform.isIOS || _hasFailed || !_isAdLoaded || _nativeAd == null) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6.0),
      height: 78.0,
      decoration: BoxDecoration(
        color: isDark ? Tone.darkSurface : Tone.surface,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(
          color: isDark ? Tone.darkLine : Tone.line,
          width: 1.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: AdWidget(ad: _nativeAd!),
    );
  }
}
