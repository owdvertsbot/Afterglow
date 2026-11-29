import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_spacing.dart';
import '../tokens/afterglow_typography.dart';

/// Builds Afterglow *Ultraviolet Cinema* [ThemeData] instances for
/// *Night Premiere* (Dark) and *Daylight Iris* (Light).
abstract final class AfterglowTheme {
  static ThemeData dark() => _build(AfterglowColors.dark);
  static ThemeData light() => _build(AfterglowColors.light);

  static SystemUiOverlayStyle overlayStyleFor(AfterglowColors colors) {
    final bool isDark = colors.brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
    );
  }

  static ThemeData _build(AfterglowColors colors) {
    final AfterglowTypography typography = AfterglowTypography.fromColors(
      colors,
    );
    final bool isDark = colors.brightness == Brightness.dark;

    final ColorScheme colorScheme = ColorScheme(
      brightness: colors.brightness,
      primary: colors.accentCue,
      onPrimary: colors.accentOnCue,
      secondary: colors.statusCompleted,
      onSecondary: colors.spotlightOnPill,
      error: colors.statusDanger,
      onError: colors.accentOnCue,
      surface: colors.surfaceCanvas,
      onSurface: colors.textPrimary,
      surfaceContainerLowest: colors.surfaceCanvas,
      surfaceContainerLow: colors.surfaceSubtle,
      surfaceContainer: colors.surfaceCard,
      surfaceContainerHigh: colors.surfaceSheet,
      surfaceContainerHighest: colors.surfaceSheet,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.borderHairline,
      outlineVariant: colors.borderHairline,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colors.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.surfaceCanvas,
      canvasColor: colors.surfaceCanvas,
      cardColor: colors.surfaceCard,
      dividerColor: colors.borderHairline,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      focusColor: colors.focusRing.withValues(alpha: isDark ? 0.24 : 0.14),
      hoverColor: colors.textPrimary.withValues(alpha: isDark ? 0.06 : 0.04),
      fontFamily: AfterglowTypography.uiFamily,
      textTheme: typography.toMaterialTextTheme(),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: typography.headlineScreen,
        systemOverlayStyle: overlayStyleFor(colors),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceSubtle,
        hintStyle: typography.bodyProse.copyWith(color: colors.textTertiary),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AfterglowSpacing.radiusPill),
          borderSide: BorderSide(color: colors.borderHairline),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.borderHairline,
        thickness: AfterglowSpacing.hairlineWidth,
        space: AfterglowSpacing.hairlineWidth,
      ),
      extensions: <ThemeExtension<dynamic>>[colors, typography],
    );
  }
}

/// Ergonomic semantic token accessors on [BuildContext].
extension AfterglowThemeContext on BuildContext {
  AfterglowColors get afterglowColors =>
      Theme.of(this).extension<AfterglowColors>() ?? AfterglowColors.dark;

  AfterglowTypography get afterglowType =>
      Theme.of(this).extension<AfterglowTypography>() ??
      AfterglowTypography.fromColors(afterglowColors);
}
