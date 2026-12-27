import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/router/app_router.dart';
import '../core/theme/app_theme.dart';
import '../providers/theme_provider.dart';
import '../widgets/common_widgets.dart';

class PaywallSuccessScreen extends ConsumerWidget {
  const PaywallSuccessScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(colorPaletteProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      backgroundColor: isDark ? Tone.darkCanvas : Tone.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kGutter),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Gold crown with glow
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFFD700).withValues(alpha: 0.12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                      blurRadius: 32,
                      spreadRadius: 8,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('👑', style: TextStyle(fontSize: 52)),
                ),
              )
                  .animate()
                  .scale(begin: const Offset(0.5, 0.5), duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 400.ms),

              const SizedBox(height: 32),

              Text(
                'You\'re Pro! 🎉',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: isDark ? Tone.darkInk : Tone.ink,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 300.ms, duration: 400.ms).slideY(begin: 0.2),

              const SizedBox(height: 12),

              Text(
                'All features unlocked. Thank you for your support!',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? Tone.darkInk2 : Tone.ink2,
                ),
                textAlign: TextAlign.center,
              ).animate().fadeIn(delay: 400.ms, duration: 400.ms),

              const SizedBox(height: 24),

              // Plan summary card
              Container(
                padding: const EdgeInsets.all(kGutter),
                decoration: BoxDecoration(
                  color: isDark ? Tone.darkSurface : Tone.surface,
                  borderRadius: BorderRadius.circular(kRadius),
                  border: Border.all(color: isDark ? Tone.darkLine : Tone.line),
                ),
                child: Column(
                  children: [
                    _PlanRow(
                      label: 'Plan',
                      value: 'Pro',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _PlanRow(
                      label: 'Status',
                      value: 'Active ✓',
                      valueColor: Tone.ok,
                      isDark: isDark,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 400.ms).slideY(begin: 0.1),

              const Spacer(),

              PrimaryButton(
                text: 'Start Using Pro',
                icon: Icons.arrow_forward_rounded,
                onPressed: () => context.go(AppRoutes.home),
              ).animate().fadeIn(delay: 600.ms, duration: 400.ms).slideY(begin: 0.2),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isDark;

  const _PlanRow({
    required this.label,
    required this.value,
    this.valueColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Tone.darkInk3 : Tone.ink3,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: valueColor ?? (isDark ? Tone.darkInk : Tone.ink),
          ),
        ),
      ],
    );
  }
}
