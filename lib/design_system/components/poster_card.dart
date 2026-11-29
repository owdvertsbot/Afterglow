import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_motion.dart';
import '../tokens/afterglow_spacing.dart';
import 'afterglow_image.dart';
import 'afterglow_surface_card.dart';

/// Optional status marker on a [PosterCard].
enum PosterStatusMarker { none, watchlisted, watched }

/// Visual presentation mode for [PosterCard].
enum PosterCardStyle {
  /// Edge-to-edge `2:3` poster seamlessly joined to a borderless Midnight Slate
  /// / White metadata footer (District Movies card treatment).
  integratedFooter,

  /// Full-bleed `2:3` poster with velvety bottom gradient scrim and overlaid
  /// white title & rating pill (District Curated Rail treatment).
  fullBleedScrim,
}

/// Modern entertainment `2:3` poster card for Afterglow (*Ultraviolet Cinema*).
///
/// Merges child nodes into one concise [Semantics] announcement for screen
/// readers, supports `90ms` tactile press scale, long-press quick actions,
/// optional direct Watchlist toggle, and `200%` text-scale resilience.
class PosterCard extends StatefulWidget {
  const PosterCard({
    super.key,
    required this.title,
    this.year,
    this.mediumLabel,
    this.rating,
    this.assetPath,
    this.imageProvider,
    this.tmdbPosterPath,
    this.heroTag,
    this.style = PosterCardStyle.integratedFooter,
    this.statusMarker = PosterStatusMarker.none,
    this.showCaption = true,
    this.isFeatured = false,
    this.onTap,
    this.onLongPress,
    this.onBookmarkTap,
  });

  final String title;
  final int? year;
  final String? mediumLabel;
  final double? rating;
  final String? assetPath;
  final ImageProvider<Object>? imageProvider;
  final String? tmdbPosterPath;
  final Object? heroTag;
  final PosterCardStyle style;
  final PosterStatusMarker statusMarker;
  final bool showCaption;
  final bool isFeatured;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onBookmarkTap;

  @override
  State<PosterCard> createState() => _PosterCardState();
}

class _PosterCardState extends State<PosterCard> {
  bool _pressed = false;
  bool _focused = false;
  bool _hovered = false;

  bool get _interactive => widget.onTap != null || widget.onLongPress != null;

  String _buildSemanticSummary() {
    final List<String> parts = <String>[widget.title];
    if (widget.year != null) {
      parts.add('${widget.year}');
    }
    if (widget.mediumLabel != null && widget.mediumLabel!.isNotEmpty) {
      parts.add(widget.mediumLabel!);
    }
    if (widget.rating != null) {
      parts.add('Rated ${widget.rating!.toStringAsFixed(1)} stars');
    }
    switch (widget.statusMarker) {
      case PosterStatusMarker.watchlisted:
        parts.add('On watchlist');
      case PosterStatusMarker.watched:
        parts.add('Watched');
      case PosterStatusMarker.none:
        break;
    }
    return parts.join(', ');
  }

  void _handleLongPress() {
    if (widget.onLongPress == null) {
      return;
    }
    HapticFeedback.selectionClick();
    widget.onLongPress!();
  }

  Widget _buildPosterImage(double radius) {
    if (widget.assetPath != null) {
      return AfterglowImage.asset(
        assetPath: widget.assetPath!,
        borderRadius: radius,
        fallbackLabel: widget.title,
      );
    }
    if (widget.tmdbPosterPath != null) {
      return AfterglowImage.tmdb(
        tmdbPath: widget.tmdbPosterPath,
        borderRadius: radius,
        fallbackLabel: widget.title,
      );
    }
    return AfterglowImage.provider(
      imageProvider: widget.imageProvider,
      borderRadius: radius,
      fallbackLabel: widget.title,
    );
  }

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isLight = colors.brightness == Brightness.light;
    final double cardRadius = widget.isFeatured
        ? AfterglowSpacing.radiusPosterHero
        : AfterglowSpacing.radiusCard;

    Widget posterArtwork = _buildPosterImage(
      widget.style == PosterCardStyle.integratedFooter && widget.showCaption
          ? 0
          : cardRadius,
    );

