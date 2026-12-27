import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// =============================================================================
/// INSTRUMENT DESIGN SYSTEM TOKENS (Tone)
/// =============================================================================

class Tone {
  // Light Palette
  static const canvas     = Color(0xFFF4F5F6);
  static const surface    = Color(0xFFFFFFFF);
  static const ink        = Color(0xFF101418);
  static const ink2       = Color(0xFF4A5560);
  static const ink3       = Color(0xFF818C97);
  static const line       = Color(0xFFE2E5E8);
  static const lineStrong = Color(0xFFCBD0D6);
  static const signal     = Color(0xFF2438B8);
  static const signalWash = Color(0xFFECEEFB);

  // File Types & Status
  static const typePdf = Color(0xFFB3372C);
  static const typeDoc = Color(0xFF2F5AA8);
  static const typeXls = Color(0xFF2E7D5B);
  static const typePpt = Color(0xFFB5702A);
  static const typeImg = Color(0xFF6B5BB5);

  static const ok     = Color(0xFF2E7D5B);
  static const warn   = Color(0xFFB5702A);
  static const danger = Color(0xFFB3372C);

  // Dark Palette
  static const darkCanvas     = Color(0xFF0E1012);
  static const darkSurface    = Color(0xFF16191C);
  static const darkInk        = Color(0xFFE9EBED);
  static const darkInk2       = Color(0xFFA3ABB3);
  static const darkInk3       = Color(0xFF737C85);
  static const darkLine       = Color(0xFF25292E);
  static const darkLineStrong = Color(0xFF343A41);
  static const darkSignal     = Color(0xFF8E9BFF);

  // Dark File Types (+18% lightness)
  static const darkTypePdf = Color(0xFFD1574B);
  static const darkTypeDoc = Color(0xFF5B86D8);
  static const darkTypeXls = Color(0xFF48A87E);
  static const darkTypePpt = Color(0xFFD89551);
  static const darkTypeImg = Color(0xFF9187DA);

  static Color fileTypeColor(String ext, bool isDark) {
    final e = ext.toLowerCase().replaceAll('.', '');
    if (e == 'pdf') return isDark ? darkTypePdf : typePdf;
    if (e == 'doc' || e == 'docx' || e == 'txt' || e == 'rtf') return isDark ? darkTypeDoc : typeDoc;
    if (e == 'xls' || e == 'xlsx' || e == 'csv') return isDark ? darkTypeXls : typeXls;
    if (e == 'ppt' || e == 'pptx') return isDark ? darkTypePpt : typePpt;
    if (e == 'png' || e == 'jpg' || e == 'jpeg' || e == 'webp' || e == 'heic' || e == 'gif' || e == 'tiff') {
      return isDark ? darkTypeImg : typeImg;
    }
    return isDark ? darkTypeDoc : typeDoc;
  }
}

const kGutter = 20.0;
const kPad    = 12.0;
const kRowH   = 56.0;
const kRadius = 16.0; // Modern smooth curve for cards, containers, groups, fields, buttons, and sheets

enum ColorPalette {
  indigo,
  pine,
  clay,
  violet,
  ochre,
  slate,
}

class PaletteColors {
  final String name;
  final Color primary;
  final Color wash;
  final Color ink;

  const PaletteColors({
    required this.name,
    required this.primary,
    required this.wash,
    required this.ink,
  });
}

/// =============================================================================
/// APP THEME
/// =============================================================================

class AppTheme {
  AppTheme._();

  static const Map<ColorPalette, PaletteColors> palettes = {
    ColorPalette.indigo: PaletteColors(
      name: 'Indigo',
      primary: Color(0xFF2438B8),
      wash: Color(0xFFECEEFB),
      ink: Color(0xFF101418),
    ),
    ColorPalette.pine: PaletteColors(
      name: 'Pine',
      primary: Color(0xFF2E7D5B),
      wash: Color(0xFFEBF5EE),
      ink: Color(0xFF101418),
    ),
    ColorPalette.clay: PaletteColors(
      name: 'Clay',
      primary: Color(0xFFB3372C),
      wash: Color(0xFFFBECEB),
      ink: Color(0xFF101418),
    ),
    ColorPalette.violet: PaletteColors(
      name: 'Violet',
      primary: Color(0xFF6B5BB5),
      wash: Color(0xFFEFEFFB),
      ink: Color(0xFF101418),
    ),
    ColorPalette.ochre: PaletteColors(
      name: 'Ochre',
      primary: Color(0xFFB5702A),
      wash: Color(0xFFFBF4EB),
      ink: Color(0xFF101418),
    ),
    ColorPalette.slate: PaletteColors(
      name: 'Slate',
      primary: Color(0xFF4A5560),
      wash: Color(0xFFF0F2F5),
      ink: Color(0xFF101418),
    ),
  };

  static ColorPalette _currentPalette = ColorPalette.indigo;

  static ColorPalette get currentPalette => _currentPalette;

  static void setPalette(ColorPalette palette) {
    _currentPalette = palette;
  }

  static PaletteColors get colors => palettes[_currentPalette]!;

