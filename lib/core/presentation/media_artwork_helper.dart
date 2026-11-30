import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../domain/domain.dart';

/// Presentation helpers mapping pure-Dart [MediaWork] and [TrackedMediaItem]
/// models onto *Ultraviolet Cinema* artwork and status widgets without leaking
/// database imports into UI code.
abstract final class MediaArtworkHelper {
  static PosterStatusMarker markerForItem(TrackedMediaItem item) {
    return switch (item.status) {
      TrackingStatus.watchlist => PosterStatusMarker.watchlisted,
      TrackingStatus.watching => PosterStatusMarker.watching,
      TrackingStatus.completed => PosterStatusMarker.watched,
      TrackingStatus.paused => PosterStatusMarker.paused,
      TrackingStatus.dropped => PosterStatusMarker.dropped,
      null =>
        item.watchCount > 0
            ? PosterStatusMarker.watched
            : PosterStatusMarker.none,
    };
  }

  static Widget buildPoster(
    MediaWork work, {
    double borderRadius = AfterglowSpacing.radiusPosterGrid,
    bool showInnerRim = false,
  }) {
    final String? path = work.posterPath;
    if (path != null && path.startsWith('assets/')) {
      return AfterglowImage.asset(
        assetPath: path,
        aspectRatio: AfterglowAspectRatio.poster2x3,
        borderRadius: borderRadius,
        fallbackLabel: work.title,
        showInnerRim: showInnerRim,
      );
    }
    return AfterglowImage.tmdb(
      tmdbPath: path,
      aspectRatio: AfterglowAspectRatio.poster2x3,
      borderRadius: borderRadius,
      fallbackLabel: work.title,
      showInnerRim: showInnerRim,
    );
  }

  static Widget buildWidescreenBackdrop(
    MediaWork work, {
    AfterglowAspectRatio aspectRatio = AfterglowAspectRatio.widescreen16x9,
    double borderRadius = 0,
    Alignment alignment = const Alignment(0.0, -0.2),
  }) {
    final String? path = work.backdropPath ?? work.posterPath;
    if (path != null && path.startsWith('assets/')) {
      return AfterglowImage.asset(
        assetPath: path,
        aspectRatio: aspectRatio,
        borderRadius: borderRadius,
        alignment: alignment,
        fallbackLabel: work.title,
      );
    }
    return AfterglowImage.tmdb(
      tmdbPath: path,
      aspectRatio: aspectRatio,
      borderRadius: borderRadius,
      alignment: alignment,
      fallbackLabel: work.title,
    );
  }
}
