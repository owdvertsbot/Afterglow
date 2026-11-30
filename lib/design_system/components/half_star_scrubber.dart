import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/domain/half_star_rating.dart';
import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_motion.dart';
import '../tokens/afterglow_spacing.dart';

/// Interactive `0.5–5.0★` half-star scrubber for Afterglow (*Ultraviolet Cinema*).
///
/// Supports:
/// - Smooth horizontal touch/pointer scrubbing across `0.5★` steps (`1..10`)
///   with restrained haptic ticks only when the step changes, separating live
///   drag preview ([onChanged]) from committed persistence ([onChangeCommitted])
///   so rapid drags never emit intermediate confirmation banners or snap back
///   while async SQLite writes complete (`H-1`).
/// - Direct left/right half-star tap selection (re-tapping the exact active
///   rating clears it when [allowClear] is `true`).
/// - Explicit accessible `Clear` button (`>= 48×48dp`) so clearing never relies
///   solely on hidden re-tap knowledge.
/// - Keyboard `ArrowLeft` / `ArrowRight` / `Backspace` navigation with a `2dp`
///   focus ring and screen-reader `Semantics(slider: true)` announcements.
class HalfStarScrubber extends StatefulWidget {
  const HalfStarScrubber({
    super.key,
    required this.rating,
    this.onChanged,
    this.onChangeCommitted,
    this.semanticLabel = 'Personal rating',
    this.allowClear = true,
    this.compact = false,
    this.focusNode,
  });

  final HalfStarRating? rating;

  /// Fired immediately during live drag preview and discrete changes (ideal for
  /// local form state such as `WatchLogSheet`).
  final ValueChanged<HalfStarRating?>? onChanged;

  /// Fired once when the user finishes an interaction (finger lift at the end
  /// of a drag, half-star tap, `Clear` tap, keyboard step, or screen-reader
  /// slider action). Ideal for persisted SQLite mutations & confirmation
  /// banners (`H-1`).
  final ValueChanged<HalfStarRating?>? onChangeCommitted;

  final String semanticLabel;
  final bool allowClear;
  final bool compact;
  final FocusNode? focusNode;

  @override
  State<HalfStarScrubber> createState() => _HalfStarScrubberState();
}

class _HalfStarScrubberState extends State<HalfStarScrubber> {
  bool _focused = false;
  bool _scrubbing = false;
  int? _previewSteps;
  bool _hasOptimisticCommit = false;
  HalfStarRating? _optimisticCommittedRating;

  bool get _enabled =>
      widget.onChanged != null || widget.onChangeCommitted != null;

  HalfStarRating? get _committedOrPropRating =>
      _hasOptimisticCommit ? _optimisticCommittedRating : widget.rating;

  HalfStarRating? get _effectiveRating => _previewSteps != null
      ? HalfStarRating.tryFromSteps(_previewSteps)
      : _committedOrPropRating;

