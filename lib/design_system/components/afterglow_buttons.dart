import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_motion.dart';
import '../tokens/afterglow_spacing.dart';

/// Visual hierarchy variants for full-pill [AfterglowButton]s.
enum AfterglowButtonVariant {
  /// Vibrant Electric Iris pill CTA (`#8C52FF -> #6946FF` gradient).
  primaryCue,

  /// High-contrast Pearl pill CTA designed to pop off hero cinema backdrops.
  spotlightPearl,

  /// Translucent dark scrim pill for secondary actions over photography.
  frostedGlass,

  /// Soft surface pill for secondary in-page actions.
  tonal,

  /// Subtle specular hairline pill.
  outline,
}

/// Full-pill tactile button enforcing `>= 48x48dp` hit targets, `90ms` press
/// feedback, `2dp` keyboard focus ring, and `200%` text-scale resilience.
class AfterglowButton extends StatefulWidget {
  const AfterglowButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.variant = AfterglowButtonVariant.primaryCue,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final AfterglowButtonVariant variant;
  final String? semanticLabel;

  @override
  State<AfterglowButton> createState() => _AfterglowButtonState();
}

class _AfterglowButtonState extends State<AfterglowButton> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;

    final (
      Color bg,
      Color fg,
      Color? border,
      Gradient? gradient,
    ) = switch (widget.variant) {
      AfterglowButtonVariant.primaryCue => (
        colors.accentCue,
        colors.accentOnCue,
        null,
        colors.primaryIrisGradient,
      ),
      AfterglowButtonVariant.spotlightPearl => (
        colors.spotlightPill,
        colors.spotlightOnPill,
        null,
        null,
      ),
      AfterglowButtonVariant.frostedGlass => (
        const Color(0xB8141420),
        const Color(0xFFF6F6FB),
        const Color(0x33FFFFFF),
        null,
      ),
      AfterglowButtonVariant.tonal => (
        colors.surfaceSubtle,
        colors.textPrimary,
        colors.borderHairline,
        null,
      ),
      AfterglowButtonVariant.outline => (
        Colors.transparent,
        colors.textPrimary,
        colors.borderHairline,
        null,
      ),
    };

    final Color effectiveBg = !_enabled
        ? colors.surfaceSubtle
        : _hovered
        ? Color.alphaBlend(fg.withValues(alpha: 0.08), bg)
        : bg;
    final Color effectiveFg = !_enabled ? colors.textTertiary : fg;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool value) => setState(() => _focused = value),
        onShowHoverHighlight: (bool value) => setState(() => _hovered = value),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AfterglowSpacing.minTouchTarget,
              minHeight: AfterglowSpacing.minTouchTarget,
            ),
            child: AnimatedScale(
              scale: AfterglowMotion.resolvePressScale(
                context,
                pressed: _pressed,
              ),
              duration: AfterglowMotion.resolveDuration(
                context,
                AfterglowMotion.durationPress,
              ),
              curve: AfterglowMotion.curveStandard,
              child: AnimatedContainer(
                duration: AfterglowMotion.resolveDuration(
                  context,
                  AfterglowMotion.durationFast,
                ),
                curve: AfterglowMotion.curveStandard,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: _enabled && gradient != null ? null : effectiveBg,
                  gradient: _enabled ? gradient : null,
                  borderRadius: BorderRadius.circular(
                    AfterglowSpacing.radiusPill,
                  ),
                  border: _focused
                      ? Border.all(
                          color: colors.focusRing,
                          width: AfterglowSpacing.focusRingWidth,
                        )
                      : (border != null
                            ? Border.all(
                                color: border,
                                width: AfterglowSpacing.hairlineWidth,
                              )
                            : null),
                  boxShadow:
                      _enabled &&
                          widget.variant == AfterglowButtonVariant.primaryCue
                      ? <BoxShadow>[
                          BoxShadow(
                            color: colors.accentCue.withValues(alpha: 0.22),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    if (widget.icon != null) ...<Widget>[
                      Icon(widget.icon, size: 18, color: effectiveFg),
                      const SizedBox(width: AfterglowSpacing.xs),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.afterglowType.labelControl.copyWith(
                          color: effectiveFg,
                        ),
                      ),
                    ),
                    if (widget.trailingIcon != null) ...<Widget>[
                      const SizedBox(width: 4),
                      Icon(widget.trailingIcon, size: 17, color: effectiveFg),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sleek horizontal filter pill communicating active state through high-contrast
/// neutral spotlight contrast (`#F6F6FA` Dark / `#111118` Light) and an explicit
/// leading check icon (never colour alone), while maintaining a `48dp` hit target.
class AfterglowFilterChip extends StatefulWidget {
  const AfterglowFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.leadingIcon,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool>? onSelected;
  final IconData? leadingIcon;

  @override
  State<AfterglowFilterChip> createState() => _AfterglowFilterChipState();
}

class _AfterglowFilterChipState extends State<AfterglowFilterChip> {
  bool _focused = false;
  bool _hovered = false;

  bool get _enabled => widget.onSelected != null;

  void _trigger() {
    widget.onSelected?.call(!widget.selected);
  }

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final Color pillBg = widget.selected
        ? colors.spotlightPill
        : (_enabled && _hovered ? colors.surfaceCard : colors.surfaceSubtle);
    final Color pillFg = !_enabled
        ? colors.textTertiary.withValues(alpha: 0.42)
        : (widget.selected ? colors.spotlightOnPill : colors.textSecondary);

    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: _enabled,
      label: widget.label,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              _trigger();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _enabled ? _trigger : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AfterglowSpacing.minTouchTarget,
              minHeight: AfterglowSpacing.minTouchTarget,
            ),
            child: Center(
              widthFactor: 1.0,
              child: AnimatedContainer(
                duration: AfterglowMotion.resolveDuration(
                  context,
                  AfterglowMotion.durationFast,
                ),
                curve: AfterglowMotion.curveStandard,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(
                    AfterglowSpacing.radiusPill,
                  ),
                  border: _focused
                      ? Border.all(
                          color: colors.focusRing,
                          width: AfterglowSpacing.focusRingWidth,
                        )
                      : (!widget.selected
                            ? Border.all(
                                color: colors.borderHairline,
                                width: AfterglowSpacing.hairlineWidth,
                              )
                            : null),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (widget.selected) ...<Widget>[
                      Icon(Icons.check_rounded, size: 14, color: pillFg),
                      const SizedBox(width: 5),
                    ] else if (widget.leadingIcon != null) ...<Widget>[
                      Icon(widget.leadingIcon, size: 14, color: pillFg),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        widget.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.afterglowType.labelControl.copyWith(
                          color: pillFg,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Accessible circular icon button guaranteeing a `48x48dp` interactive hit
/// area with restrained neutral-glass chrome.
class AfterglowIconButton extends StatefulWidget {
  const AfterglowIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.isActive = false,
    this.isFrostedOnMedia = false,
    this.activeColor,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool isActive;
  final bool isFrostedOnMedia;
  final Color? activeColor;

  @override
  State<AfterglowIconButton> createState() => _AfterglowIconButtonState();
}

class _AfterglowIconButtonState extends State<AfterglowIconButton> {
  bool _focused = false;
  bool _hovered = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final Color iconColor = !_enabled
        ? colors.textTertiary
        : widget.isActive
        ? (widget.activeColor ??
              (widget.isFrostedOnMedia
                  ? const Color(0xFFFFFFFF)
                  : colors.spotlightOnPill))
        : (widget.isFrostedOnMedia
              ? const Color(0xFFF6F6FB)
              : colors.textPrimary);

    final Color surfaceColor = widget.isActive
        ? (widget.activeColor != null
              ? colors.surfaceSubtle
              : colors.spotlightPill)
        : widget.isFrostedOnMedia
        ? const Color(0xAD10101A)
        : (_hovered ? colors.surfaceCard : colors.surfaceSubtle);

    return Semantics(
      button: true,
      selected: widget.isActive,
      enabled: _enabled,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: _enabled,
          mouseCursor: _enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: _enabled
                ? () => setState(() => _pressed = false)
                : null,
            child: SizedBox(
              width: AfterglowSpacing.minTouchTarget,
              height: AfterglowSpacing.minTouchTarget,
              child: Center(
                child: AnimatedScale(
                  scale: AfterglowMotion.resolvePressScale(
                    context,
                    pressed: _pressed,
                  ),
                  duration: AfterglowMotion.resolveDuration(
                    context,
                    AfterglowMotion.durationPress,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      shape: BoxShape.circle,
                      border: _focused
                          ? Border.all(
                              color: colors.focusRing,
                              width: AfterglowSpacing.focusRingWidth,
                            )
                          : (!widget.isActive
                                ? Border.all(
                                    color: widget.isFrostedOnMedia
                                        ? const Color(0x2EFFFFFF)
                                        : colors.borderHairline,
                                    width: AfterglowSpacing.hairlineWidth,
                                  )
                                : null),
                    ),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(widget.icon, size: 18, color: iconColor),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Top-right personal Profile avatar button enforcing a `48x48dp` interactive
/// touch target, `2dp` keyboard focus ring, and subtle Royal Iris ring accent.
class AfterglowAvatarButton extends StatefulWidget {
  const AfterglowAvatarButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
    this.initials = 'AG',
    this.isActive = false,
  });

  final String semanticLabel;
  final VoidCallback? onPressed;
  final String initials;
  final bool isActive;

  @override
  State<AfterglowAvatarButton> createState() => _AfterglowAvatarButtonState();
}

class _AfterglowAvatarButtonState extends State<AfterglowAvatarButton> {
  bool _focused = false;
  bool _hovered = false;
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final Color fill = widget.isActive
        ? colors.spotlightPill
        : (_hovered ? colors.surfaceSheet : colors.surfaceCard);
    final Color fg = widget.isActive
        ? colors.spotlightOnPill
        : colors.textPrimary;

    return Semantics(
      button: true,
      selected: widget.isActive,
      enabled: _enabled,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: Tooltip(
        message: widget.semanticLabel,
        child: FocusableActionDetector(
          enabled: _enabled,
          mouseCursor: _enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (bool v) => setState(() => _focused = v),
          onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
          actions: <Type, Action<Intent>>{
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onPressed?.call();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onPressed,
            onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
            onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
            onTapCancel: _enabled
                ? () => setState(() => _pressed = false)
                : null,
            child: SizedBox(
              width: AfterglowSpacing.minTouchTarget,
              height: AfterglowSpacing.minTouchTarget,
              child: Center(
                child: AnimatedScale(
                  scale: AfterglowMotion.resolvePressScale(
                    context,
                    pressed: _pressed,
                  ),
                  duration: AfterglowMotion.resolveDuration(
                    context,
                    AfterglowMotion.durationPress,
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: widget.isActive
                          ? null
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: <Color>[
                                colors.accentCue.withValues(alpha: 0.75),
                                colors.borderHairline,
                              ],
                            ),
                      border: _focused
                          ? Border.all(
                              color: colors.focusRing,
                              width: AfterglowSpacing.focusRingWidth,
                            )
                          : null,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(1.5),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: fill,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(
                          width: 33,
                          height: 33,
                          child: Center(
                            child: Text(
                              widget.initials,
                              maxLines: 1,
                              textScaler: TextScaler.noScaling,
                              style: context.afterglowType.microBadge.copyWith(
                                fontSize: 11,
                                letterSpacing: 0.4,
                                color: fg,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
