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

  /// Whether the viewer has either marked this work `Completed` or recorded at
  /// least one viewing log.
  bool get hasBeenWatched => isCompleted || watchLogs.isNotEmpty;

  /// Whether this title appears in the viewer's Personal Library (any active
  /// tracking status, favourite, personal rating, or viewing log).
  bool get isInPersonalLibrary =>
      (entry != null && entry!.isActiveInCollection) || watchLogs.isNotEmpty;

  ResolvedWatchLog? get latestWatchLog =>
      watchLogs.isEmpty ? null : watchLogs.first;

  /// Timestamp used for "Recently Updated" sorting in Library.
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
