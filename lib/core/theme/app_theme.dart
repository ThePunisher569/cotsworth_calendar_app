import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/settings/domain/entities/app_settings.dart';

typedef _PaletteTokens = ({
  Color primaryDark,
  Color primaryLight,
  Color solDark,
  Color solLight,
  Color intercalaryDark,
  Color intercalaryLight,
  bool oledPureBlack,
});

/// iOS-inspired dark calendar theme with IBM Plex Sans typography.
///
/// Matches the visual hierarchy of the reference calendar widgets:
/// - Deep black canvas (`#000000`) & matte charcoal cards (`#1C1C1E`)
/// - Elevated nested surfaces (`#2C2C2E`, `#3A3A3C`) with subtle `1px` borders
/// - Coral red accent (`#FF3B30` / `#FF453A`) for today & active month titles
/// - Muted gray (`#8E8E93`) for weekday headers and weekend columns
/// - Warm amber for Sol (13th month) and teal for Intercalary days
abstract final class AppTheme {
  // ─── Dark Palette ────────────────────────────────────────────────
  static const _scaffoldDark = Color(0xFF000000);
  static const _surfaceDark = Color(0xFF141416);
  static const _surfaceContainerLowDark = Color(0xFF18181A);
  static const _surfaceContainerDark = Color(0xFF1C1C1E);
  static const _surfaceContainerHighDark = Color(0xFF2C2C2E);
  static const _surfaceContainerHighestDark = Color(0xFF3A3A3C);
  static const _onSurfaceDark = Color(0xFFFFFFFF);
  static const _onSurfaceVariantDark = Color(0xFF8E8E93);
  static const _outlineDark = Color(0xFF48484A);
  static const _outlineVariantDark = Color(0xFF2C2C2E);

  // ─── Light Palette ───────────────────────────────────────────────
  static const _scaffoldLight = Color(0xFFF2F2F7);
  static const _surfaceLight = Color(0xFFFFFFFF);
  static const _surfaceContainerLowLight = Color(0xFFF9F9FB);
  static const _surfaceContainerLight = Color(0xFFF2F2F7);
  static const _surfaceContainerHighLight = Color(0xFFE5E5EA);
  static const _surfaceContainerHighestLight = Color(0xFFD1D1D6);
  static const _onSurfaceLight = Color(0xFF1C1C1E);
  static const _onSurfaceVariantLight = Color(0xFF6E6E73);
  static const _outlineLight = Color(0xFFC7C7CC);
  static const _outlineVariantLight = Color(0xFFE5E5EA);

  // ─── Accents ─────────────────────────────────────────────────────
  static const todayRed = Color(0xFFFF3B30);
  static const _primaryDark = Color(0xFFFF453A);
  static const _primaryLight = Color(0xFFFF3B30);

  static const _solDark = Color(0xFFFF9F0A);
  static const _solLight = Color(0xFFD97706);

  static const _intercalaryDark = Color(0xFF2DD4BF);
  static const _intercalaryLight = Color(0xFF0D9488);

