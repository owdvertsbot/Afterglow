import 'package:material_ui/material_ui.dart';

/// Private Tier-1 primitive palette for Afterglow (*Night Premiere* Dark &
/// *Daylight Iris* Light).
///
/// Balances 90% neutral obsidian / porcelain surfaces, smoked glass, and crisp
/// pearl contrast with 10% disciplined royal-ultraviolet atmosphere so film,
/// series, and anime photography never competes with loud UI chrome.
abstract final class _AfterglowPrimitives {
  // Night Premiere (Dark) neutral obsidian & smoked-slate surfaces
  static const Color darkCanvas = Color(0xFF0A0A0E);
  static const Color darkSubtle = Color(0xFF121218);
  static const Color darkCard = Color(0xFF16161E);
  static const Color darkSheet = Color(0xFF1E1E28);
  static const Color darkGlass = Color(0xEB15151E);
  static const Color darkAmbientCrown = Color(0x522A1B63);
  static const Color darkAmbientMid = Color(0x1F171033);

  // Daylight Iris (Light) crisp porcelain & pure white card surfaces
  static const Color lightCanvas = Color(0xFFF6F6FA);
  static const Color lightSubtle = Color(0xFFECECF3);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSheet = Color(0xFFF2F2F8);
  static const Color lightGlass = Color(0xF7FFFFFF);
  static const Color lightAmbientCrown = Color(0x7AE4DFFF);
  static const Color lightAmbientMid = Color(0x2EEFEBFF);

  // High-contrast text hierarchy (WCAG 2.2 AAA primary/secondary, AA+ tertiary)
  static const Color darkTextPrimary = Color(0xFFF6F6FA);
  static const Color darkTextSecondary = Color(0xFFB3B3C4);
  static const Color darkTextTertiary = Color(0xFF9090A4);

  static const Color lightTextPrimary = Color(0xFF111118);
  static const Color lightTextSecondary = Color(0xFF454556);
  static const Color lightTextTertiary = Color(0xFF5B5B6E);

  // Disciplined Royal Ultraviolet brand accent (used selectively, never spammed)
  static const Color irisDarkPrimary = Color(0xFF5E3BEE);
  static const Color irisDarkGradientEnd = Color(0xFF7755F6);
  static const Color irisDarkHighlight = Color(0xFFB2A1FF);
  static const Color irisDarkSoftTint = Color(0x1F7755F6);

  static const Color irisLightPrimary = Color(0xFF502EE6);
  static const Color irisLightGradientEnd = Color(0xFF6846F5);
  static const Color irisLightHighlight = Color(0xFF4B29DE);
  static const Color irisLightSoftTint = Color(0x14502EE6);

  static const Color pureWhite = Color(0xFFFFFFFF);

  // Crisp neutral high-contrast Primary / Spotlight Pill CTAs
  static const Color pearlPillDark = Color(0xFFF6F6FA);
  static const Color obsidianInkOnPearl = Color(0xFF0C0C12);

  // Cinema Gold ratings & Mint completion
  static const Color goldDark = Color(0xFFFFC44D);
  static const Color goldLight = Color(0xFF965E00);
  static const Color starGlyphGold = Color(0xFFFFB830);

  static const Color mintDark = Color(0xFF34D997);
  static const Color mintLight = Color(0xFF0E7850);

  static const Color warningDark = Color(0xFFFFB03A);
  static const Color warningLight = Color(0xFF995C00);

  static const Color dangerDark = Color(0xFFFF6B7A);
  static const Color dangerLight = Color(0xFFC8233C);

  // Architectural card & glass edges (subtle 1px definition in both themes)
  static const Color hairlineDark = Color(0x1CFFFFFF);
  static const Color hairlineLight = Color(0x17111118);

  static const Color focusDark = Color(0xFFC4B5FF);
  static const Color focusLight = Color(0xFF502EE6);
}