    if (widget.heroTag != null && !AfterglowMotion.isReducedMotion(context)) {
      posterArtwork = Hero(tag: widget.heroTag!, child: posterArtwork);
    }

    final String metadataLine = <String>[
      if (widget.year != null) '${widget.year}',
      if (widget.mediumLabel != null && widget.mediumLabel!.isNotEmpty)
        widget.mediumLabel!,
    ].join(' • ');

    final Widget cardVisual = widget.style == PosterCardStyle.fullBleedScrim
        ? _FullBleedScrimBody(
            posterArtwork: posterArtwork,
            title: widget.title,
            metadataLine: metadataLine,
            rating: widget.rating,
            statusMarker: widget.statusMarker,
            showCaption: widget.showCaption,
            borderRadius: cardRadius,
            colors: colors,
          )
        : _IntegratedFooterBody(
            posterArtwork: posterArtwork,
            title: widget.title,
            metadataLine: metadataLine,
            rating: widget.rating,
            statusMarker: widget.statusMarker,
            showCaption: widget.showCaption,
            borderRadius: cardRadius,
            colors: colors,
            isLight: isLight,
            onBookmarkTap: widget.onBookmarkTap,
          );

    return Semantics(
      container: true,
      button: _interactive,
      enabled: _interactive,
      label: _buildSemanticSummary(),
      onLongPressHint: widget.onLongPress != null ? 'Open quick actions' : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: _interactive,
        mouseCursor: _interactive
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (bool v) => setState(() => _focused = v),
        onShowHoverHighlight: (bool v) => setState(() => _hovered = v),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onTap?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onLongPress: widget.onLongPress != null ? _handleLongPress : null,
          onTapDown: _interactive
              ? (_) => setState(() => _pressed = true)
              : null,
          onTapUp: _interactive
              ? (_) => setState(() => _pressed = false)
              : null,
          onTapCancel: _interactive
              ? () => setState(() => _pressed = false)
              : null,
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
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(cardRadius),
                  border: _focused
                      ? Border.all(
                          color: colors.focusRing,
                          width: AfterglowSpacing.focusRingWidth,
                        )
                      : Border.all(
                          color: _hovered
                              ? colors.textSecondary.withValues(alpha: 0.45)
                              : colors.borderHairline,
                          width: AfterglowSpacing.hairlineWidth,
                        ),
                ),
                child: cardVisual,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IntegratedFooterBody extends StatelessWidget {
  const _IntegratedFooterBody({
    required this.posterArtwork,
    required this.title,
    required this.metadataLine,
    required this.rating,
    required this.statusMarker,
    required this.showCaption,
    required this.borderRadius,
    required this.colors,
    required this.isLight,
    required this.onBookmarkTap,
  });

  final Widget posterArtwork;
  final String title;
  final String metadataLine;
  final double? rating;
  final PosterStatusMarker statusMarker;
  final bool showCaption;
  final double borderRadius;
  final AfterglowColors colors;
  final bool isLight;
  final VoidCallback? onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    final bool isWatchlisted = statusMarker == PosterStatusMarker.watchlisted;
    final bool isWatched = statusMarker == PosterStatusMarker.watched;
    final bool showActionPill =
        onBookmarkTap != null || statusMarker != PosterStatusMarker.none;
    final double twoLineTitleMinHeight = MediaQuery.textScalerOf(context)
        .scale(38);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isLight
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0E111118),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // 100% unobstructed theatrical poster artwork — zero corner stickers
            posterArtwork,
            if (showCaption)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 10, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: twoLineTitleMinHeight,
                            ),
                            child: Align(
                              alignment: Alignment.topLeft,
                              child: Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: context.afterglowType.cardTitle.copyWith(
                                  fontSize: 14.5,
                                  height: 19 / 14.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (showActionPill) ...<Widget>[
                          const SizedBox(width: 8),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onBookmarkTap,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: isWatched
                                      ? colors.statusCompleted
                                      : isWatchlisted
                                      ? colors.spotlightPill
                                      : colors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(10),
                                  border: !isWatched && !isWatchlisted
                                      ? Border.all(
                                          color: colors.borderHairline,
                                          width: AfterglowSpacing.hairlineWidth,
                                        )
                                      : null,
                                ),
                                child: SizedBox(
                                  width: 32,
                                  height: 32,
                                  child: Icon(
                                    isWatched
                                        ? Icons.check_rounded
                                        : isWatchlisted
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    size: 16,
                                    color: isWatched
                                        ? const Color(0xFF062015)
                                        : isWatchlisted
                                        ? colors.spotlightOnPill
                                        : colors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (metadataLine.isNotEmpty || rating != null) ...<Widget>[
                      const SizedBox(height: 6),
                      Row(
                        children: <Widget>[
                          if (metadataLine.isNotEmpty)
                            Expanded(
                              child: Text(
                                metadataLine,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.afterglowType.subtitleOriginal
                                    .copyWith(fontSize: 12),
                              ),
                            ),
                          if (rating != null) ...<Widget>[
                            if (metadataLine.isNotEmpty)
                              const SizedBox(width: 6),
                            Icon(
                              Icons.star_rounded,
                              size: 13,
                              color: colors.ratingStarIcon,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              rating!.toStringAsFixed(1),
                              style: context.afterglowType.metaTabular.copyWith(
                                fontSize: 11.5,
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _FullBleedScrimBody extends StatelessWidget {
  const _FullBleedScrimBody({
    required this.posterArtwork,
    required this.title,
    required this.metadataLine,
    required this.rating,
    required this.statusMarker,
    required this.showCaption,
    required this.borderRadius,
    required this.colors,
  });

  final Widget posterArtwork;
  final String title;
  final String metadataLine;
  final double? rating;
  final PosterStatusMarker statusMarker;
  final bool showCaption;
  final double borderRadius;
  final AfterglowColors colors;

  @override
  Widget build(BuildContext context) {
    final bool isSaved = statusMarker != PosterStatusMarker.none;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Stack(
        children: <Widget>[
          posterArtwork,
          if (showCaption)
            const Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0x0008080E),
                        Color(0x1F08080E),
                        Color(0xEB08080E),
                      ],
                      stops: <double>[0.44, 0.68, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          if (showCaption)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.afterglowType.cardTitle.copyWith(
                      fontSize: 14.5,
                      height: 19 / 14.5,
                      color: const Color(0xFFF6F6FB),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      if (metadataLine.isNotEmpty)
                        Expanded(
                          child: Text(
                            metadataLine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.afterglowType.subtitleOriginal
                                .copyWith(
                                  fontSize: 12,
                                  color: const Color(0xFFD0D0E2),
                                ),
                          ),
                        ),
                      if (rating != null) ...<Widget>[
                        if (metadataLine.isNotEmpty) const SizedBox(width: 4),
                        Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: colors.ratingStarIcon,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          rating!.toStringAsFixed(1),
                          style: context.afterglowType.metaTabular.copyWith(
                            fontSize: 11.5,
                            color: const Color(0xFFF6F6FB),
                          ),
                        ),
                      ],
                      if (isSaved) ...<Widget>[
                        const SizedBox(width: 5),
                        Icon(
                          statusMarker == PosterStatusMarker.watched
                              ? Icons.check_circle_rounded
                              : Icons.bookmark_rounded,
                          size: 14,
                          color: statusMarker == PosterStatusMarker.watched
                              ? colors.statusCompleted
                              : const Color(0xFFF6F6FB),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// `16:9` widescreen landscape card for *Continue Watching*, *Up Next* episodes,
/// and horizontal cinematography rails using clean episode stills.
class LandscapeMediaCard extends StatelessWidget {
  const LandscapeMediaCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.badgeLabel,
    this.progress,
    this.progressLabel,
    this.assetPath,
    this.imageProvider,
    this.isCompleted = false,
    this.onTap,
    this.onActionTap,
    this.actionSemanticLabel,
  });

  final String title;
  final String subtitle;
  final String? badgeLabel;
  final double? progress;
  final String? progressLabel;
  final String? assetPath;
  final ImageProvider<Object>? imageProvider;
  final bool isCompleted;
  final VoidCallback? onTap;
  final VoidCallback? onActionTap;
  final String? actionSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isLight = colors.brightness == Brightness.light;
    final double clampedProgress = (progress ?? 0.0).clamp(0.0, 1.0);

    final Widget still = assetPath != null
        ? AfterglowImage.asset(
            assetPath: assetPath!,
            aspectRatio: AfterglowAspectRatio.widescreen16x9,
            borderRadius: 0,
            fallbackLabel: title,
          )
        : AfterglowImage.provider(
            imageProvider: imageProvider,
            aspectRatio: AfterglowAspectRatio.widescreen16x9,
            borderRadius: 0,
            fallbackLabel: title,
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceCard,
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusCard),
        border: Border.all(
          color: colors.borderHairline,
          width: AfterglowSpacing.hairlineWidth,
        ),
        boxShadow: isLight
            ? const <BoxShadow>[
                BoxShadow(
                  color: Color(0x0E111118),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AfterglowSpacing.radiusCard),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  still,
                  if (progressLabel != null)
                    Positioned(
                      bottom: 8,
                      left: 10,
                      child: AfterglowBadge(
                        label: progressLabel!,
                        isFrostedOnMedia: true,
                      ),
                    ),
                ],
              ),
              if (progress != null)
                SizedBox(
                  height: 3,
                  child: ColoredBox(
                    color: colors.surfaceSubtle,
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: clampedProgress,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: isCompleted
                              ? colors.statusCompleted
                              : colors.spotlightPill,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.afterglowType.cardTitle,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.afterglowType.subtitleOriginal
                                .copyWith(fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                    if (onActionTap != null)
                      Semantics(
                        button: true,
                        selected: isCompleted,
                        label: actionSemanticLabel ?? 'Mark $title watched',
                        excludeSemantics: true,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onActionTap,
                          child: SizedBox(
                            width: AfterglowSpacing.minTouchTarget,
                            height: AfterglowSpacing.minTouchTarget,
                            child: Center(
                              child: AnimatedContainer(
                                duration: AfterglowMotion.resolveDuration(
                                  context,
                                  AfterglowMotion.durationFast,
                                ),
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted
                                      ? colors.statusCompleted
                                      : colors.surfaceSubtle,
                                  border: !isCompleted
                                      ? Border.all(
                                          color: colors.borderHairline,
                                          width: AfterglowSpacing.hairlineWidth,
                                        )
                                      : null,
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: isCompleted
                                      ? const Color(0xFF062015)
                                      : colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Portrait `2:3` curated collection card blending a clean solid title crown
/// smoothly into `2:3` movie and series poster artwork.
class MoodDiscoveryCard extends StatelessWidget {
  const MoodDiscoveryCard({
    super.key,
    required this.title,
    required this.eyebrow,
    required this.assetPath,
    this.onTap,
  });

  final String title;
  final String eyebrow;
  final String assetPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isLight = colors.brightness == Brightness.light;
    final double textScale =
        MediaQuery.textScalerOf(context).scale(14.0) / 14.0;

    return Semantics(
      button: onTap != null,
      label: '$title, $eyebrow',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceCard,
            borderRadius: BorderRadius.circular(AfterglowSpacing.radiusCard),
            border: Border.all(
              color: colors.borderHairline,
              width: AfterglowSpacing.hairlineWidth,
            ),
            boxShadow: isLight
                ? const <BoxShadow>[
                    BoxShadow(
                      color: Color(0x0D111118),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AfterglowSpacing.radiusCard),
            child: AspectRatio(
              aspectRatio: textScale > 1.55
                  ? 0.58
                  : AfterglowAspectRatio.poster2x3.ratio,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  // Lower-frame 2:3 portrait poster artwork
                  Positioned.fill(
                    top: 38,
                    child: Image.asset(
                      assetPath,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      excludeFromSemantics: true,
                    ),
                  ),
                  // Smooth vertical dissolve from solid surfaceCard top into poster art
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            colors.surfaceCard,
                            colors.surfaceCard,
                            colors.surfaceCard.withValues(alpha: 0.72),
                            colors.surfaceCard.withValues(alpha: 0.0),
                          ],
                          stops: const <double>[0.0, 0.26, 0.44, 0.68],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          eyebrow.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.afterglowType.microBadge.copyWith(
                            fontSize: 10,
                            letterSpacing: 1.0,
                            color: colors.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.afterglowType.cardTitle.copyWith(
                              fontSize: 14.5,
                              height: 18.5 / 14.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
