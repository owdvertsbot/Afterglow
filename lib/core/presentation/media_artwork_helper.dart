import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../application/tracking_providers.dart';
import '../domain/domain.dart';
import 'quick_action_sheet.dart';

/// Presentation helpers mapping pure-Dart [MediaWork] and [TrackedMediaItem]
/// models onto *Ultraviolet Cinema* artwork, status markers, and consistent
/// corner-badge actions (`H-3` & `M-2`) without leaking database imports into
/// UI code.
abstract final class MediaArtworkHelper {
  /// Maps active [TrackingStatus] onto [PosterStatusMarker] truthfully (`H-3`):
  /// never implies a title with `status == null` or a `Watching` TV series is
  /// completely watched.
  static PosterStatusMarker markerForItem(TrackedMediaItem item) {
    return switch (item.status) {
      TrackingStatus.watchlist => PosterStatusMarker.watchlisted,
      TrackingStatus.watching => PosterStatusMarker.watching,
      TrackingStatus.completed => PosterStatusMarker.watched,
      TrackingStatus.paused => PosterStatusMarker.paused,
      TrackingStatus.dropped => PosterStatusMarker.dropped,
      null => PosterStatusMarker.none,
    };
  }

  /// Consistent TalkBack / screen-reader action label for [PosterCard]'s inline
  /// corner badge across `Home`, `Watchlist`, and `Library` (`M-2`).
  static String cornerActionLabelForItem(TrackedMediaItem item) {
    if (item.isOnWatchlist) {
      return 'Remove from Watchlist';
    }
    if (!item.isInCollection) {
      return 'Save to Watchlist';
    }
    if (item.status != null) {
      return 'Tracking options, currently ${item.status!.displayLabel}';
    }
    return 'Open quick tracking options';
  }

  /// Executes the consistent corner-badge action (`M-2`):
  /// - Untracked work -> saves to Watchlist.
  /// - Watchlisted work -> removes from Watchlist with `5s Undo`.
  /// - Already-tracked work (`Completed`, `Watching`, `Paused`, `Dropped`, or
  ///   rated/favourited in Collection) -> opens [QuickActionSheet] without
  ///   accidentally overwriting `Completed` with `Watchlist`!
  static void triggerCornerAction(
    BuildContext context, {
    required TrackedMediaItem item,
    required TrackingActionsController actions,
  }) {
    if (item.isOnWatchlist) {
      actions.removeFromWatchlistWithUndo(item.work);
      return;
    }
    if (!item.isInCollection) {
      actions.toggleWatchlist(item.work);
      return;
    }
    showAfterglowQuickActionSheet(context, workId: item.work.id);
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
