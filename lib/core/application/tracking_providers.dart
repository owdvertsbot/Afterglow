import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/domain.dart';
import 'database_providers.dart';
import 'feedback_controller.dart';

/// Summary counts displayed in Library and Profile headers.
final class LibrarySummaryCounts {
  const LibrarySummaryCounts({
    this.totalTracked = 0,
    this.completed = 0,
    this.watching = 0,
    this.watchlist = 0,
    this.favourites = 0,
    this.watchLogs = 0,
  });

  final int totalTracked;
  final int completed;
  final int watching;
  final int watchlist;
  final int favourites;
  final int watchLogs;
}

/// Live stream of all locally cached works paired with personal tracking state
/// and resolved viewing history.
final StreamProvider<List<TrackedMediaItem>> trackedCatalogueProvider =
    StreamProvider<List<TrackedMediaItem>>((Ref ref) {
      return ref.watch(libraryRepositoryProvider).watchTrackedCatalogue();
    }, retry: (int retryCount, Object error) => null);

/// Granular per-title lookup avoiding full-screen rebuilds when a single work
/// changes.
final trackedItemByIdProvider =
    Provider.family<AsyncValue<TrackedMediaItem?>, String>((
      Ref ref,
      String workId,
    ) {
      final AsyncValue<List<TrackedMediaItem>> catalogueAsync = ref.watch(
        trackedCatalogueProvider,
      );
      return catalogueAsync.whenData((List<TrackedMediaItem> items) {
        for (final TrackedMediaItem item in items) {
          if (item.work.id == workId) {
            return item;
          }
        }
        return null;
      });
    });

/// Active Watchlist items (`status == watchlist`).
final Provider<AsyncValue<List<TrackedMediaItem>>> watchlistItemsProvider =
    Provider<AsyncValue<List<TrackedMediaItem>>>((Ref ref) {
      return ref.watch(trackedCatalogueProvider).whenData((
        List<TrackedMediaItem> items,
      ) {
        final List<TrackedMediaItem> queued = items
            .where((TrackedMediaItem item) => item.isOnWatchlist)
            .toList();
        queued.sort((TrackedMediaItem a, TrackedMediaItem b) {
          final int aAdded = a.entry?.addedAtMs ?? 0;
          final int bAdded = b.entry?.addedAtMs ?? 0;
          return bAdded.compareTo(aAdded);
        });
        return queued;
      });
    });

/// Active Personal Library items (any active status, favourite, rating, or log).
final Provider<AsyncValue<List<TrackedMediaItem>>>
personalLibraryItemsProvider = Provider<AsyncValue<List<TrackedMediaItem>>>((
  Ref ref,
) {
  return ref.watch(trackedCatalogueProvider).whenData((
    List<TrackedMediaItem> items,
  ) {
    final List<TrackedMediaItem> tracked = items
        .where((TrackedMediaItem item) => item.isInPersonalLibrary)
        .toList();
    tracked.sort(
      (TrackedMediaItem a, TrackedMediaItem b) =>
          b.lastActivityMs.compareTo(a.lastActivityMs),
    );
    return tracked;
  });
});

/// Chronological Viewing History diary across all logged titles (newest first).
final Provider<AsyncValue<List<WatchDiaryItem>>>
watchDiaryItemsProvider = Provider<AsyncValue<List<WatchDiaryItem>>>((Ref ref) {
  return ref.watch(trackedCatalogueProvider).whenData((
    List<TrackedMediaItem> items,
  ) {
    final List<WatchDiaryItem> diary = <WatchDiaryItem>[];
    for (final TrackedMediaItem item in items) {
      for (final ResolvedWatchLog log in item.watchLogs) {
        diary.add(
          WatchDiaryItem(work: item.work, resolvedLog: log, entry: item.entry),
        );
      }
    }
    diary.sort(
      (WatchDiaryItem a, WatchDiaryItem b) =>
          WatchHistoryPolicy.compareNewestFirst(a.resolvedLog, b.resolvedLog),
    );
    return diary;
  });
});

