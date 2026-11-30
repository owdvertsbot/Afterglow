import '../flexible_watch_date.dart';
import '../half_star_rating.dart';
import '../media_work.dart';
import '../tracked_media_item.dart';
import '../user_media_entry.dart';
import '../user_preferences.dart';
import '../watch_log.dart';

/// Exact pre-mutation state snapshot of a `user_media_entries` row so destructive
/// removals (e.g., swipe-left from Watchlist, removing from Collection, or
/// reconciling auto-status on viewing-log deletion) support lossless `5s Undo`.
final class EntryUndoSnapshot {
  const EntryUndoSnapshot({
    required this.workId,
    required this.hadActiveRow,
    this.previousStatus,
    this.previousIsStatusAutoFromLog = false,
    this.previousStatusPriorToAutoLog,
    this.previousIsFavourite = false,
    this.previousRating,
    this.previousAddedAtMs,
    this.previousCompletedAtMs,
  });

  final String workId;
  final bool hadActiveRow;
  final TrackingStatus? previousStatus;
  final bool previousIsStatusAutoFromLog;
  final TrackingStatus? previousStatusPriorToAutoLog;
  final bool previousIsFavourite;
  final HalfStarRating? previousRating;
  final int? previousAddedAtMs;
  final int? previousCompletedAtMs;
}

/// Composite undo payload returned when deleting a [WatchLog] (`M-3`), capturing
/// both the deleted viewing log and any automatic status reconciliation applied
/// to `user_media_entries` so `5s Undo` restores both atomically.
final class DeletedWatchLogUndo {
  const DeletedWatchLogUndo({
    required this.deletedLog,
    this.reconciledEntrySnapshot,
  });

  final WatchLog deletedLog;
  final EntryUndoSnapshot? reconciledEntrySnapshot;
}

/// Curated discovery feed (`M-7` / `M-8`) keeping `Home` discovery shelves
/// strictly decoupled from arbitrary cached search works and personal tracking.
final class DiscoveryFeed {
  const DiscoveryFeed({
    required this.spotlightWorks,
    required this.curatedWorks,
  });

  final List<MediaWork> spotlightWorks;
  final List<MediaWork> curatedWorks;
}

/// Lightweight per-work tracking overlay pairing an optional active/tombstoned
/// [UserMediaEntry] with resolved [WatchLog]s.
typedef PersonalWorkOverlay = ({
  UserMediaEntry? entry,
  List<ResolvedWatchLog> watchLogs,
});

/// Pure-Dart contract for local catalogue & curated discovery access
/// (`media_works`).
abstract interface class CatalogueRepository {
  /// Curated discovery feed for `Home` (`M-7` / `M-8`), isolated from arbitrary
  /// search-cache entries in `media_works`.
  Stream<DiscoveryFeed> watchDiscoveryFeed();

  Stream<List<MediaWork>> watchAllWorks();
  Future<List<MediaWork>> getAllWorks();
  Future<MediaWork?> getWorkById(String workId);

  /// Transactionally upserts [work] reconciling both primary key `id` and
  /// composite identity `(media_type, tmdb_id)` without orphaning existing
  /// `user_media_entries` or `watch_logs` (`H-4`), returning the stored
  /// canonical local [MediaWork].
  Future<MediaWork> upsertAndResolveWork(MediaWork work);

  Future<void> upsertWork(MediaWork work);
}

/// Pure-Dart contract for local-first library, watchlist, favourites, ratings,
/// and viewing-log persistence (`account_user_id IS NULL` in Milestone 2).
abstract interface class LibraryRepository {
  /// Reactive stream of active Personal Collection items (`isInCollection == true`),
  /// querying only works with active `user_media_entries` (`M-8`).
  Stream<List<TrackedMediaItem>> watchPersonalLibraryItems();

  /// Reactive stream of chronological Viewing Logs (`watch_logs`), independent
  /// of active Collection membership (`H-2` / `M-8`).
  Stream<List<WatchDiaryItem>> watchViewingDiary();

  /// Reactive map of personal tracking state keyed by `workId` for O(1) overlay
  /// onto Discovery or Search items without scanning untracked works (`M-8`).
  Stream<Map<String, PersonalWorkOverlay>> watchTrackedOverlayMap();

  /// Reactive stream of all locally cached works enriched with personal tracking
  /// state (used by Unified Local Search).
  Stream<List<TrackedMediaItem>> watchTrackedCatalogue();

  /// Targeted single-work stream (`WHERE id = :workId`) without scanning the
  /// entire catalogue (`M-8`).
  Stream<TrackedMediaItem?> watchTrackedItem(String workId);

  /// Toggles Watchlist membership:
  /// - If currently on Watchlist, removes from Watchlist (preserving any rating,
  ///   favourite, or movie completion history if present) and returns an
  ///   [EntryUndoSnapshot].
  /// - Otherwise sets explicit status to [TrackingStatus.watchlist].
  Future<({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})>
  toggleWatchlist(String workId);

  /// Explicitly removes a title from Watchlist and returns an [EntryUndoSnapshot]
  /// for `5s Undo` restoration.
  Future<EntryUndoSnapshot> removeFromWatchlist(String workId);

  /// Explicitly sets or clears a title's [TrackingStatus].
  Future<void> setTrackingStatus(String workId, TrackingStatus? status);

  /// Toggles the viewer's personal `isFavourite` heart flag.
  Future<bool> toggleFavourite(String workId);

  /// Updates or clears (`null`) the viewer's overall `0.5–5.0★` personal rating.
  Future<void> setPersonalRating(String workId, HalfStarRating? rating);

  /// Removes a title from the active Personal Collection (`user_media_entries`)
  /// while leaving all historical `watch_logs` intact (`H-2`), returning an
  /// [EntryUndoSnapshot] for `5s Undo`.
  Future<EntryUndoSnapshot> removeFromLibrary(String workId);

  /// Restores an [EntryUndoSnapshot] after the user taps `Undo`.
  Future<void> restoreEntrySnapshot(EntryUndoSnapshot snapshot);

  /// Records a new viewing in `watch_logs` inside a single SQLite transaction,
  /// applying truthful Movie vs. TV Series status transitions (`H-3`) and
  /// recording auto-status provenance (`M-3`).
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

  /// Soft-deletes a viewing log (`deleted_at = now`) and transactionally
  /// reconciles any auto-derived status if the last log for that work was
  /// removed (`M-3`).
  Future<WatchLog?> deleteViewingLog(String logId);

  /// Deletes a viewing log and returns the full [DeletedWatchLogUndo] bundle so
  /// `5s Undo` restores both the viewing log and any reconciled collection
  /// status atomically (`M-3`).
  Future<DeletedWatchLogUndo?> deleteViewingLogWithReconciliation(String logId);

  /// Restores a soft-deleted viewing log (`deleted_at = NULL`).
  Future<void> restoreViewingLog(String logId);

  /// Atomically restores both a deleted viewing log and its [DeletedWatchLogUndo]
  /// entry snapshot (`M-3`).
  Future<void> restoreDeletedWatchLog(DeletedWatchLogUndo undo);
}

/// Pure-Dart contract for device-local preferences (`user_preferences`).
abstract interface class PreferencesRepository {
  Stream<UserPreferences> watchPreferences();
  Future<UserPreferences> getPreferences();
  Future<void> setThemePreference(AppThemePreference preference);
  Future<void> setPreferOriginalTitles(bool enabled);
  Future<void> setHideUnwatchedEpisodeSpoilers(bool enabled);
}
