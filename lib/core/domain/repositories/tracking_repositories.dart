import '../flexible_watch_date.dart';
import '../half_star_rating.dart';
import '../media_work.dart';
import '../tracked_media_item.dart';
import '../user_media_entry.dart';
import '../user_preferences.dart';
import '../watch_log.dart';

/// Exact pre-mutation state snapshot of a `user_media_entries` row so destructive
/// removals (e.g., swipe-left from Watchlist or removing from Library) support
/// lossless `5s Undo` restoration.
final class EntryUndoSnapshot {
  const EntryUndoSnapshot({
    required this.workId,
    required this.hadActiveRow,
    this.previousStatus,
    this.previousIsFavourite = false,
    this.previousRating,
    this.previousAddedAtMs,
    this.previousCompletedAtMs,
  });

  final String workId;
  final bool hadActiveRow;
  final TrackingStatus? previousStatus;
  final bool previousIsFavourite;
  final HalfStarRating? previousRating;
  final int? previousAddedAtMs;
  final int? previousCompletedAtMs;
}

/// Pure-Dart contract for local catalogue access (`media_works`).
abstract interface class CatalogueRepository {
  Stream<List<MediaWork>> watchAllWorks();
  Future<List<MediaWork>> getAllWorks();
  Future<MediaWork?> getWorkById(String workId);
  Future<void> upsertWork(MediaWork work);
}

/// Pure-Dart contract for local-first library, watchlist, favourites, ratings,
/// and viewing-log persistence (`account_user_id IS NULL` in Milestone 2).
abstract interface class LibraryRepository {
  /// Reactive stream of all works paired with their active local tracking entry
  /// and resolved viewing history.
  Stream<List<TrackedMediaItem>> watchTrackedCatalogue();

  /// Reactive stream of a single work's tracking state and viewing logs.
  Stream<TrackedMediaItem?> watchTrackedItem(String workId);

  /// Toggles Watchlist membership:
  /// - If currently on Watchlist, removes from Watchlist (preserving any rating,
  ///   favourite, or completed history if present) and returns an
  ///   [EntryUndoSnapshot].
  /// - Otherwise sets status to [TrackingStatus.watchlist].
  Future<({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})>
  toggleWatchlist(String workId);

  /// Explicitly removes a title from Watchlist and returns an [EntryUndoSnapshot]
  /// for `5s Undo` restoration.
  Future<EntryUndoSnapshot> removeFromWatchlist(String workId);

  /// Sets or clears a title's [TrackingStatus].
  Future<void> setTrackingStatus(String workId, TrackingStatus? status);

  /// Toggles the viewer's personal `isFavourite` heart flag.
  Future<bool> toggleFavourite(String workId);

  /// Updates or clears (`null`) the viewer's overall `0.5–5.0★` personal rating.
  Future<void> setPersonalRating(String workId, HalfStarRating? rating);

  /// Soft-deletes the entire `user_media_entries` tracking record for [workId]
  /// (returning an [EntryUndoSnapshot] for `5s Undo`).
  Future<EntryUndoSnapshot> removeFromLibrary(String workId);

  /// Restores an [EntryUndoSnapshot] after the user taps `Undo`.
  Future<void> restoreEntrySnapshot(EntryUndoSnapshot snapshot);

  /// Records a new viewing in `watch_logs` inside a single SQLite transaction,
  /// updating collection status (e.g., moving `watchlist` -> `completed` when
  /// [markCompletedIfQueued] is `true`) and optionally updating the overall
  /// personal rating.
  Future<WatchLog> logViewing({
    required String workId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? rating,
    bool updateOverallRating = true,
    bool? isRewatchOverride,
    bool markCompletedIfQueued = true,
  });

  /// Edits an existing viewing log's date, rating snapshot, or rewatch override.
  Future<WatchLog> updateViewingLog({
    required String logId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? ratingAtLog,
    bool? isRewatchOverride,
    bool syncOverallRating = false,
  });

  /// Soft-deletes a viewing log (`deleted_at = now`), returning the deleted
  /// [WatchLog] so the user can restore it within the `5s Undo` window.
  Future<WatchLog?> deleteViewingLog(String logId);

  /// Restores a soft-deleted viewing log (`deleted_at = NULL`).
  Future<void> restoreViewingLog(String logId);
}

/// Pure-Dart contract for device-local preferences (`user_preferences`).
abstract interface class PreferencesRepository {
  Stream<UserPreferences> watchPreferences();
  Future<UserPreferences> getPreferences();
  Future<void> setThemePreference(AppThemePreference preference);
  Future<void> setPreferOriginalTitles(bool enabled);
  Future<void> setHideUnwatchedEpisodeSpoilers(bool enabled);
}
