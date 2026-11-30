import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/application/feedback_controller.dart';
import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_motion.dart';
import '../tokens/afterglow_spacing.dart';

/// Floating *Ultraviolet Cinema* confirmation & `5s Undo` banner positioned
/// cleanly above the Floating Stadium Dock on compact phones and above the
/// bottom gutter on tablets/desktops.
class AfterglowFeedbackBannerOverlay extends ConsumerWidget {
  const AfterglowFeedbackBannerOverlay({
    super.key,
    required this.layoutTier,
    this.hasFloatingDock = true,
    required this.child,
  });

  final AfterglowLayoutSize layoutTier;
  final bool hasFloatingDock;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final FeedbackBannerMessage? banner = ref.watch(feedbackBannerProvider);
    final AfterglowColors colors = context.afterglowColors;
    final bool isDark = colors.brightness == Brightness.dark;
    final double bottomInset =
        hasFloatingDock && layoutTier == AfterglowLayoutSize.compact
        ? 86.0
        : AfterglowSpacing.md;

    return Stack(
      fit: StackFit.passthrough,
      children: <Widget>[
        child,
        if (banner != null)
          Positioned(
            left: AfterglowSpacing.md,
            right: AfterglowSpacing.md,
            bottom: bottomInset,
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: TweenAnimationBuilder<double>(
                    key: ValueKey<int>(banner.id),
                    tween: Tween<double>(begin: 0.0, end: 1.0),
                    duration: AfterglowMotion.resolveDuration(
                      context,
                      AfterglowMotion.durationFast,
                    ),
                    curve: AfterglowMotion.curveStandard,
                    builder:
                        (BuildContext context, double value, Widget? content) {
                          final double slideY =
                              AfterglowMotion.isReducedMotion(context)
                              ? 0.0
                              : (1.0 - value) * 10.0;
                          return Opacity(
                            opacity: value.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, slideY),
                              child: content,
                            ),
                          );
                        },
                    child: Semantics(
                      liveRegion: true,
                      container: true,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xF51A1A24)
                              : const Color(0xFAFFFFFF),
                          borderRadius: BorderRadius.circular(
                            AfterglowSpacing.radiusCard,
                          ),
                          border: Border.all(
                            color: banner.tone == FeedbackBannerTone.error
                                ? colors.statusDanger.withValues(alpha: 0.55)
                                : colors.borderHairline,
                            width: AfterglowSpacing.hairlineWidth,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: isDark
                                  ? const Color(0x99000000)
                                  : const Color(0x1F111118),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                          child: Row(
                            children: <Widget>[
                              Icon(
                                switch (banner.tone) {
                                  FeedbackBannerTone.confirmation =>
                                    Icons.check_circle_rounded,
                                  FeedbackBannerTone.undoable =>
                                    Icons.bookmark_remove_rounded,
                                  FeedbackBannerTone.error =>
                                    Icons.error_outline_rounded,
                                },
                                size: 18,
                                color: switch (banner.tone) {
                                  FeedbackBannerTone.confirmation =>
                                    colors.statusCompleted,
                                  FeedbackBannerTone.undoable =>
                                    colors.accentHighlight,
                                  FeedbackBannerTone.error =>
                                    colors.statusDanger,
                                },
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    banner.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.afterglowType.labelControl
                                        .copyWith(color: colors.textPrimary),
                                  ),
                                ),
                              ),
                              if (banner.onUndo != null) ...<Widget>[
                                const SizedBox(width: 6),
                                Semantics(
                                  button: true,
                                  label: banner.undoLabel,
                                  excludeSemantics: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => ref
                                        .read(feedbackBannerProvider.notifier)
                                        .triggerUndo(),
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        minWidth:
                                            AfterglowSpacing.minTouchTarget,
                                        minHeight:
                                            AfterglowSpacing.minTouchTarget,
                                      ),
                                      child: Center(
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            color: colors.spotlightPill,
                                            borderRadius: BorderRadius.circular(
                                              AfterglowSpacing.radiusPill,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                            child: Text(
                                              banner.undoLabel,
                                              style: context
                                                  .afterglowType
                                                  .labelControl
                                                  .copyWith(
                                                    fontSize: 12.5,
                                                    color:
                                                        colors.spotlightOnPill,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              Semantics(
                                button: true,
                                label: 'Dismiss notification',
                                excludeSemantics: true,
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => ref
                                      .read(feedbackBannerProvider.notifier)
                                      .dismiss(),
                                  child: SizedBox(
                                    width: AfterglowSpacing.minTouchTarget,
                                    height: AfterglowSpacing.minTouchTarget,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: colors.textTertiary,
                                    ),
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
              ),
            ),
          ),
      ],
    );
  }
}