/// Semantic colour roles for Afterglow (*Night Premiere* & *Daylight Iris*).
@immutable
class AfterglowColors extends ThemeExtension<AfterglowColors> {
  const AfterglowColors({
    required this.brightness,
    required this.surfaceCanvas,
    required this.surfaceSubtle,
    required this.surfaceCard,
    required this.surfaceSheet,
    required this.surfaceGlass,
    required this.ambientGlowTop,
    required this.ambientGlowMid,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accentCue,
    required this.accentGradientEnd,
    required this.accentOnCue,
    required this.accentHighlight,
    required this.accentSoftTint,
    required this.spotlightPill,
    required this.spotlightOnPill,
    required this.ratingStar,
    required this.ratingStarIcon,
    required this.statusCompleted,
    required this.statusWarning,
    required this.statusDanger,
    required this.borderHairline,
    required this.focusRing,
  });

  final Brightness brightness;
  final Color surfaceCanvas;
  final Color surfaceSubtle;
  final Color surfaceCard;
  final Color surfaceSheet;
  final Color surfaceGlass;
  final Color ambientGlowTop;
  final Color ambientGlowMid;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  /// Selective Royal Ultraviolet brand role (`>= 5.8:1` with [accentOnCue]).
  final Color accentCue;
  final Color accentGradientEnd;
  final Color accentOnCue;

  /// Subtle iris highlight for brand badges and focus accents (`>= 6.8:1`).
  final Color accentHighlight;
  final Color accentSoftTint;

  /// High-contrast neutral pill CTA pair (`#F6F6FA`/`#0C0C12` Dark,
  /// `#111118`/`#FFFFFF` Light) that never clashes with poster photography.
  final Color spotlightPill;
  final Color spotlightOnPill;

  final Color ratingStar;
  final Color ratingStarIcon;
  final Color statusCompleted;
  final Color statusWarning;
  final Color statusDanger;
  final Color borderHairline;
  final Color focusRing;

