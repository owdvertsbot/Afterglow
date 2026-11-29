import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';
import '../tokens/afterglow_motion.dart';
import '../tokens/afterglow_spacing.dart';

/// Standardised cinema, television & anime artwork aspect ratios.
enum AfterglowAspectRatio {
  /// `2:3` theatrical, series, and anime posters.
  poster2x3(2 / 3),

  /// `4:5` immersive mobile spotlight stage & portraits.
  portrait4x5(4 / 5),

  /// `16:9` cinematography backdrops and episode stills.
  widescreen16x9(16 / 9),

  /// `21:9` wide desktop cinema marquee stage.
  ultrawide21x9(21 / 9);

  const AfterglowAspectRatio(this.ratio);
  final double ratio;
}

/// Core artwork primitive enforcing aspect-ratio locks, bundled asset & TMDB
/// CDN size selection, `ResizeImage` decoded bitmap RAM caps, smooth `180ms`
/// decode crossfades, and cinema-grade fallback framing.
class AfterglowImage extends StatelessWidget {
  const AfterglowImage.asset({
    super.key,
    required String this.assetPath,
    this.aspectRatio = AfterglowAspectRatio.poster2x3,
    this.borderRadius = AfterglowSpacing.radiusPosterGrid,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallbackLabel,
    this.showInnerRim = false,
  }) : imageProvider = null,
       networkUrl = null,
       tmdbPath = null,
       showPlaceholderOnly = false;

  const AfterglowImage.provider({
    super.key,
    required this.imageProvider,
    this.aspectRatio = AfterglowAspectRatio.poster2x3,
    this.borderRadius = AfterglowSpacing.radiusPosterGrid,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallbackLabel,
    this.showInnerRim = false,
    this.showPlaceholderOnly = false,
  }) : assetPath = null,
       networkUrl = null,
       tmdbPath = null;

  const AfterglowImage.network({
    super.key,
    required String this.networkUrl,
    this.aspectRatio = AfterglowAspectRatio.poster2x3,
    this.borderRadius = AfterglowSpacing.radiusPosterGrid,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallbackLabel,
    this.showInnerRim = false,
  }) : assetPath = null,
       imageProvider = null,
       tmdbPath = null,
       showPlaceholderOnly = false;

  const AfterglowImage.tmdb({
    super.key,
    required this.tmdbPath,
    this.aspectRatio = AfterglowAspectRatio.poster2x3,
    this.borderRadius = AfterglowSpacing.radiusPosterGrid,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallbackLabel,
    this.showInnerRim = false,
  }) : assetPath = null,
       imageProvider = null,
       networkUrl = null,
       showPlaceholderOnly = false;

  const AfterglowImage.tonalPlaceholder({
    super.key,
    this.aspectRatio = AfterglowAspectRatio.poster2x3,
    this.borderRadius = AfterglowSpacing.radiusPosterGrid,
    this.showInnerRim = false,
  }) : assetPath = null,
       imageProvider = null,
       networkUrl = null,
       tmdbPath = null,
       fit = BoxFit.cover,
       alignment = Alignment.center,
       fallbackLabel = null,
       showPlaceholderOnly = true;

  final String? assetPath;
  final ImageProvider<Object>? imageProvider;
  final String? networkUrl;
  final String? tmdbPath;
  final AfterglowAspectRatio aspectRatio;
  final double borderRadius;
  final BoxFit fit;
  final Alignment alignment;
  final String? fallbackLabel;
  final bool showInnerRim;
  final bool showPlaceholderOnly;

  static const String _tmdbBaseUrl = 'https://image.tmdb.org/t/p/';

  /// Selects the smallest crisp TMDB CDN width bucket covering `physicalWidth`.
  static String selectTmdbSizeBucket(
    double physicalWidth, {
    required AfterglowAspectRatio aspectRatio,
  }) {
    final bool isWide =
        aspectRatio == AfterglowAspectRatio.widescreen16x9 ||
        aspectRatio == AfterglowAspectRatio.ultrawide21x9;
    final List<int> buckets = isWide
        ? const <int>[300, 780, 1280]
        : const <int>[185, 342, 500, 780];
    for (final int bucket in buckets) {
      if (physicalWidth <= bucket) {
        return 'w$bucket';
      }
    }
    return 'w${buckets.last}';
  }

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final BorderRadius clipRadius = BorderRadius.circular(borderRadius);