  static Color get primaryColor => colors.primary;
  static Color get primaryLight => colors.wash;
  static Color get primaryDark => colors.primary;
  static Color get secondaryColor => colors.primary;
  static Color get secondaryLight => colors.wash;
  static Color get secondaryDark => colors.primary;
  static Color get accentColor => colors.primary;

  static const Color successColor = Tone.ok;
  static const Color warningColor = Tone.warn;
  static const Color errorColor   = Tone.danger;
  static const Color infoColor    = Tone.signal;

  static const Color lightBackground    = Tone.canvas;
  static const Color lightSurface       = Tone.surface;
  static const Color lightCard          = Tone.surface;
  static const Color lightDivider       = Tone.line;
  static const Color lightTextPrimary   = Tone.ink;
  static const Color lightTextSecondary = Tone.ink2;
  static const Color lightTextHint      = Tone.ink3;

  static const Color darkBackground     = Tone.darkCanvas;
  static const Color darkSurface        = Tone.darkSurface;
  static const Color darkCard           = Tone.darkSurface;
  static const Color darkDivider        = Tone.darkLine;
  static const Color darkTextPrimary    = Tone.darkInk;
  static const Color darkTextSecondary  = Tone.darkInk2;
  static const Color darkTextHint       = Tone.darkInk3;

  // Design Token Radii Ceiling: 4px
  static const double radiusXs   = 3.0;
  static const double radiusSm   = 3.0;
  static const double radiusMd   = 4.0;
  static const double radiusLg   = 6.0;
  static const double radiusXl   = 6.0;
  static const double radiusFull = 4.0;

  static const double spacingXs  = 4.0;
  static const double spacingSm  = 8.0;
  static const double spacingMd  = 12.0;
  static const double spacingLg  = 20.0;
  static const double spacingXl  = 24.0;
  static const double spacingXxl = 32.0;

  static List<BoxShadow> shadowSm(bool isDark) => [];
  static List<BoxShadow> shadowMd(bool isDark) => [];
  static List<BoxShadow> shadowLg(bool isDark) => [];

  static ThemeData lightTheme() => _buildTheme(isDark: false);
  static ThemeData darkTheme()  => _buildTheme(isDark: true);

  static ThemeData buildLightTheme([ColorPalette? palette]) {
    if (palette != null) _currentPalette = palette;
    return lightTheme();
  }

  static ThemeData buildDarkTheme([ColorPalette? palette]) {
    if (palette != null) _currentPalette = palette;
    return darkTheme();
  }

  static ThemeData _buildTheme({required bool isDark}) {
    final canvasColor   = isDark ? Tone.darkCanvas : Tone.canvas;
    final surfaceColor  = isDark ? Tone.darkSurface : Tone.surface;
    final inkColor      = isDark ? Tone.darkInk : Tone.ink;
    final ink2Color     = isDark ? Tone.darkInk2 : Tone.ink2;
    final ink3Color     = isDark ? Tone.darkInk3 : Tone.ink3;
    final lineBorder    = isDark ? Tone.darkLine : Tone.line;
    final lineStrgBorder= isDark ? Tone.darkLineStrong : Tone.lineStrong;
    final signalColor   = isDark ? Tone.darkSignal : colors.primary;

    final textTheme = GoogleFonts.nunitoSansTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: canvasColor,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: signalColor,
        onPrimary: Colors.white,
        secondary: signalColor,
        onSecondary: Colors.white,
        error: Tone.danger,
        onError: Colors.white,
        surface: surfaceColor,
        onSurface: inkColor,
        outline: lineStrgBorder,
      ),
      textTheme: textTheme.copyWith(
        displaySmall: textTheme.displaySmall?.copyWith(
          fontSize: 27,
          height: 30 / 27,
          letterSpacing: -0.81,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: 27,
          height: 30 / 27,
          letterSpacing: -0.81,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontSize: 16,
          height: 22 / 16,
          letterSpacing: -0.19,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontSize: 16,
          height: 22 / 16,
          letterSpacing: -0.19,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
        titleSmall: textTheme.titleSmall?.copyWith(
          fontSize: 14.5,
          height: 20 / 14.5,
          letterSpacing: -0.17,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          fontSize: 14.5,
          height: 20 / 14.5,
          letterSpacing: -0.17,
          fontWeight: FontWeight.w500,
          color: inkColor,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          fontSize: 13.5,
          height: 19 / 13.5,
          letterSpacing: -0.11,
          fontWeight: FontWeight.w400,
          color: inkColor,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          fontSize: 11.5,
          height: 16 / 11.5,
          letterSpacing: 0,
          fontWeight: FontWeight.w400,
          color: ink3Color,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: canvasColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 48,
        centerTitle: false,
        iconTheme: IconThemeData(color: inkColor, size: 20),
        titleTextStyle: textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: inkColor,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: lineBorder,
        thickness: 1,
        space: 1,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: inkColor,
          foregroundColor: surfaceColor,
          minimumSize: const Size.fromHeight(44),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
          ),
          textStyle: GoogleFonts.nunitoSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: BorderSide(color: lineBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: BorderSide(color: lineBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(kRadius),
          borderSide: BorderSide(color: signalColor),
        ),
      ),
    );
  }
}