  LinearGradient get primaryIrisGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: <Color>[accentGradientEnd, accentCue],
  );

  /// *Night Premiere* — Deep neutral obsidian with subtle ultraviolet crown glow.
  static const AfterglowColors dark = AfterglowColors(
    brightness: Brightness.dark,
    surfaceCanvas: _AfterglowPrimitives.darkCanvas,
    surfaceSubtle: _AfterglowPrimitives.darkSubtle,
    surfaceCard: _AfterglowPrimitives.darkCard,
    surfaceSheet: _AfterglowPrimitives.darkSheet,
    surfaceGlass: _AfterglowPrimitives.darkGlass,
    ambientGlowTop: _AfterglowPrimitives.darkAmbientCrown,
    ambientGlowMid: _AfterglowPrimitives.darkAmbientMid,
    textPrimary: _AfterglowPrimitives.darkTextPrimary,
    textSecondary: _AfterglowPrimitives.darkTextSecondary,
    textTertiary: _AfterglowPrimitives.darkTextTertiary,
    accentCue: _AfterglowPrimitives.irisDarkPrimary,
    accentGradientEnd: _AfterglowPrimitives.irisDarkGradientEnd,
    accentOnCue: _AfterglowPrimitives.pureWhite,
    accentHighlight: _AfterglowPrimitives.irisDarkHighlight,
    accentSoftTint: _AfterglowPrimitives.irisDarkSoftTint,
    spotlightPill: _AfterglowPrimitives.pearlPillDark,
    spotlightOnPill: _AfterglowPrimitives.obsidianInkOnPearl,
    ratingStar: _AfterglowPrimitives.goldDark,
    ratingStarIcon: _AfterglowPrimitives.starGlyphGold,
    statusCompleted: _AfterglowPrimitives.mintDark,
    statusWarning: _AfterglowPrimitives.warningDark,
    statusDanger: _AfterglowPrimitives.dangerDark,
    borderHairline: _AfterglowPrimitives.hairlineDark,
    focusRing: _AfterglowPrimitives.focusDark,
  );

  /// *Daylight Iris* — Crisp porcelain canvas with defined card edges & soft aura.
  static const AfterglowColors light = AfterglowColors(
    brightness: Brightness.light,
    surfaceCanvas: _AfterglowPrimitives.lightCanvas,
    surfaceSubtle: _AfterglowPrimitives.lightSubtle,
    surfaceCard: _AfterglowPrimitives.lightCard,
    surfaceSheet: _AfterglowPrimitives.lightSheet,
    surfaceGlass: _AfterglowPrimitives.lightGlass,
    ambientGlowTop: _AfterglowPrimitives.lightAmbientCrown,
    ambientGlowMid: _AfterglowPrimitives.lightAmbientMid,
    textPrimary: _AfterglowPrimitives.lightTextPrimary,
    textSecondary: _AfterglowPrimitives.lightTextSecondary,
    textTertiary: _AfterglowPrimitives.lightTextTertiary,
    accentCue: _AfterglowPrimitives.irisLightPrimary,
    accentGradientEnd: _AfterglowPrimitives.irisLightGradientEnd,
    accentOnCue: _AfterglowPrimitives.pureWhite,
    accentHighlight: _AfterglowPrimitives.irisLightHighlight,
    accentSoftTint: _AfterglowPrimitives.irisLightSoftTint,
    spotlightPill: _AfterglowPrimitives.lightTextPrimary,
    spotlightOnPill: _AfterglowPrimitives.pureWhite,
    ratingStar: _AfterglowPrimitives.goldLight,
    ratingStarIcon: _AfterglowPrimitives.starGlyphGold,
    statusCompleted: _AfterglowPrimitives.mintLight,
    statusWarning: _AfterglowPrimitives.warningLight,
    statusDanger: _AfterglowPrimitives.dangerLight,
    borderHairline: _AfterglowPrimitives.hairlineLight,
    focusRing: _AfterglowPrimitives.focusLight,
  );

  @override
  AfterglowColors copyWith({
    Brightness? brightness,
    Color? surfaceCanvas,
    Color? surfaceSubtle,
    Color? surfaceCard,
    Color? surfaceSheet,
    Color? surfaceGlass,
    Color? ambientGlowTop,
    Color? ambientGlowMid,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accentCue,
    Color? accentGradientEnd,
    Color? accentOnCue,
    Color? accentHighlight,
    Color? accentSoftTint,
    Color? spotlightPill,
    Color? spotlightOnPill,
    Color? ratingStar,
    Color? ratingStarIcon,
    Color? statusCompleted,
    Color? statusWarning,
    Color? statusDanger,
    Color? borderHairline,
    Color? focusRing,
  }) {
    return AfterglowColors(
      brightness: brightness ?? this.brightness,
      surfaceCanvas: surfaceCanvas ?? this.surfaceCanvas,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      surfaceCard: surfaceCard ?? this.surfaceCard,
      surfaceSheet: surfaceSheet ?? this.surfaceSheet,
      surfaceGlass: surfaceGlass ?? this.surfaceGlass,
      ambientGlowTop: ambientGlowTop ?? this.ambientGlowTop,
      ambientGlowMid: ambientGlowMid ?? this.ambientGlowMid,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accentCue: accentCue ?? this.accentCue,
      accentGradientEnd: accentGradientEnd ?? this.accentGradientEnd,
      accentOnCue: accentOnCue ?? this.accentOnCue,
      accentHighlight: accentHighlight ?? this.accentHighlight,
      accentSoftTint: accentSoftTint ?? this.accentSoftTint,
      spotlightPill: spotlightPill ?? this.spotlightPill,
      spotlightOnPill: spotlightOnPill ?? this.spotlightOnPill,
      ratingStar: ratingStar ?? this.ratingStar,
      ratingStarIcon: ratingStarIcon ?? this.ratingStarIcon,
      statusCompleted: statusCompleted ?? this.statusCompleted,
      statusWarning: statusWarning ?? this.statusWarning,
      statusDanger: statusDanger ?? this.statusDanger,
      borderHairline: borderHairline ?? this.borderHairline,
      focusRing: focusRing ?? this.focusRing,
    );
  }

  @override
  AfterglowColors lerp(AfterglowColors? other, double t) {
    if (other is! AfterglowColors) {
      return this;
    }
    return AfterglowColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      surfaceCanvas: Color.lerp(surfaceCanvas, other.surfaceCanvas, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      surfaceCard: Color.lerp(surfaceCard, other.surfaceCard, t)!,
      surfaceSheet: Color.lerp(surfaceSheet, other.surfaceSheet, t)!,
      surfaceGlass: Color.lerp(surfaceGlass, other.surfaceGlass, t)!,
      ambientGlowTop: Color.lerp(ambientGlowTop, other.ambientGlowTop, t)!,
      ambientGlowMid: Color.lerp(ambientGlowMid, other.ambientGlowMid, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      accentCue: Color.lerp(accentCue, other.accentCue, t)!,
      accentGradientEnd: Color.lerp(
        accentGradientEnd,
        other.accentGradientEnd,
        t,
      )!,
      accentOnCue: Color.lerp(accentOnCue, other.accentOnCue, t)!,
      accentHighlight: Color.lerp(accentHighlight, other.accentHighlight, t)!,
      accentSoftTint: Color.lerp(accentSoftTint, other.accentSoftTint, t)!,
      spotlightPill: Color.lerp(spotlightPill, other.spotlightPill, t)!,
      spotlightOnPill: Color.lerp(spotlightOnPill, other.spotlightOnPill, t)!,
      ratingStar: Color.lerp(ratingStar, other.ratingStar, t)!,
      ratingStarIcon: Color.lerp(ratingStarIcon, other.ratingStarIcon, t)!,
      statusCompleted: Color.lerp(statusCompleted, other.statusCompleted, t)!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      statusDanger: Color.lerp(statusDanger, other.statusDanger, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AfterglowColors &&
        other.brightness == brightness &&
        other.surfaceCanvas == surfaceCanvas &&
        other.surfaceSubtle == surfaceSubtle &&
        other.surfaceCard == surfaceCard &&
        other.surfaceSheet == surfaceSheet &&
        other.surfaceGlass == surfaceGlass &&
        other.ambientGlowTop == ambientGlowTop &&
        other.ambientGlowMid == ambientGlowMid &&
        other.textPrimary == textPrimary &&
        other.textSecondary == textSecondary &&
        other.textTertiary == textTertiary &&
        other.accentCue == accentCue &&
        other.accentGradientEnd == accentGradientEnd &&
        other.accentOnCue == accentOnCue &&
        other.accentHighlight == accentHighlight &&
        other.accentSoftTint == accentSoftTint &&
        other.spotlightPill == spotlightPill &&
        other.spotlightOnPill == spotlightOnPill &&
        other.ratingStar == ratingStar &&
        other.ratingStarIcon == ratingStarIcon &&
        other.statusCompleted == statusCompleted &&
        other.statusWarning == statusWarning &&
        other.statusDanger == statusDanger &&
        other.borderHairline == borderHairline &&
        other.focusRing == focusRing;
  }

  @override
  int get hashCode => Object.hashAll(<Object>[
    brightness,
    surfaceCanvas,
    surfaceSubtle,
    surfaceCard,
    surfaceSheet,
    surfaceGlass,
    ambientGlowTop,
    ambientGlowMid,
    textPrimary,
    textSecondary,
    textTertiary,
    accentCue,
    accentGradientEnd,
    accentOnCue,
    accentHighlight,
    accentSoftTint,
    spotlightPill,
    spotlightOnPill,
    ratingStar,
    ratingStarIcon,
    statusCompleted,
    statusWarning,
    statusDanger,
    borderHairline,
    focusRing,
  ]);
}
