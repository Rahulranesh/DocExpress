import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

/// Bordered container group with 4px radius, 1px lineStrong outline,
/// and hairline dividers between child items.
class ListGroup extends StatelessWidget {
  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const ListGroup({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final borderStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final dividerLine  = isDark ? Tone.darkLine : Tone.line;

    final List<Widget> dividedChildren = [];
    for (int i = 0; i < children.length; i++) {
      dividedChildren.add(children[i]);
      if (i < children.length - 1) {
        dividedChildren.add(Divider(
          height: 1,
          thickness: 1,
          color: dividerLine,
        ));
      }
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: borderStrong, width: 1),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: dividedChildren,
        ),
      ),
    );
  }
}

/// Small 32x32 or 26x26 file type square mark badge with 3px radius.
class TypeMark extends StatelessWidget {
  final String extension;
  final bool isDense;
  final IconData? icon;
  final Color? colorOverride;

  const TypeMark({
    super.key,
    required this.extension,
    this.isDense = false,
    this.icon,
    this.colorOverride,
  });

  String _getLabel() {
    final ext = extension.toLowerCase().replaceAll('.', '');
    if (ext == 'pdf') return 'PDF';
    if (ext == 'doc' || ext == 'docx' || ext == 'txt' || ext == 'rtf') return 'DOC';
    if (ext == 'xls' || ext == 'xlsx' || ext == 'csv') return 'XLS';
    if (ext == 'ppt' || ext == 'pptx') return 'PPT';
    if (ext == 'png' || ext == 'jpg' || ext == 'jpeg' || ext == 'webp' || ext == 'heic' || ext == 'gif' || ext == 'tiff') return 'IMG';
    return ext.toUpperCase().substring(0, ext.length > 3 ? 3 : ext.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final markColor = colorOverride ?? Tone.fileTypeColor(extension, isDark);
    final size = isDense ? 26.0 : 32.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: markColor,
        borderRadius: BorderRadius.circular(3.0),
      ),
      alignment: Alignment.center,
      child: icon != null
          ? Icon(
              icon,
              color: Colors.white,
              size: isDense ? 14.0 : 18.0,
            )
          : Text(
              _getLabel(),
              style: TextStyle(
                color: Colors.white,
                fontSize: isDense ? 8.5 : 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0,
              ),
            ),
    );
  }
}

/// Filter chip - 28px height, 3px radius using exact App Accent Color
class InstrumentChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const InstrumentChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryAccent = theme.colorScheme.primary;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final borderStrong = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final ink2Color = isDark ? Tone.darkInk2 : Tone.ink2;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 28,
        padding: const EdgeInsets.symmetric(horizontal: 11),
        decoration: BoxDecoration(
          color: isSelected ? primaryAccent : surfaceColor,
          borderRadius: BorderRadius.circular(3.0),
          border: isSelected
              ? Border.all(color: primaryAccent, width: 1.0)
              : Border.all(color: borderStrong, width: 1.0),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : ink2Color,
            fontSize: 12.5,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            letterSpacing: -0.1,
          ),
        ),
      ),
    );
  }
}

/// Search Bar - 40px height, 4px radius, 1px line border, 11px padding
class InstrumentSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  const InstrumentSearchBar({
    super.key,
    required this.controller,
    this.hintText = 'Search files and tools...',
    this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark ? Tone.darkSurface : Tone.surface;
    final lineBorder   = isDark ? Tone.darkLine : Tone.line;
    final ink3Color    = isDark ? Tone.darkInk3 : Tone.ink3;
    final inkColor     = isDark ? Tone.darkInk : Tone.ink;

    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(kRadius),
        border: Border.all(color: lineBorder, width: 1),
      ),
      child: Row(
        children: [
          const SizedBox(width: 11),
          Icon(
            Icons.search_rounded,
            size: 15,
            color: ink3Color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              style: TextStyle(
                fontSize: 13.5,
                color: inkColor,
                fontWeight: FontWeight.w400,
              ),
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: TextStyle(
                  fontSize: 13.5,
                  color: ink3Color,
                ),
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                if (onClear != null) onClear!();
                if (onChanged != null) onChanged!('');
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Icon(
                  Icons.clear_rounded,
                  size: 15,
                  color: ink3Color,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Modern Groww-style Top AppBar widget implementing PreferredSizeWidget
class GrowwAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final Widget? leading;
  final List<Widget>? actions;
  final bool showBottomBorder;
  final VoidCallback? onBackPressed;
  final bool centerTitle;

  const GrowwAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.leading,
    this.actions,
    this.showBottomBorder = true,
    this.onBackPressed,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(56.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inkColor = isDark ? Tone.darkInk : Tone.ink;
    final dividerColor = isDark ? const Color(0xFF232836) : const Color(0xFFEFF1F5);

    final canPop = ModalRoute.of(context)?.canPop ?? false;

    Widget? leadingWidget = leading;
    if (leadingWidget == null && canPop) {
      leadingWidget = SizedBox(
        width: 44,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 12),
            child: GestureDetector(
              onTap: onBackPressed ?? () => Navigator.of(context).pop(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF222734) : const Color(0xFFF3F4F6),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 14,
                    color: inkColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final barBg = isDark
        ? const Color(0xFF141720)
        : Colors.white;

    return Container(
      decoration: BoxDecoration(
        color: barBg,
        border: showBottomBorder
            ? Border(bottom: BorderSide(color: dividerColor, width: 0.8))
            : null,
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: NavigationToolbar(
              leading: leadingWidget,
              middle: titleWidget ??
                  (title != null
                      ? Text(
                          title!,
                          style: TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            color: inkColor,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        )
                      : null),
              trailing: actions != null
                  ? Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: actions!,
                      ),
                    )
                  : null,
              centerMiddle: centerTitle,
            ),
          ),
        ),
      ),
    );
  }
}

/// Instrument-style toggle (replaces Flutter Switch).
/// 36x20px pill, Tone-palette reactive primary fill.
class InstrumentToggle extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool isDark;

  const InstrumentToggle({
    super.key,
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    final trackOn  = primaryColor;
    final trackOff = isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final thumbColor = Colors.white;

    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: 40,
        height: 24,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? trackOn : trackOff,
          borderRadius: BorderRadius.circular(12),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: thumbColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.18),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
