import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../locale/locale_font_store.dart';
import 'rivox_colors.dart';
import 'rivox_palettes.dart';
import 'slide_page_transitions.dart';

enum ContentDensity { compact, comfortable, spacious }

/// Material 3 theme for Rivox.
///
/// The colour scheme is generated from the palette the user chose in Settings
/// (`RivoxPalette`, default indigo) with Material's content variant and no role
/// overrides, so every container, surface and on-colour pair is a tonal-palette
/// value that Material guarantees to meet WCAG AA contrast. Widgets must read
/// colours from `Theme.of(context).colorScheme` (or `context.rivoxColors` for
/// status colours), never from a fixed constant, so the palette choice reaches
/// the whole app. The few constants below are semantic accents (goal and status
/// colours) that deliberately do not change with the palette.
class AppTheme {
  // Legacy palette (semantic accents, aligned with Google's Material colours).
  static const Color accentPink = Color(0xFFD81B60);
  static const Color accentOrange = Color(0xFFF9AB00);
  static const Color accentGreen = Color(0xFF1E8E3E);
  static const Color accentBlue = Color(0xFF1A73E8);
  static const Color brandGold = Color(0xFFC9A962);

  static Color get careerCardTint => accentGreen.withValues(alpha: 0.07);

  static Color get careerCardIconBg => accentGreen.withValues(alpha: 0.15);

  static const Color coralStart = Color(0xFFD93025);
  static const Color coralEnd = Color(0xFFF28B82);
  static const Color charcoal = Color(0xFF171C1E);
  static const Color mutedSlate = Color(0xFF70787C);
  static const Color cardSurface = Color(0xFFFFFFFF);
  static const Color surfaceElevated = Color(0xFFFDFCFF);

  static const double dashboardCardRadius = 12;
  static const double wavyHeaderRadius = 0;
  static const double pageHorizontal = 24;
  static const double cardGap = 16;

  static const double cardRadius = dashboardCardRadius;
  static const double buttonRadius = 20;

  /// Brand gradient for hero surfaces that carry white text (splash, banners,
  /// share card): from the top-bar colour to the primary container, so white
  /// text keeps its contrast in light and dark and in every palette.
  static LinearGradient brandGradient(ColorScheme scheme) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [barColor(scheme), scheme.primaryContainer],
  );

  /// Quieter gradient for secondary feature cards.
  static LinearGradient secondaryGradient(ColorScheme scheme) => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [scheme.secondary, scheme.onSecondaryContainer],
  );

  /// Text style helpers. They set size and weight only; colour comes from the
  /// ambient text style (so it follows light and dark) unless given.
  static TextStyle sectionHeading({Color? color}) =>
      TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: color);

  static TextStyle cardTitle({required bool onColoredCard}) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: onColoredCard ? Colors.white : null,
  );

  static TextStyle cardSubtitle({Color? color}) =>
      TextStyle(fontSize: 14, fontWeight: FontWeight.normal, color: color);

  static TextStyle chipLabel({required Color color}) =>
      TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color);

  static List<BoxShadow> bottomNavShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.10),
      blurRadius: 10,
      offset: const Offset(0, -2),
    ),
  ];

  /// Top bar colour: `primary` in light mode, `primaryContainer` in dark mode
  /// (dark `primary` is a pale cyan, which makes a glaring bar). Both are dark
  /// enough for light foreground text and icons ([onBarColor]).
  static Color barColor(ColorScheme scheme) =>
      scheme.brightness == Brightness.light
      ? scheme.primary
      : scheme.primaryContainer;

  /// Text and icon colour on [barColor] (a matched on-colour pair).
  static Color onBarColor(ColorScheme scheme) =>
      scheme.brightness == Brightness.light
      ? scheme.onPrimary
      : scheme.onPrimaryContainer;

  static const Duration motionFast = Duration(milliseconds: 180);
  static const Duration motionMedium = Duration(milliseconds: 280);
  static const Duration motionSlow = Duration(milliseconds: 420);

  static EdgeInsets pagePadding(ContentDensity density) => switch (density) {
    ContentDensity.compact => const EdgeInsets.fromLTRB(14, 10, 14, 20),
    ContentDensity.comfortable => const EdgeInsets.fromLTRB(20, 16, 20, 28),
    ContentDensity.spacious => const EdgeInsets.fromLTRB(24, 20, 24, 36),
  };

  static double sectionGap(ContentDensity density) => switch (density) {
    ContentDensity.compact => 12,
    ContentDensity.comfortable => 20,
    ContentDensity.spacious => 28,
  };

  static ThemeData light({
    ContentDensity density = ContentDensity.comfortable,
    String? languageCode,
    RivoxPalette palette = RivoxPalette.defaultPalette,
  }) => _build(Brightness.light, density, languageCode, palette);

  static ThemeData dark({
    ContentDensity density = ContentDensity.comfortable,
    String? languageCode,
    RivoxPalette palette = RivoxPalette.defaultPalette,
  }) => _build(Brightness.dark, density, languageCode, palette);

  static ThemeData _build(
    Brightness brightness,
    ContentDensity density,
    String? languageCode,
    RivoxPalette palette,
  ) {
    // Pure seed-generated scheme for the chosen palette: no role overrides.
    final colorScheme = palette.scheme(brightness);
    // Material 3 default type scale (Roboto on Android) with per-script
    // fallbacks for the locales that need a Noto family.
    final textTheme = ThemeData(useMaterial3: true, colorScheme: colorScheme)
        .textTheme
        .apply(
          fontFamilyFallback: LocaleFontStore.fallbackFamiliesFor(languageCode),
        );
    final verticalPad = switch (density) {
      ContentDensity.compact => 12.0,
      ContentDensity.comfortable => 16.0,
      ContentDensity.spacious => 18.0,
    };

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      extensions: [RivoxColors.forBrightness(brightness)],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: barColor(colorScheme),
        foregroundColor: onBarColor(colorScheme),
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: onBarColor(colorScheme),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHigh,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 16,
          vertical: verticalPad,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        floatingLabelStyle: textTheme.bodySmall?.copyWith(
          color: colorScheme.primary,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
        prefixIconColor: colorScheme.onSurfaceVariant,
        suffixIconColor: colorScheme.onSurfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurfaceVariant,
        textColor: colorScheme.onSurface,
      ),
      expansionTileTheme: ExpansionTileThemeData(
        textColor: colorScheme.onSurface,
        collapsedTextColor: colorScheme.onSurface,
        iconColor: colorScheme.onSurfaceVariant,
        collapsedIconColor: colorScheme.onSurfaceVariant,
        tilePadding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      // Tab switches (StatefulShellRoute) use NoTransitionPage directly in the
      // router, so shell tabs stay instant.  All pushed routes get a platform-
      // appropriate slide-up / cupertino-slide transition here.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SlideUpPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
