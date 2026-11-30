import 'half_star_rating.dart';
import 'media_work.dart';
import 'user_media_entry.dart';
import 'watch_log.dart';

/// Composite pure-Dart read model uniting a canonical [MediaWork] with its
/// active personal [UserMediaEntry] and resolved [WatchLog] history.
final class TrackedMediaItem {
  const TrackedMediaItem({
    required this.work,
    this.entry,
    this.watchLogs = const <ResolvedWatchLog>[],
  });

  final MediaWork work;
  final UserMediaEntry? entry;

  /// Active viewing logs ordered newest-first.
  final List<ResolvedWatchLog> watchLogs;

  TrackingStatus? get status =>
      (entry != null && !entry!.isDeleted) ? entry!.status : null;

  bool get isOnWatchlist => status == TrackingStatus.watchlist;

  bool get isWatching => status == TrackingStatus.watching;

  bool get isCompleted => status == TrackingStatus.completed;

  bool get isFavourite =>
      entry != null && !entry!.isDeleted && entry!.isFavourite;

  /// Current personal half-star rating (`0.5–5.0★`), if rated by the viewer.
  HalfStarRating? get personalRating =>
      (entry != null && !entry!.isDeleted) ? entry!.rating : null;

  /// Derived total number of active logged viewings (`0, 1, 2...`).
  int get watchCount => watchLogs.length;

  /// Whether a non-deleted `user_media_entries` tracking record exists.
  bool get hasTrackingEntry => entry != null && !entry!.isDeleted;

  /// Whether at least one non-deleted viewing log exists in `watch_logs`.
  bool get hasViewingHistory => watchLogs.isNotEmpty;

  /// Whether the work as a whole has been completed (`status == completed`, or
  /// for a standalone movie, at least one viewing log exists).
  ///
  /// For TV series prior to Milestone 5 episode tracking (`H-3`), a single
  /// viewing log never implies the entire multi-season series is completed.
  bool get hasBeenWatched =>
      isCompleted ||
      (work.mediaType == MediaType.movie && watchLogs.isNotEmpty);

  /// Active Collection membership (`H-2`): `true` strictly when the viewer has
  /// an active `user_media_entries` record (status, favourite, or personal
  /// rating). Independent of [hasViewingHistory] so removing a title from
  /// Collection preserves its viewing diary.
  bool get isInCollection => entry != null && entry!.isActiveInCollection;

  /// Alias retained for active Collection membership (`H-2`).
  bool get isInPersonalLibrary => isInCollection;

  /// Whether the viewer has either active Collection membership or historical
  /// viewing logs for this work.
  bool get hasAnyPersonalActivity => isInCollection || hasViewingHistory;

  ResolvedWatchLog? get latestWatchLog =>
      watchLogs.isEmpty ? null : watchLogs.first;

  /// Timestamp used for "Recently Updated" sorting in Collection.
  int get lastActivityMs {
    int latest = 0;
    if (entry != null && !entry!.isDeleted) {
      latest = entry!.latestEditMs;
    }
    if (watchLogs.isNotEmpty && watchLogs.first.log.clientEditedAtMs > latest) {
      latest = watchLogs.first.log.clientEditedAtMs;
    }
    return latest;
  }
}

/// Flattened diary entry pairing a [ResolvedWatchLog] with its [MediaWork] and
/// current [UserMediaEntry] for chronological Viewing History display.
final class WatchDiaryItem {
  const WatchDiaryItem({
    required this.work,
    required this.resolvedLog,
    this.entry,
  });

  final MediaWork work;
  final ResolvedWatchLog resolvedLog;
  final UserMediaEntry? entry;
}
