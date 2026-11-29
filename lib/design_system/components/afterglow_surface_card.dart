import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_spacing.dart';

/// Tone variants for [AfterglowSurfaceCard].
enum AfterglowSurfaceTone {
  /// Elevated Midnight Slate (`#171722` Dark) / Crisp White (`#FFFFFF` Light).
  card,

  /// Interactive recessed surface (`#13131C` Dark / `#EEEEF6` Light).
  subtle,

  /// Floating sheet / dialog surface (`#20202E` Dark / `#F3F2FA` Light).
  sheet,

  /// Soft iris-tinted highlight container.
  irisTint,
}

/// Atmospheric top-of-screen ultraviolet crown glow that dissolves smoothly
/// into [AfterglowColors.surfaceCanvas], giving Afterglow its signature
/// ambient theatre aura without tinting cards lower down the scroll.
class AfterglowAmbientStage extends StatelessWidget {
  const AfterglowAmbientStage({
    super.key,
    required this.child,
    this.glowHeight = 380,
  });

  final Widget child;
  final double glowHeight;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    return ColoredBox(
      color: colors.surfaceCanvas,
      child: Stack(
        fit: StackFit.passthrough,
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: glowHeight,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0.0, -1.05),
                    radius: 1.25,
                    colors: <Color>[
                      colors.ambientGlowTop,
                      colors.ambientGlowMid,
                      colors.surfaceCanvas.withValues(alpha: 0.0),
                    ],
                    stops: const <double>[0.0, 0.52, 1.0],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// District-inspired centered uppercase premiere divider flanked by subtle
/// fading gradient wings (`──────  FEATURED TONIGHT  ──────`).
class AfterglowPremiereDivider extends StatelessWidget {
  const AfterglowPremiereDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final Color lineAccent = colors.accentHighlight.withValues(alpha: 0.36);

    return Row(
      children: <Widget>[
        Expanded(
          child: SizedBox(
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    colors.surfaceCanvas.withValues(alpha: 0.0),
                    lineAccent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AfterglowSpacing.sm),
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.afterglowType.microBadge.copyWith(
              color: colors.textSecondary,
              letterSpacing: 2.0,
            ),
          ),
        ),
        Expanded(
          child: SizedBox(
            height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    lineAccent,
                    colors.surfaceCanvas.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Bold contemporary horizontal-rail & discovery section header with optional
/// subtitle and accessible `"See all ›"` trigger.
class AfterglowSectionHeader extends StatelessWidget {
  const AfterglowSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onActionTap,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool hasAction = actionLabel != null && onActionTap != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.afterglowType.sectionTitle,
              ),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.afterglowType.subtitleOriginal,
                ),
              ],
            ],
          ),
        ),
        if (hasAction) ...<Widget>[
          const SizedBox(width: AfterglowSpacing.xs),
          Semantics(
            button: true,
            label: '${actionLabel!} $title',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onActionTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AfterglowSpacing.minTouchTarget,
                  minHeight: AfterglowSpacing.minTouchTarget,
                ),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AfterglowSpacing.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          actionLabel!,
                          style: context.afterglowType.labelControl.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Architectural surface container with subtle `1px` [AfterglowColors.borderHairline]
/// definition and soft ambient depth in Light mode so cards remain crisp on both
/// `#0A0A0E` obsidian and `#F6F6FA` porcelain canvases.
class AfterglowSurfaceCard extends StatelessWidget {
  const AfterglowSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AfterglowSpacing.md),
    this.tone = AfterglowSurfaceTone.card,
    this.borderRadius = AfterglowSpacing.radiusCard,
    this.showSpecularRim = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final AfterglowSurfaceTone tone;
  final double borderRadius;
  final bool showSpecularRim;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isLight = colors.brightness == Brightness.light;
    final Color background = switch (tone) {
      AfterglowSurfaceTone.card => colors.surfaceCard,
      AfterglowSurfaceTone.subtle => colors.surfaceSubtle,
      AfterglowSurfaceTone.sheet => colors.surfaceSheet,
      AfterglowSurfaceTone.irisTint => Color.alphaBlend(
        colors.accentSoftTint,
        colors.surfaceCard,
      ),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(borderRadius),
        border: showSpecularRim
            ? Border.all(
                color: colors.borderHairline,
                width: AfterglowSpacing.hairlineWidth,
              )
            : null,
        boxShadow: isLight && tone == AfterglowSurfaceTone.card
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0D111118),
                  blurRadius: 16,
                  offset: Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// Sleek capsule metadata pill (`S02 · E05`, `MOVIE`, `90% COMPLETE`, etc.).
///
/// Defaults to quiet neutral tonal chrome so film photography owns the colour
/// budget; set [isBrandAccent] to `true` only for explicit brand callouts.
class AfterglowBadge extends StatelessWidget {
  const AfterglowBadge({
    super.key,
    required this.label,
    this.icon,
    this.foregroundColor,
    this.backgroundColor,
    this.borderColor,
    this.isFrostedOnMedia = false,
    this.isBrandAccent = false,
  });

  final String label;
  final IconData? icon;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool isFrostedOnMedia;
  final bool isBrandAccent;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final Color resolvedBg = isFrostedOnMedia
        ? const Color(0xC20D0D14)
        : (backgroundColor ??
              (isBrandAccent ? colors.accentSoftTint : colors.surfaceSubtle));
    final Color resolvedFg = isFrostedOnMedia
        ? const Color(0xFFF6F6FB)
        : (foregroundColor ??
              (isBrandAccent ? colors.accentHighlight : colors.textSecondary));
    final Color resolvedBorder =
        borderColor ??
        (isFrostedOnMedia ? const Color(0x28FFFFFF) : colors.borderHairline);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusPill),
        border: Border.all(
          color: resolvedBorder,
          width: AfterglowSpacing.hairlineWidth,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 12, color: resolvedFg),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.afterglowType.microBadge.copyWith(
                  letterSpacing: 0.7,
                  color: resolvedFg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