/// Aggregated personal counts for Library & Profile headers.
final Provider<LibrarySummaryCounts> librarySummaryCountsProvider =
    Provider<LibrarySummaryCounts>((Ref ref) {
      final AsyncValue<List<TrackedMediaItem>> catalogueAsync = ref.watch(
        trackedCatalogueProvider,
      );
      return catalogueAsync.maybeWhen(
        data: (List<TrackedMediaItem> items) {
          int totalTracked = 0;
          int completed = 0;
          int watching = 0;
          int watchlist = 0;
          int favourites = 0;
          int watchLogs = 0;
          for (final TrackedMediaItem item in items) {
            if (item.isInPersonalLibrary) totalTracked++;
            if (item.isCompleted) completed++;
            if (item.isWatching) watching++;
            if (item.isOnWatchlist) watchlist++;
            if (item.isFavourite) favourites++;
            watchLogs += item.watchCount;
          }
          return LibrarySummaryCounts(
            totalTracked: totalTracked,
            completed: completed,
            watching: watching,
            watchlist: watchlist,
            favourites: favourites,
            watchLogs: watchLogs,
          );
        },
        orElse: () => const LibrarySummaryCounts(),
      );
    });

/// Live stream of device-local viewer preferences (`user_preferences`).
final StreamProvider<UserPreferences> userPreferencesProvider =
    StreamProvider<UserPreferences>((Ref ref) {
      return ref.watch(preferencesRepositoryProvider).watchPreferences();
    }, retry: (int retryCount, Object error) => null);

/// Application workflow controller guarding against rapid duplicate taps and
/// coordinating repository mutations with `5s Undo` & confirmation banners.
class TrackingActionsController {
  TrackingActionsController(this._ref);

  final Ref _ref;
  final Set<String> _inFlightLocks = <String>{};

  LibraryRepository get _libraryRepo => _ref.read(libraryRepositoryProvider);
  PreferencesRepository get _prefsRepo =>
      _ref.read(preferencesRepositoryProvider);
  FeedbackBannerNotifier get _feedback =>
      _ref.read(feedbackBannerProvider.notifier);

  bool isOperationInFlight(String lockKey) => _inFlightLocks.contains(lockKey);

  Future<bool> toggleWatchlist(MediaWork work) async {
    return _runLocked<bool>(
      'watchlist:${work.id}',
      fallbackOnBusy: false,
      action: () async {
        final ({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot}) result =
            await _libraryRepo.toggleWatchlist(work.id);
        if (result.addedToWatchlist) {
          _feedback.showConfirmation('Saved "${work.title}" to Watchlist');
        } else {
          _feedback.showUndoable(
            message: 'Removed "${work.title}" from Watchlist',
            onUndo: () async {
              await _libraryRepo.restoreEntrySnapshot(result.undoSnapshot);
            },
          );
        }
        return result.addedToWatchlist;
      },
    );
  }

  Future<void> removeFromWatchlistWithUndo(MediaWork work) async {
    await _runLocked<void>(
      'watchlist:${work.id}',
      fallbackOnBusy: null,
      action: () async {
        final EntryUndoSnapshot snapshot = await _libraryRepo
            .removeFromWatchlist(work.id);
        if (snapshot.hadActiveRow) {
          _feedback.showUndoable(
            message: 'Removed "${work.title}" from Watchlist',
            onUndo: () async {
              await _libraryRepo.restoreEntrySnapshot(snapshot);
            },
          );
        }
      },
    );
  }

  Future<void> setStatus(
    MediaWork work,
    TrackingStatus? status, {
    bool showBanner = true,
  }) async {
    await _runLocked<void>(
      'status:${work.id}',
      fallbackOnBusy: null,
      action: () async {
        await _libraryRepo.setTrackingStatus(work.id, status);
        if (showBanner) {
          final String msg = status == null
              ? 'Cleared status for "${work.title}"'
              : 'Marked "${work.title}" as ${status.displayLabel}';
          _feedback.showConfirmation(msg);
        }
      },
    );
  }

  Future<void> toggleFavourite(MediaWork work) async {
    await _runLocked<void>(
      'fav:${work.id}',
      fallbackOnBusy: null,
      action: () async {
        final bool nowFavourite = await _libraryRepo.toggleFavourite(work.id);
        _feedback.showConfirmation(
          nowFavourite
              ? 'Added "${work.title}" to Favourites'
              : 'Removed "${work.title}" from Favourites',
        );
      },
    );
  }

  Future<void> setRating(
    MediaWork work,
    HalfStarRating? rating, {
    bool showBanner = false,
  }) async {
    await _runLocked<void>(
      'rating:${work.id}',
      fallbackOnBusy: null,
      action: () async {
        await _libraryRepo.setPersonalRating(work.id, rating);
        if (showBanner) {
          _feedback.showConfirmation(
            rating == null
                ? 'Cleared rating for "${work.title}"'
                : 'Rated "${work.title}" ${rating.displayLabel}★',
          );
        }
      },
    );
  }

