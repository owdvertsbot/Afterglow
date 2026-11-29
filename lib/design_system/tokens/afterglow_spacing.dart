/// Adaptive viewport layout classes across Android phones, foldables, tablets,
/// and Web/Desktop windows.
enum AfterglowLayoutSize {
  /// `< 600dp` — Compact phones (Floating Stadium Pill Dock).
  compact,

  /// `600dp .. 1024dp` — Foldables & Tablets (Left Capsule Navigation Rail).
  medium,

  /// `> 1024dp` — Desktop & Wide Web (Persistent Navigation Sidebar).
  expanded,
}

/// 4dp Spatial Grid, Generous Modern Radii, Touch Targets & Breakpoints.
abstract final class AfterglowSpacing {
  // 4dp spatial scale
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Rail & grid rhythm
  static const double railItemGap = 14.0;
  static const double posterGridGapHorizontal = 14.0;
  static const double posterGridGapVertical = 18.0;

  // Accessibility & layout invariants
  static const double minTouchTarget = 48.0;
  static const double floatingDockClearance = 104.0;
  static const double maxProseWidth = 640.0;
  static const double maxContentWidth = 1360.0;
  static const double hairlineWidth = 1.0;
  static const double focusRingWidth = 2.0;

  // Smooth modern consumer-entertainment border radii
  static const double radiusPosterGrid = 16.0;
  static const double radiusPosterHero = 24.0;
  static const double radiusCard = 18.0;
  static const double radiusCompactTile = 14.0;
  static const double radiusControl = 14.0;
  static const double radiusPill = 999.0;
  static const double radiusSheet = 24.0;

  // Responsive viewport breakpoints
  static const double compactMaxWidth = 600.0;
  static const double mediumMaxWidth = 1024.0;

  static AfterglowLayoutSize layoutSizeForWidth(double width) {
    if (width < compactMaxWidth) {
      return AfterglowLayoutSize.compact;
    }
    if (width <= mediumMaxWidth) {
      return AfterglowLayoutSize.medium;
    }
    return AfterglowLayoutSize.expanded;
  }

  static double screenGutterForWidth(double width) {
    return switch (layoutSizeForWidth(width)) {
      AfterglowLayoutSize.compact => md,
      AfterglowLayoutSize.medium => lg,
      AfterglowLayoutSize.expanded => xl,
    };
  }
}
