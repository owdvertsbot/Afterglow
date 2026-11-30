import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_spacing.dart';
import '../tokens/afterglow_typography.dart';
import 'afterglow_buttons.dart';
import 'afterglow_surface_card.dart';

/// Purposeful geometric cinema illustrations communicating state at a glance
/// without decorative clutter (`FRONTEND_UX_MANDATE.md` §1 & §5).
enum AfterglowIllustrationKind {
  /// Overlapping `2:3` poster frames with a crisp bookmark ribbon.
  watchlistQueue,

  /// Upright curated archive spines with Cinema Gold star & Mint completion dot.
  personalLibrary,

  /// Cinema stub / timeline card with tabular date ticks.
  viewingDiary,

  /// Soft eclipse aperture ring for calm empty-filter or storage error states.
  calmNotice,
}

/// Custom vector state illustration rendered in *Ultraviolet Cinema* tokens.
class AfterglowStateIllustration extends StatelessWidget {
  const AfterglowStateIllustration({
    super.key,
    required this.kind,
    this.size = 84,
  });

  final AfterglowIllustrationKind kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    return ExcludeSemantics(
      child: SizedBox(
        width: size * 1.25,
        height: size,
        child: CustomPaint(
          painter: _StateIllustrationPainter(kind: kind, colors: colors),
        ),
      ),
    );
  }
}

class _StateIllustrationPainter extends CustomPainter {
  const _StateIllustrationPainter({required this.kind, required this.colors});

  final AfterglowIllustrationKind kind;
  final AfterglowColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);

    // Subtle royal-iris atmospheric halo behind the object
    final Paint haloPaint = Paint()
      ..shader =
          RadialGradient(
            colors: <Color>[
              colors.accentCue.withValues(
                alpha: colors.brightness == Brightness.dark ? 0.28 : 0.16,
              ),
              colors.surfaceCard.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: size.height * 0.56),
          );
    canvas.drawCircle(center, size.height * 0.56, haloPaint);

    final Paint cardFill = Paint()..color = colors.surfaceSubtle;
    final Paint frontFill = Paint()..color = colors.surfaceSheet;
    final Paint strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = colors.borderHairline;

    switch (kind) {
      case AfterglowIllustrationKind.watchlistQueue:
        // Tilted rear 2:3 poster frame
        canvas.save();
        canvas.translate(center.dx - 14, center.dy + 2);
        canvas.rotate(-0.14);
        final RRect backPoster = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: 38, height: 56),
          const Radius.circular(8),
        );
        canvas.drawRRect(backPoster, cardFill);
        canvas.drawRRect(backPoster, strokePaint);
        canvas.restore();

        // Upright foreground 2:3 poster frame
        final RRect frontPoster = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(center.dx + 8, center.dy),
            width: 42,
            height: 62,
          ),
          const Radius.circular(9),
        );
        canvas.drawRRect(frontPoster, frontFill);
        canvas.drawRRect(frontPoster, strokePaint);

        // Spotlight bookmark ribbon in top-right of foreground poster
        final Path ribbon = Path()
          ..moveTo(center.dx + 14, center.dy - 31)
          ..lineTo(center.dx + 24, center.dy - 31)
          ..lineTo(center.dx + 24, center.dy - 13)
          ..lineTo(center.dx + 19, center.dy - 17)
          ..lineTo(center.dx + 14, center.dy - 13)
          ..close();
        canvas.drawPath(ribbon, Paint()..color = colors.spotlightPill);

      case AfterglowIllustrationKind.personalLibrary:
        // Three curated upright cinema spines on a hairline shelf
        final List<(double dx, double h, Color accent)> spines =
            <(double, double, Color)>[
              (-20, 50, colors.borderHairline),
              (-2, 58, colors.ratingStarIcon),
              (17, 53, colors.statusCompleted),
            ];
        for (final (double dx, double h, Color accent) in spines) {
          final RRect spine = RRect.fromRectAndRadius(
            Rect.fromLTWH(center.dx + dx - 7, center.dy + 28 - h, 14, h),
            const Radius.circular(4),
          );
          canvas.drawRRect(spine, frontFill);
          canvas.drawRRect(spine, strokePaint);
          canvas.drawCircle(
            Offset(center.dx + dx, center.dy + 28 - h + 9),
            2.6,
            Paint()..color = accent,
          );
        }
        canvas.drawLine(
          Offset(center.dx - 36, center.dy + 29),
          Offset(center.dx + 36, center.dy + 29),
          strokePaint,
        );

      case AfterglowIllustrationKind.viewingDiary:
        // Cinema ticket / log stub with semicircular side notches
        final RRect stub = RRect.fromRectAndRadius(
          Rect.fromCenter(center: center, width: 68, height: 46),
          const Radius.circular(10),
        );
        canvas.drawRRect(stub, frontFill);
        canvas.drawRRect(stub, strokePaint);

        final Paint linePaint = Paint()
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round
          ..color = colors.textTertiary.withValues(alpha: 0.45);
        canvas.drawLine(
          Offset(center.dx - 22, center.dy - 9),
          Offset(center.dx + 8, center.dy - 9),
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = colors.spotlightPill,
        );
        canvas.drawLine(
          Offset(center.dx - 22, center.dy + 2),
          Offset(center.dx + 20, center.dy + 2),
          linePaint,
        );
        canvas.drawLine(
          Offset(center.dx - 22, center.dy + 11),
          Offset(center.dx + 2, center.dy + 11),
          linePaint,
        );
        canvas.drawCircle(
          Offset(center.dx + 20, center.dy - 9),
          4.0,
          Paint()..color = colors.ratingStarIcon,
        );

      case AfterglowIllustrationKind.calmNotice:
        canvas.drawCircle(center, 25, frontFill);
        canvas.drawCircle(center, 25, strokePaint);
        canvas.drawCircle(
          Offset(center.dx - 3, center.dy - 3),
          14,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.2
            ..color = colors.accentHighlight,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _StateIllustrationPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.colors != colors;
  }
}

/// Welcoming, actionable empty or calm-error card used across Watchlist,
/// Personal Library, Viewing History, and filtered states.
class AfterglowEmptyStateCard extends StatelessWidget {
  const AfterglowEmptyStateCard({
    super.key,
    required this.illustration,
    required this.title,
    required this.message,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  final AfterglowIllustrationKind illustration;
  final String title;
  final String message;
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final AfterglowTypography type = context.afterglowType;

    return AfterglowSurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AfterglowSpacing.lg,
        vertical: AfterglowSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          AfterglowStateIllustration(kind: illustration),
          const SizedBox(height: AfterglowSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: type.headlineScreen.copyWith(
                fontSize: 21,
                height: 27 / 21,
              ),
            ),
          ),
          const SizedBox(height: AfterglowSpacing.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: type.bodyProse.copyWith(color: colors.textSecondary),
            ),
          ),
          if (primaryActionLabel != null &&
              onPrimaryAction != null) ...<Widget>[
            const SizedBox(height: AfterglowSpacing.lg),
            Wrap(
              spacing: AfterglowSpacing.xs,
              runSpacing: AfterglowSpacing.xs,
              alignment: WrapAlignment.center,
              children: <Widget>[
                AfterglowButton(
                  label: primaryActionLabel!,
                  icon: primaryActionIcon,
                  variant: AfterglowButtonVariant.spotlightPearl,
                  onPressed: onPrimaryAction,
                ),
                if (secondaryActionLabel != null && onSecondaryAction != null)
                  AfterglowButton(
                    label: secondaryActionLabel!,
                    variant: AfterglowButtonVariant.tonal,
                    onPressed: onSecondaryAction,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
