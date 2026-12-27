import 'package:flutter/material.dart';

/// The app mark groups four primary document formats without relying on
/// third-party office branding.
class AppLogoIcon extends StatelessWidget {
  final double size;
  final Color? backgroundColor;
  final Color? foregroundColor;

  const AppLogoIcon({
    super.key,
    this.size = 512,
    this.backgroundColor,
    this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/icons/app_logo_inapp.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
      ),
    );
  }
}

class AppLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool compact;

  const AppLogo({
    super.key,
    this.size = 48,
    this.showText = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (compact || !showText) return AppLogoIcon(size: size);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogoIcon(size: size),
        SizedBox(width: size * .20),
        Flexible(
          child: Text(
            'Docxpress',
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: isDark ? Colors.white : const Color(0xFF151A24),
              fontSize: size * .38,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}

class WelcomeBanner extends StatelessWidget {
  const WelcomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF202838) : const Color(0xFFEAF3FF),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF1A73E8).withOpacity(isDark ? .32 : .18),
        ),
      ),
      child: Row(
        children: [
          const AppLogoIcon(size: 46),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Every format, one reader',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Scan, convert, organize, and share your documents.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isDark
                        ? const Color(0xFFAEB8C8)
                        : const Color(0xFF53657D),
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