  @override
  void didUpdateWidget(covariant HalfStarScrubber oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.rating != oldWidget.rating) {
      if (_hasOptimisticCommit && widget.rating == _optimisticCommittedRating) {
        _hasOptimisticCommit = false;
      } else if (!_scrubbing && !_hasOptimisticCommit) {
        _optimisticCommittedRating = widget.rating;
      } else if (_hasOptimisticCommit && widget.onChangeCommitted == null) {
        _hasOptimisticCommit = false;
      }
    }
  }

  int _stepsForDx(double dx, double totalWidth) {
    if (totalWidth <= 0) {
      return 1;
    }
    final double ratio = (dx / totalWidth).clamp(0.0, 1.0);
    final int rawSteps = (ratio * HalfStarRating.maxSteps).ceil();
    return rawSteps.clamp(HalfStarRating.minSteps, HalfStarRating.maxSteps);
  }

  void _commitDiscrete(HalfStarRating? next) {
    setState(() {
      _previewSteps = null;
      _scrubbing = false;
      if (widget.onChangeCommitted != null) {
        _hasOptimisticCommit = true;
        _optimisticCommittedRating = next;
      }
    });
    widget.onChanged?.call(next);
    widget.onChangeCommitted?.call(next);
  }

  void _updateScrubPosition(double dx, double totalWidth) {
    if (!_enabled) {
      return;
    }
    final int nextSteps = _stepsForDx(dx, totalWidth);
    final int? currentSteps = _previewSteps ?? _committedOrPropRating?.steps;
    setState(() {
      _previewSteps = nextSteps;
    });
    if (nextSteps != currentSteps) {
      HapticFeedback.selectionClick();
      widget.onChanged?.call(HalfStarRating.fromSteps(nextSteps));
    }
  }

  void _finishScrub() {
    if (!_enabled) {
      return;
    }
    final int? finalSteps = _previewSteps;
    if (finalSteps == null) {
      setState(() => _scrubbing = false);
      return;
    }
    final HalfStarRating committed = HalfStarRating.fromSteps(finalSteps);
    setState(() {
      _scrubbing = false;
      _previewSteps = null;
      if (widget.onChangeCommitted != null) {
        _hasOptimisticCommit = true;
        _optimisticCommittedRating = committed;
      }
    });
    widget.onChangeCommitted?.call(committed);
  }

  void _cancelScrub() {
    if (!_enabled) {
      return;
    }
    setState(() {
      _scrubbing = false;
      _previewSteps = null;
    });
  }

  void _handleTapAt(double dx, double totalWidth) {
    if (!_enabled) {
      return;
    }
    final int tappedSteps = _stepsForDx(dx, totalWidth);
    HapticFeedback.selectionClick();
    final HalfStarRating? current = _committedOrPropRating;
    if (widget.allowClear && current?.steps == tappedSteps) {
      _commitDiscrete(null);
      return;
    }
    _commitDiscrete(HalfStarRating.fromSteps(tappedSteps));
  }

  void _incrementStep() {
    if (!_enabled) {
      return;
    }
    final HalfStarRating? current = _committedOrPropRating;
    final HalfStarRating next = current == null
        ? HalfStarRating.fromSteps(HalfStarRating.minSteps)
        : current.increment();
    if (next != current) {
      HapticFeedback.selectionClick();
      _commitDiscrete(next);
    }
  }

  void _decrementStep() {
    final HalfStarRating? current = _committedOrPropRating;
    if (!_enabled || current == null) {
      return;
    }
    final HalfStarRating? next = widget.allowClear
        ? current.decrementOrClear()
        : current.decrementClamped();
    if (next != current) {
      HapticFeedback.selectionClick();
      _commitDiscrete(next);
    }
  }

  void _clearRating() {
    final HalfStarRating? current = _committedOrPropRating;
    if (!_enabled || !widget.allowClear || current == null) {
      return;
    }
    HapticFeedback.selectionClick();
    _commitDiscrete(null);
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (!_enabled || event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }
    final LogicalKeyboardKey key = event.logicalKey;
    if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.arrowUp) {
      _incrementStep();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.arrowDown) {
      _decrementStep();
      return KeyEventResult.handled;
    }
    if ((key == LogicalKeyboardKey.backspace ||
            key == LogicalKeyboardKey.delete) &&
        widget.allowClear) {
      _clearRating();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final HalfStarRating? displayed = _effectiveRating;
    final int activeSteps = displayed?.steps ?? 0;
    final int activeStarIndex = activeSteps == 0 ? -1 : (activeSteps - 1) ~/ 2;
    final double starSize = widget.compact ? 26.0 : 30.0;
    final double starSlotWidth = widget.compact ? 32.0 : 38.0;
    final double totalTrackWidth = starSlotWidth * 5;
    final bool reducedMotion = AfterglowMotion.isReducedMotion(context);

    final String currentSemanticsValue =
        displayed?.accessibleLabel ?? 'Unrated';
    final HalfStarRating increasedPreview = displayed == null
        ? HalfStarRating.fromSteps(HalfStarRating.minSteps)
        : displayed.increment();
    final HalfStarRating? decreasedPreview = displayed == null
        ? null
        : (widget.allowClear
              ? displayed.decrementOrClear()
              : displayed.decrementClamped());

    return Wrap(
      spacing: AfterglowSpacing.xs,
      runSpacing: AfterglowSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Semantics(
          slider: true,
          enabled: _enabled,
          label: widget.semanticLabel,
          value: currentSemanticsValue,
          increasedValue: increasedPreview.accessibleLabel,
          decreasedValue: decreasedPreview?.accessibleLabel ?? 'Unrated',
          onIncrease: _enabled ? _incrementStep : null,
          onDecrease: _enabled && displayed != null ? _decrementStep : null,
          excludeSemantics: true,
          child: Focus(
            focusNode: widget.focusNode,
            canRequestFocus: _enabled,
            onFocusChange: (bool value) => setState(() => _focused = value),
            onKeyEvent: _handleKeyEvent,
            child: MouseRegion(
              cursor: _enabled
                  ? SystemMouseCursors.click
                  : SystemMouseCursors.basic,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surfaceSubtle,
                  borderRadius: BorderRadius.circular(
                    AfterglowSpacing.radiusPill,
                  ),
                  border: _focused
                      ? Border.all(
                          color: colors.focusRing,
                          width: AfterglowSpacing.focusRingWidth,
                        )
                      : Border.all(
                          color: _scrubbing
                              ? colors.ratingStarIcon.withValues(alpha: 0.55)
                              : colors.borderHairline,
                          width: AfterglowSpacing.hairlineWidth,
                        ),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: widget.compact ? 10 : 14,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: _enabled
                            ? (TapUpDetails details) => _handleTapAt(
                                details.localPosition.dx,
                                totalTrackWidth,
                              )
                            : null,
                        onHorizontalDragStart: _enabled
                            ? (DragStartDetails details) {
                                setState(() => _scrubbing = true);
                                _updateScrubPosition(
                                  details.localPosition.dx,
                                  totalTrackWidth,
                                );
                              }
                            : null,
                        onHorizontalDragUpdate: _enabled
                            ? (DragUpdateDetails details) =>
                                  _updateScrubPosition(
                                    details.localPosition.dx,
                                    totalTrackWidth,
                                  )
                            : null,
                        onHorizontalDragEnd: _enabled
                            ? (_) => _finishScrub()
                            : null,
                        onHorizontalDragCancel: _enabled ? _cancelScrub : null,
                        child: SizedBox(
                          width: totalTrackWidth,
                          height: AfterglowSpacing.minTouchTarget,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              for (int star = 0; star < 5; star++)
                                SizedBox(
                                  width: starSlotWidth,
                                  height: AfterglowSpacing.minTouchTarget,
                                  child: Center(
                                    child: _StarGlyphSlot(
                                      starIndex: star,
                                      activeSteps: activeSteps,
                                      starSize: starSize,
                                      emphasised:
                                          _scrubbing &&
                                          !reducedMotion &&
                                          star == activeStarIndex,
                                      enabled: _enabled,
                                      colors: colors,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 46),
                        child: displayed != null
                            ? Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: colors.ratingStarIcon,
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    displayed.displayLabel,
                                    style: context.afterglowType.metaTabular
                                        .copyWith(
                                          fontSize: 13,
                                          color: colors.ratingStar,
                                        ),
                                  ),
                                ],
                              )
                            : Text(
                                'Rate',
                                textAlign: TextAlign.right,
                                style: context.afterglowType.metaTabular
                                    .copyWith(
                                      fontSize: 13,
                                      color: colors.textTertiary,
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
        if (widget.allowClear && displayed != null && _enabled)
          Semantics(
            button: true,
            label: 'Clear ${widget.semanticLabel.toLowerCase()}',
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _clearRating,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: AfterglowSpacing.minTouchTarget,
                  minHeight: AfterglowSpacing.minTouchTarget,
                ),
                child: Center(
                  widthFactor: 1.0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(
                        AfterglowSpacing.radiusPill,
                      ),
                      border: Border.all(
                        color: colors.borderHairline,
                        width: AfterglowSpacing.hairlineWidth,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Text(
                        'Clear',
                        style: context.afterglowType.labelControl.copyWith(
                          fontSize: 12.5,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _StarGlyphSlot extends StatelessWidget {
  const _StarGlyphSlot({
    required this.starIndex,
    required this.activeSteps,
    required this.starSize,
    required this.emphasised,
    required this.enabled,
    required this.colors,
  });

  final int starIndex;
  final int activeSteps;
  final double starSize;
  final bool emphasised;
  final bool enabled;
  final AfterglowColors colors;

  @override
  Widget build(BuildContext context) {
    final int fullThreshold = (starIndex + 1) * 2;
    final int halfThreshold = fullThreshold - 1;

    final IconData icon;
    final bool lit;
    if (activeSteps >= fullThreshold) {
      icon = Icons.star_rounded;
      lit = true;
    } else if (activeSteps == halfThreshold) {
      icon = Icons.star_half_rounded;
      lit = true;
    } else {
      icon = Icons.star_outline_rounded;
      lit = false;
    }

    final Color fg = !enabled
        ? colors.textTertiary.withValues(alpha: 0.35)
        : lit
        ? colors.ratingStarIcon
        : colors.textTertiary.withValues(alpha: 0.55);

    return AnimatedScale(
      scale: emphasised ? 1.16 : 1.0,
      duration: AfterglowMotion.resolveDuration(
        context,
        AfterglowMotion.durationPress,
      ),
      curve: AfterglowMotion.curveStandard,
      child: Icon(icon, size: starSize, color: fg),
    );
  }
}