  // ─── IBM Plex Sans Typography Scale ──────────────────────────────
  static TextTheme _ibmPlexSansTheme(
    TextTheme base,
    Color onSurface,
    AppLocaleCode localeCode,
  ) {
    final isComplexScript =
        localeCode == AppLocaleCode.ur ||
        localeCode == AppLocaleCode.ar ||
        localeCode == AppLocaleCode.mr;
    final scriptHeight = switch (localeCode) {
      AppLocaleCode.ur => 1.52,
      AppLocaleCode.ar => 1.48,
      AppLocaleCode.mr => 1.44,
      AppLocaleCode.zh => 1.38,
      _ => null,
    };
    final themed = GoogleFonts.ibmPlexSansTextTheme(base)
        .apply(bodyColor: onSurface, displayColor: onSurface);

    TextStyle tune(
      TextStyle? style, {
      required FontWeight weight,
      double? letterSpacing,
      double? height,
      Color? color,
    }) {
      return GoogleFonts.ibmPlexSans(
        textStyle: style,
        fontWeight: weight,
        // Never compress cursive Arabic/Urdu or Devanagari glyphs.
        letterSpacing: isComplexScript ? 0.0 : letterSpacing,
        height: scriptHeight ?? height,
        color: color,
      );
    }

    return themed.copyWith(
      displaySmall: tune(
        themed.displaySmall,
        weight: FontWeight.w700,
        letterSpacing: -0.6,
        color: onSurface,
      ),
      headlineLarge: tune(
        themed.headlineLarge,
        weight: FontWeight.w700,
        letterSpacing: -0.5,
        height: 1.18,
        color: onSurface,
      ),
      headlineMedium: tune(
        themed.headlineMedium,
        weight: FontWeight.w700,
        letterSpacing: -0.35,
        height: 1.2,
        color: onSurface,
      ),
      headlineSmall: tune(
        themed.headlineSmall,
        weight: FontWeight.w600,
        letterSpacing: -0.2,
        color: onSurface,
      ),
      titleLarge: tune(
        themed.titleLarge,
        weight: FontWeight.w700,
        letterSpacing: -0.15,
        color: onSurface,
      ),
      titleMedium: tune(
        themed.titleMedium,
        weight: FontWeight.w600,
        letterSpacing: -0.1,
        color: onSurface,
      ),
      titleSmall: tune(
        themed.titleSmall,
        weight: FontWeight.w600,
        letterSpacing: 0.1,
        color: onSurface,
      ),
      bodyLarge: tune(
        themed.bodyLarge,
        weight: FontWeight.w500,
        color: onSurface,
      ),
      bodyMedium: tune(
        themed.bodyMedium,
        weight: FontWeight.w400,
        color: onSurface,
      ),
      bodySmall: tune(
        themed.bodySmall,
        weight: FontWeight.w400,
        color: onSurface,
      ),
      labelLarge: tune(
        themed.labelLarge,
        weight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      labelMedium: tune(
        themed.labelMedium,
        weight: FontWeight.w500,
        letterSpacing: 0.3,
      ),
      labelSmall: tune(
        themed.labelSmall,
        weight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
    );
  }

  // ─── Palette Presets ─────────────────────────────────────────────
  static _PaletteTokens _tokensFor(AppPalettePreset preset) => switch (preset) {
    AppPalettePreset.crimsonHybrid => (
      primaryDark: _primaryDark,
      primaryLight: _primaryLight,
      solDark: _solDark,
      solLight: _solLight,
      intercalaryDark: _intercalaryDark,
      intercalaryLight: _intercalaryLight,
      oledPureBlack: false,
    ),
    AppPalettePreset.lunarIndigo => (
      primaryDark: const Color(0xFF818CF8),
      primaryLight: const Color(0xFF4F46E5),
      solDark: const Color(0xFFFBBF24),
      solLight: const Color(0xFFD97706),
      intercalaryDark: const Color(0xFF38BDF8),
      intercalaryLight: const Color(0xFF0284C7),
      oledPureBlack: false,
    ),
    AppPalettePreset.solarAmber => (
      primaryDark: const Color(0xFFFB923C),
      primaryLight: const Color(0xFFEA580C),
      solDark: const Color(0xFFFACC15),
      solLight: const Color(0xFFCA8A04),
      intercalaryDark: const Color(0xFF34D399),
      intercalaryLight: const Color(0xFF059669),
      oledPureBlack: false,
    ),
    AppPalettePreset.forestEmerald => (
      primaryDark: const Color(0xFF34D399),
      primaryLight: const Color(0xFF059669),
      solDark: const Color(0xFFFBBF24),
      solLight: const Color(0xFFD97706),
      intercalaryDark: const Color(0xFF60A5FA),
      intercalaryLight: const Color(0xFF2563EB),
      oledPureBlack: false,
    ),
    AppPalettePreset.oledMonochrome => (
      primaryDark: const Color(0xFFE5E7EB),
      primaryLight: const Color(0xFF1F2937),
      solDark: const Color(0xFFD4D4D8),
      solLight: const Color(0xFF52525B),
      intercalaryDark: const Color(0xFFA1A1AA),
      intercalaryLight: const Color(0xFF3F3F46),
      oledPureBlack: true,
    ),
  };

  /// Exposes preview swatch colors for theme preset cards in Settings.
  static ({Color primary, Color secondary, Color canvas}) previewColorsFor(
    AppPalettePreset preset,
    Brightness brightness,
  ) {
    final t = _tokensFor(preset);
    if (brightness == Brightness.dark) {
      return (
        primary: t.primaryDark,
        secondary: t.solDark,
        canvas: t.oledPureBlack ? Colors.black : _surfaceContainerDark,
      );
    }
    return (
      primary: t.primaryLight,
      secondary: t.solLight,
      canvas: _surfaceLight,
    );
  }

  // ─── Dark Theme ──────────────────────────────────────────────────
  static ThemeData dark({
    AppPalettePreset preset = AppPalettePreset.crimsonHybrid,
    AppLocaleCode localeCode = AppLocaleCode.en,
  }) {
    final base = ThemeData.dark(useMaterial3: true);
    final tokens = _tokensFor(preset);
    final primary = tokens.primaryDark;
    final onPrimary = preset == AppPalettePreset.oledMonochrome
        ? Colors.black
        : Colors.white;
    final cardSurface = tokens.oledPureBlack
        ? const Color(0xFF0A0A0C)
        : _surfaceContainerDark;
    final barSurface = tokens.oledPureBlack ? Colors.black : _surfaceDark;

    final colorScheme = ColorScheme.dark(
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primary.withAlpha(42),
      onPrimaryContainer: primary,
      secondary: tokens.solDark,
      onSecondary: Colors.black,
      tertiary: tokens.intercalaryDark,
      surface: barSurface,
      onSurface: _onSurfaceDark,
      onSurfaceVariant: _onSurfaceVariantDark,
      surfaceContainerLowest: _scaffoldDark,
      surfaceContainerLow: _surfaceContainerLowDark,
      surfaceContainer: cardSurface,
      surfaceContainerHigh: _surfaceContainerHighDark,
      surfaceContainerHighest: _surfaceContainerHighestDark,
      outline: _outlineDark,
      outlineVariant: _outlineVariantDark,
      error: const Color(0xFFFF6961),
      errorContainer: const Color(0xFF4C1111),
      onError: Colors.white,
      onErrorContainer: const Color(0xFFFFDAD6),
    );
    final textTheme = _ibmPlexSansTheme(
      base.textTheme,
      _onSurfaceDark,
      localeCode,
    );

    return base.copyWith(
      scaffoldBackgroundColor: _scaffoldDark,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: _scaffoldDark,
        foregroundColor: _onSurfaceDark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.ibmPlexSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: _onSurfaceDark,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _outlineVariantDark, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: barSurface,
        indicatorColor: primary.withAlpha(38),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : _onSurfaceVariantDark,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.ibmPlexSans(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? primary : _onSurfaceVariantDark,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: barSurface,
        indicatorColor: primary.withAlpha(38),
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: const IconThemeData(color: _onSurfaceVariantDark),
        selectedLabelTextStyle: GoogleFonts.ibmPlexSans(
          fontWeight: FontWeight.w600,
          color: primary,
        ),
        unselectedLabelTextStyle: GoogleFonts.ibmPlexSans(
          fontWeight: FontWeight.w500,
          color: _onSurfaceVariantDark,
        ),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: barSurface,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardSurface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: _outlineVariantDark),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: barSurface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _surfaceContainerHighDark,
        selectedColor: primary.withAlpha(45),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: _outlineVariantDark),
        labelStyle: GoogleFonts.ibmPlexSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _onSurfaceDark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceContainerHighDark.withAlpha(140),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _outlineVariantDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _outlineVariantDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        labelStyle: GoogleFonts.ibmPlexSans(color: _onSurfaceVariantDark),
        hintStyle: GoogleFonts.ibmPlexSans(
          color: _onSurfaceVariantDark.withAlpha(150),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: GoogleFonts.ibmPlexSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _onSurfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: _outlineDark),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: GoogleFonts.ibmPlexSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return primary.withAlpha(42);
            }
            return cardSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return primary;
            }
            return _onSurfaceDark;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: _outlineVariantDark),
          ),
          textStyle: WidgetStatePropertyAll(
            GoogleFonts.ibmPlexSans(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: _outlineVariantDark,
        thickness: 0.75,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _surfaceContainerHighDark,
        contentTextStyle: GoogleFonts.ibmPlexSans(color: _onSurfaceDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: _surfaceContainerHighDark,
        color: primary,
        linearMinHeight: 8,
        borderRadius: BorderRadius.circular(999),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: primary,
        inactiveTrackColor: _surfaceContainerHighDark,
        thumbColor: Colors.white,
        overlayColor: primary.withAlpha(36),
        trackShape: const RoundedRectSliderTrackShape(),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
    );
  }

  // ─── Light Theme ─────────────────────────────────────────────────
  static ThemeData light({
    AppPalettePreset preset = AppPalettePreset.crimsonHybrid,
    AppLocaleCode localeCode = AppLocaleCode.en,
  }) {
    final base = ThemeData.light(useMaterial3: true);
    final tokens = _tokensFor(preset);
    final primary = tokens.primaryLight;
    final colorScheme = ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      primaryContainer: primary.withAlpha(28),
      onPrimaryContainer: primary,
      secondary: tokens.solLight,
      onSecondary: Colors.white,
      tertiary: tokens.intercalaryLight,
      surface: _surfaceLight,
      onSurface: _onSurfaceLight,
      onSurfaceVariant: _onSurfaceVariantLight,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: _surfaceContainerLowLight,
      surfaceContainer: _surfaceContainerLight,
      surfaceContainerHigh: _surfaceContainerHighLight,
      surfaceContainerHighest: _surfaceContainerHighestLight,
      outline: _outlineLight,
      outlineVariant: _outlineVariantLight,
      error: const Color(0xFFD32F2F),
      errorContainer: const Color(0xFFFFDAD6),
      onError: Colors.white,
      onErrorContainer: const Color(0xFF93000A),
    );
    final textTheme = _ibmPlexSansTheme(
      base.textTheme,
      _onSurfaceLight,
      localeCode,
    );

    return base.copyWith(
      scaffoldBackgroundColor: _scaffoldLight,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: _surfaceLight,
        foregroundColor: _onSurfaceLight,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.ibmPlexSans(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: _onSurfaceLight,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: _surfaceLight,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _outlineVariantLight, width: 1),
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: _surfaceLight,
        indicatorColor: primary.withAlpha(28),
        surfaceTintColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primary : _onSurfaceVariantLight,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.ibmPlexSans(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? primary : _onSurfaceVariantLight,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: _surfaceLight,
        indicatorColor: primary.withAlpha(28),
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: const IconThemeData(color: _onSurfaceVariantLight),
        selectedLabelTextStyle: GoogleFonts.ibmPlexSans(
          fontWeight: FontWeight.w600,
          color: primary,
        ),
        unselectedLabelTextStyle: GoogleFonts.ibmPlexSans(
          fontWeight: FontWeight.w500,
          color: _onSurfaceVariantLight,
        ),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: _surfaceLight,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _surfaceLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: _outlineVariantLight),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: _surfaceLight,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: _surfaceContainerLight,
        selectedColor: primary.withAlpha(30),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: const BorderSide(color: _outlineVariantLight),
        labelStyle: GoogleFonts.ibmPlexSans(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: _onSurfaceLight,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _surfaceContainerLowLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _outlineVariantLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _outlineVariantLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        labelStyle: GoogleFonts.ibmPlexSans(color: _onSurfaceVariantLight),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: GoogleFonts.ibmPlexSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: _onSurfaceLight,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          side: const BorderSide(color: _outlineLight),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: GoogleFonts.ibmPlexSans(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: GoogleFonts.ibmPlexSans(fontWeight: FontWeight.w600),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return primary.withAlpha(28);
            }
            return _surfaceLight;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return primary;
            }
            return _onSurfaceLight;
          }),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: _outlineVariantLight),
          ),
          textStyle: WidgetStatePropertyAll(
            GoogleFonts.ibmPlexSans(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: _outlineVariantLight,
        thickness: 0.75,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: _onSurfaceLight,
        contentTextStyle: GoogleFonts.ibmPlexSans(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: _surfaceContainerHighLight,
        color: primary,
        linearMinHeight: 8,
        borderRadius: BorderRadius.circular(999),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: primary,
        inactiveTrackColor: _surfaceContainerHighLight,
        thumbColor: primary,
        overlayColor: primary.withAlpha(32),
        trackShape: const RoundedRectSliderTrackShape(),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
      ),
    );
  }

  // ─── Helpers ─────────────────────────────────────────────────────

  /// Applies tabular numerals for perfectly aligned grid numbers & counters.
  static TextStyle tabular(TextStyle? base) {
    return (base ?? GoogleFonts.ibmPlexSans()).copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }

  /// Sol (7th month) accent driven by active palette preset.
  static Color solAccent(BuildContext context) =>
      Theme.of(context).colorScheme.secondary;

  /// Intercalary (Leap Day / Year Day) accent driven by active palette preset.
  static Color intercalaryAccent(BuildContext context) =>
      Theme.of(context).colorScheme.tertiary;

  /// Highlight accent for today and active month titles driven by preset.
  static Color todayAccent(BuildContext context) =>
      Theme.of(context).colorScheme.primary;

  /// High-intensity emerald green badge color for verified accounts.
  static Color verifiedGreen(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF00E676)
        : const Color(0xFF00C853);
  }
}