    return AspectRatio(
      aspectRatio: aspectRatio.ratio,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double dpr = MediaQuery.devicePixelRatioOf(context);
          final double logicalWidth =
              constraints.maxWidth.isFinite && constraints.maxWidth > 0
              ? constraints.maxWidth
              : 320;
          final int decodeMaxWidth = (logicalWidth * dpr).round().clamp(
            96,
            1920,
          );

          final Widget content;
          if (showPlaceholderOnly) {
            content = const AfterglowShimmerBlock();
          } else {
            final ImageProvider<Object>? baseProvider = _resolveBaseProvider(
              decodeMaxWidth.toDouble(),
            );
            if (baseProvider == null) {
              content = _FallbackFrame(
                colors: colors,
                label: fallbackLabel,
                aspectRatio: aspectRatio,
              );
            } else {
              final ImageProvider<Object> cappedProvider =
                  ResizeImage.resizeIfNeeded(
                    decodeMaxWidth,
                    null,
                    baseProvider,
                  );
              final Duration fadeDuration = AfterglowMotion.resolveDuration(
                context,
                AfterglowMotion.durationFast,
              );

              content = Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  ColoredBox(color: colors.surfaceSubtle),
                  Image(
                    image: cappedProvider,
                    fit: fit,
                    alignment: alignment,
                    filterQuality: FilterQuality.medium,
                    excludeFromSemantics: true,
                    frameBuilder:
                        (
                          BuildContext context,
                          Widget child,
                          int? frame,
                          bool wasSynchronouslyLoaded,
                        ) {
                          if (wasSynchronouslyLoaded) {
                            return child;
                          }
                          return AnimatedOpacity(
                            opacity: frame == null ? 0.0 : 1.0,
                            duration: fadeDuration,
                            curve: AfterglowMotion.curveStandard,
                            child: child,
                          );
                        },
                    errorBuilder:
                        (
                          BuildContext context,
                          Object error,
                          StackTrace? stackTrace,
                        ) {
                          return _FallbackFrame(
                            colors: colors,
                            label: fallbackLabel,
                            aspectRatio: aspectRatio,
                          );
                        },
                  ),
                ],
              );
            }
          }

          return ClipRRect(
            borderRadius: clipRadius,
            child: showInnerRim
                ? Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      content,
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: clipRadius,
                            border: Border.all(
                              color: colors.borderHairline,
                              width: AfterglowSpacing.hairlineWidth,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : content,
          );
        },
      ),
    );
  }

  ImageProvider<Object>? _resolveBaseProvider(double physicalWidth) {
    if (assetPath != null && assetPath!.isNotEmpty) {
      return AssetImage(assetPath!);
    }
    if (imageProvider != null) {
      return imageProvider;
    }
    if (networkUrl != null && networkUrl!.trim().isNotEmpty) {
      return CachedNetworkImageProvider(networkUrl!);
    }
    final String? cleanPath = tmdbPath?.trim();
    if (cleanPath != null && cleanPath.isNotEmpty) {
      final String normalized = cleanPath.startsWith('/')
          ? cleanPath
          : '/$cleanPath';
      final String bucket = selectTmdbSizeBucket(
        physicalWidth,
        aspectRatio: aspectRatio,
      );
      return CachedNetworkImageProvider('$_tmdbBaseUrl$bucket$normalized');
    }
    return null;
  }
}

/// Smooth tonal shimmer block used for loading skeletons across both Dark and
/// Light themes without blocking `pumpAndSettle` or violating Reduced Motion.
class AfterglowShimmerBlock extends StatelessWidget {
  const AfterglowShimmerBlock({
    super.key,
    this.borderRadius = 0,
    this.width,
    this.height,
  });

  final double borderRadius;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    final bool isDark = colors.brightness == Brightness.dark;
    final Color base = colors.surfaceSubtle;
    final Color highlight = isDark
        ? Color.alphaBlend(
            colors.accentHighlight.withValues(alpha: 0.10),
            colors.surfaceSheet,
          )
        : colors.surfaceCard;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius > 0
              ? BorderRadius.circular(borderRadius)
              : null,
          gradient: LinearGradient(
            begin: const Alignment(-1.0, -0.35),
            end: const Alignment(1.0, 0.35),
            colors: <Color>[base, highlight, base],
            stops: const <double>[0.12, 0.48, 0.88],
          ),
        ),
      ),
    );
  }
}

class _FallbackFrame extends StatelessWidget {
  const _FallbackFrame({
    required this.colors,
    required this.label,
    required this.aspectRatio,
  });

  final AfterglowColors colors;
  final String? label;
  final AfterglowAspectRatio aspectRatio;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors.surfaceSheet, colors.surfaceSubtle],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AfterglowSpacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              aspectRatio == AfterglowAspectRatio.widescreen16x9
                  ? Icons.movie_filter_rounded
                  : Icons.local_movies_rounded,
              size: 24,
              color: colors.accentHighlight,
            ),
            if (label != null && label!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: AfterglowSpacing.xs),
              Flexible(
                child: Text(
                  label!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: context.afterglowType.subtitleOriginal.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
