import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/app_translations.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/app_logo.dart';

/// Main shell with Instrument bottom navigation (mobile) or navigation rail (tablet/desktop)
class MainShell extends ConsumerStatefulWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;

    if (location.startsWith(AppRoutes.home)) return 0;
    if (location.startsWith(AppRoutes.notes)) return 1;
    if (location.startsWith(AppRoutes.files)) return 2;
    if (location.startsWith(AppRoutes.convert)) return 3;
    if (location.startsWith(AppRoutes.jobs)) return 4;
    if (location.startsWith(AppRoutes.settings)) return 5;

    return 0;
  }

  Future<void> _onDestinationSelected(int index) async {
    final selectedIndex = _calculateSelectedIndex(context);
    if (selectedIndex == index) return;

    switch (index) {
      case 0:
        context.go(AppRoutes.home);
        break;
      case 1:
        context.go(AppRoutes.notes);
        break;
      case 2:
        context.go(AppRoutes.files);
        break;
      case 3:
        context.go(AppRoutes.convert);
        break;
      case 4:
        context.go(AppRoutes.jobs);
        break;
      case 5:
        context.go(AppRoutes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 600;

    if (isWideScreen) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: _onDestinationSelected,
              extended: screenWidth > 900,
              minWidth: 68,
              minExtendedWidth: 200,
              backgroundColor: isDark ? Tone.darkSurface : Tone.surface,
              indicatorColor: (isDark ? Tone.darkInk : Tone.ink).withOpacity(0.12),
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: AppLogoIcon(size: screenWidth > 900 ? 40 : 36),
              ),
              labelType: NavigationRailLabelType.all,
              destinations: [
                NavigationRailDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home_rounded),
                  label: Text(ref.tr('nav_home')),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.sticky_note_2_outlined),
                  selectedIcon: const Icon(Icons.sticky_note_2_rounded),
                  label: Text(ref.tr('nav_notes')),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.folder_outlined),
                  selectedIcon: const Icon(Icons.folder_rounded),
                  label: Text(ref.tr('nav_files')),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.auto_fix_high_outlined),
                  selectedIcon: const Icon(Icons.auto_fix_high_rounded),
                  label: Text(ref.tr('nav_tools')),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.work_outline_rounded),
                  selectedIcon: const Icon(Icons.work_rounded),
                  label: Text(ref.tr('nav_history')),
                ),
                NavigationRailDestination(
                  icon: const Icon(Icons.tune_outlined),
                  selectedIcon: const Icon(Icons.tune_rounded),
                  label: Text(ref.tr('nav_settings')),
                ),
              ],
            ),
            VerticalDivider(
              thickness: 1,
              width: 1,
              color: isDark ? Tone.darkLine : Tone.line,
            ),
            Expanded(child: widget.child),
          ],
        ),
      );
    }

    // Mobile — Instrument 56px bottom nav bar
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: _BottomNavBar(
        selectedIndex: selectedIndex,
        onTap: _onDestinationSelected,
        isDark: isDark,
      ),
    );
  }
}

class _BottomNavBar extends ConsumerWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final bool isDark;

  const _BottomNavBar({
    required this.selectedIndex,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(colorPaletteProvider);
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    final bgColor      = isDark ? Tone.darkSurface : Tone.surface;
    final dividerColor = isDark ? Tone.darkLine : Tone.line;
    final ink2Color    = isDark ? Tone.darkInk2 : Tone.ink2;

    final items = [
      _NavItemData(ref.tr('nav_home'), Icons.home_outlined, Icons.home_rounded, 0),
      _NavItemData(ref.tr('nav_notes'), Icons.sticky_note_2_outlined, Icons.sticky_note_2_rounded, 1),
      _NavItemData(ref.tr('nav_files'), Icons.folder_outlined, Icons.folder_rounded, 2),
      _NavItemData(ref.tr('nav_tools'), Icons.auto_fix_high_outlined, Icons.auto_fix_high_rounded, 3),
      _NavItemData(ref.tr('nav_history'), Icons.work_outline_rounded, Icons.work_rounded, 4),
      _NavItemData(ref.tr('nav_settings'), Icons.tune_outlined, Icons.tune_rounded, 5),
    ];

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(top: BorderSide(color: dividerColor, width: 1.0)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          child: Row(
            children: items.map((item) {
              final isSelected = selectedIndex == item.index;
              return Expanded(
                child: _NavItemWidget(
                  item: item,
                  isSelected: isSelected,
                  onTap: () => onTap(item.index),
                  activeColor: primaryColor,
                  inactiveColor: ink2Color,
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavItemWidget extends StatefulWidget {
  final _NavItemData item;
  final bool isSelected;
  final VoidCallback onTap;
  final Color activeColor;
  final Color inactiveColor;

  const _NavItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.activeColor,
    required this.inactiveColor,
  });

  @override
  State<_NavItemWidget> createState() => _NavItemWidgetState();
}

class _NavItemWidgetState extends State<_NavItemWidget> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Transform.scale(
        scale: _isPressed ? 0.92 : 1.0,
        child: Column(
          children: [
            Container(
              height: 2,
              decoration: BoxDecoration(
                gradient: widget.isSelected
                    ? LinearGradient(
                        colors: [
                          widget.activeColor,
                          widget.activeColor.withOpacity(0.0),
                        ],
                      )
                    : null,
              ),
            ),
            const Spacer(),
            Icon(
              widget.isSelected ? widget.item.selectedIcon : widget.item.icon,
              size: 20,
              color: widget.isSelected ? widget.activeColor : widget.inactiveColor,
            ),
            const SizedBox(height: 3),
            Text(
              widget.item.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                color: widget.isSelected ? widget.activeColor : widget.inactiveColor,
                letterSpacing: 0,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _NavItemData {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int index;
  const _NavItemData(this.label, this.icon, this.selectedIcon, this.index);
}
