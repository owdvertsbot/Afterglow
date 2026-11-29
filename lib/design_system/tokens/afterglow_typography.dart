import 'package:material_ui/material_ui.dart';

import 'afterglow_colors.dart';

/// Contemporary Sans-Serif Typography Scale for Afterglow (*Ultraviolet Cinema*).
///
/// Uses bundled variable *Plus Jakarta Sans* across hero headlines, section
/// headers, cards, controls, and synopses—eliminating magazine serifs—paired
/// with *JetBrains Mono* / tabular figures for crisp episode codes, ratings,
/// and runtimes.
@immutable
class AfterglowTypography extends ThemeExtension<AfterglowTypography> {
  const AfterglowTypography({
    required this.displayTitle,
    required this.headlineScreen,
    required this.sectionTitle,
    required this.titleItem,
    required this.cardTitle,
    required this.subtitleOriginal,
    required this.bodyProse,
    required this.labelControl,
    required this.metaTabular,
    required this.microBadge,
  });

  static const String uiFamily = 'PlusJakartaSans';
  static const String tabularFamily = 'JetBrainsMono';

  /// `30sp` ExtraBold tight-tracked hero spotlight headline.
  final TextStyle displayTitle;

  /// `24sp` Bold top-level screen title.
  final TextStyle headlineScreen;

  /// `19sp` Bold horizontal rail & discovery section header.
  final TextStyle sectionTitle;

  /// `16sp` SemiBold list row & sheet header.
  final TextStyle titleItem;

  /// `15sp` Bold poster & landscape card title.
  final TextStyle cardTitle;

  /// `13.5sp` Medium secondary metadata (`2024  |  Sci-Fi · 2h 46m`).
  final TextStyle subtitleOriginal;

  /// `15sp` Regular comfortable synopsis prose.
  final TextStyle bodyProse;

  /// `13.5sp` SemiBold pill button, filter chip, and navigation label.
  final TextStyle labelControl;

  /// `12sp` SemiBold tabular monospace (`S02 · E05`, `4.7`, `68%`).
  final TextStyle metaTabular;

  /// `11sp` Bold wide-tracked premiere eyebrow & capsule badge.
  final TextStyle microBadge;

  factory AfterglowTypography.fromColors(AfterglowColors colors) {
    return AfterglowTypography(
      displayTitle: TextStyle(
        fontFamily: uiFamily,
        fontSize: 30,
        height: 36 / 30,
        fontWeight: FontWeight.w800,
        fontVariations: const <FontVariation>[FontVariation('wght', 800)],
        letterSpacing: -0.9,
        color: colors.textPrimary,
      ),
      headlineScreen: TextStyle(
        fontFamily: uiFamily,
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        fontVariations: const <FontVariation>[FontVariation('wght', 700)],
        letterSpacing: -0.55,
        color: colors.textPrimary,
      ),
      sectionTitle: TextStyle(
        fontFamily: uiFamily,
        fontSize: 19,
        height: 24 / 19,
        fontWeight: FontWeight.w700,
        fontVariations: const <FontVariation>[FontVariation('wght', 700)],
        letterSpacing: -0.35,
        color: colors.textPrimary,
      ),
      titleItem: TextStyle(
        fontFamily: uiFamily,
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        fontVariations: const <FontVariation>[FontVariation('wght', 600)],
        letterSpacing: -0.2,
        color: colors.textPrimary,
      ),
      cardTitle: TextStyle(
        fontFamily: uiFamily,
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w700,
        fontVariations: const <FontVariation>[FontVariation('wght', 700)],
        letterSpacing: -0.2,
        color: colors.textPrimary,
      ),
      subtitleOriginal: TextStyle(
        fontFamily: uiFamily,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w500,
        fontVariations: const <FontVariation>[FontVariation('wght', 500)],
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        color: colors.textSecondary,
      ),
      bodyProse: TextStyle(
        fontFamily: uiFamily,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        fontVariations: const <FontVariation>[FontVariation('wght', 400)],
        color: colors.textPrimary,
      ),
      labelControl: TextStyle(
        fontFamily: uiFamily,
        fontSize: 13.5,
        height: 18 / 13.5,
        fontWeight: FontWeight.w600,
        fontVariations: const <FontVariation>[FontVariation('wght', 600)],
        letterSpacing: -0.1,
        color: colors.textPrimary,
      ),
      metaTabular: TextStyle(
        fontFamily: tabularFamily,
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        fontVariations: const <FontVariation>[FontVariation('wght', 600)],
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
        letterSpacing: 0.2,
        color: colors.textSecondary,
      ),
      microBadge: TextStyle(
        fontFamily: uiFamily,
        fontSize: 11,
        height: 14 / 11,
        fontWeight: FontWeight.w700,
        fontVariations: const <FontVariation>[FontVariation('wght', 700)],
        letterSpacing: 1.4,
        color: colors.textSecondary,
      ),
    );
  }

  TextTheme toMaterialTextTheme() {
    return TextTheme(
      displaySmall: displayTitle,
      headlineMedium: headlineScreen,
      headlineSmall: sectionTitle,
      titleMedium: titleItem,
      titleSmall: cardTitle,
      bodyLarge: bodyProse,
      bodyMedium: subtitleOriginal,
      labelLarge: labelControl,
      labelMedium: metaTabular,
      labelSmall: microBadge,
    );
  }

  @override
  AfterglowTypography copyWith({
    TextStyle? displayTitle,
    TextStyle? headlineScreen,
    TextStyle? sectionTitle,
    TextStyle? titleItem,
    TextStyle? cardTitle,
    TextStyle? subtitleOriginal,
    TextStyle? bodyProse,
    TextStyle? labelControl,
    TextStyle? metaTabular,
    TextStyle? microBadge,
  }) {
    return AfterglowTypography(
      displayTitle: displayTitle ?? this.displayTitle,
      headlineScreen: headlineScreen ?? this.headlineScreen,
      sectionTitle: sectionTitle ?? this.sectionTitle,
      titleItem: titleItem ?? this.titleItem,
      cardTitle: cardTitle ?? this.cardTitle,
      subtitleOriginal: subtitleOriginal ?? this.subtitleOriginal,
      bodyProse: bodyProse ?? this.bodyProse,
      labelControl: labelControl ?? this.labelControl,
      metaTabular: metaTabular ?? this.metaTabular,
      microBadge: microBadge ?? this.microBadge,
    );
  }

  @override
  AfterglowTypography lerp(AfterglowTypography? other, double t) {
    if (other is! AfterglowTypography) {
      return this;
    }
    return AfterglowTypography(
      displayTitle: TextStyle.lerp(displayTitle, other.displayTitle, t)!,
      headlineScreen: TextStyle.lerp(headlineScreen, other.headlineScreen, t)!,
      sectionTitle: TextStyle.lerp(sectionTitle, other.sectionTitle, t)!,
      titleItem: TextStyle.lerp(titleItem, other.titleItem, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      subtitleOriginal: TextStyle.lerp(
        subtitleOriginal,
        other.subtitleOriginal,
        t,
      )!,
      bodyProse: TextStyle.lerp(bodyProse, other.bodyProse, t)!,
      labelControl: TextStyle.lerp(labelControl, other.labelControl, t)!,
      metaTabular: TextStyle.lerp(metaTabular, other.metaTabular, t)!,
      microBadge: TextStyle.lerp(microBadge, other.microBadge, t)!,
    );
  }
}