  Future<void> removeFromLibraryWithUndo(MediaWork work) async {
    await _runLocked<void>(
      'removeLib:${work.id}',
      fallbackOnBusy: null,
      action: () async {
        final EntryUndoSnapshot snapshot = await _libraryRepo.removeFromLibrary(
          work.id,
        );
        if (snapshot.hadActiveRow) {
          _feedback.showUndoable(
            message: 'Removed "${work.title}" from Library',
            onUndo: () async {
              await _libraryRepo.restoreEntrySnapshot(snapshot);
            },
          );
        }
      },
    );
  }

  Future<WatchLog?> logViewing({
    required MediaWork work,
    required FlexibleWatchDate watchDate,
    HalfStarRating? rating,
    bool updateOverallRating = true,
    bool? isRewatchOverride,
    bool markCompletedIfQueued = true,
  }) async {
    return _runLocked<WatchLog?>(
      'log:${work.id}',
      fallbackOnBusy: null,
      rethrowValidation: true,
      action: () async {
        final WatchLog created = await _libraryRepo.logViewing(
          workId: work.id,
          watchDate: watchDate,
          rating: rating,
          updateOverallRating: updateOverallRating,
          isRewatchOverride: isRewatchOverride,
          markCompletedIfQueued: markCompletedIfQueued,
        );
        _feedback.showConfirmation(
          'Logged "${work.title}" · ${watchDate.formatCompact()}',
        );
        return created;
      },
    );
  }

  Future<WatchLog?> updateViewingLog({
    required MediaWork work,
    required String logId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? ratingAtLog,
    bool? isRewatchOverride,
    bool syncOverallRating = false,
  }) async {
    return _runLocked<WatchLog?>(
      'editLog:$logId',
      fallbackOnBusy: null,
      rethrowValidation: true,
      action: () async {
        final WatchLog updated = await _libraryRepo.updateViewingLog(
          logId: logId,
          watchDate: watchDate,
          ratingAtLog: ratingAtLog,
          isRewatchOverride: isRewatchOverride,
          syncOverallRating: syncOverallRating,
        );
        _feedback.showConfirmation('Updated viewing log for "${work.title}"');
        return updated;
      },
    );
  }

  Future<void> deleteViewingLogWithUndo({
    required MediaWork work,
    required String logId,
  }) async {
    await _runLocked<void>(
      'delLog:$logId',
      fallbackOnBusy: null,
      action: () async {
        final WatchLog? deleted = await _libraryRepo.deleteViewingLog(logId);
        if (deleted != null) {
          _feedback.showUndoable(
            message:
                'Removed viewing log (${deleted.watchDate.formatCompact()})',
            onUndo: () async {
              await _libraryRepo.restoreViewingLog(deleted.id);
            },
          );
        }
      },
    );
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    try {
      await _prefsRepo.setThemePreference(preference);
    } on StorageFailure catch (failure) {
      _feedback.showError(failure.userMessage);
    }
  }

  Future<void> setPreferOriginalTitles(bool enabled) async {
    try {
      await _prefsRepo.setPreferOriginalTitles(enabled);
    } on StorageFailure catch (failure) {
      _feedback.showError(failure.userMessage);
    }
  }

  Future<void> setHideUnwatchedEpisodeSpoilers(bool enabled) async {
    try {
      await _prefsRepo.setHideUnwatchedEpisodeSpoilers(enabled);
    } on StorageFailure catch (failure) {
      _feedback.showError(failure.userMessage);
    }
  }

  Future<T> _runLocked<T>(
    String lockKey, {
    required T fallbackOnBusy,
    required Future<T> Function() action,
    bool rethrowValidation = false,
  }) async {
    if (_inFlightLocks.contains(lockKey)) {
      return fallbackOnBusy;
    }
    _inFlightLocks.add(lockKey);
    try {
      return await action();
    } on DomainValidationException catch (validation) {
      if (rethrowValidation) {
        rethrow;
      }
      _feedback.showError(validation.userMessage);
      return fallbackOnBusy;
    } on StorageFailure catch (failure) {
      _feedback.showError(failure.userMessage);
      return fallbackOnBusy;
    } finally {
      _inFlightLocks.remove(lockKey);
    }
  }
}

final Provider<TrackingActionsController> trackingActionsProvider =
    Provider<TrackingActionsController>((Ref ref) {
      return TrackingActionsController(ref);
    });
