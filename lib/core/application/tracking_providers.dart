import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/domain.dart';
import 'database_providers.dart';
import 'feedback_controller.dart';

export 'database_providers.dart' show currentLocalDateBuilderProvider;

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

/// Enriched curated discovery state for `HomeScreen` (`M-7` / `M-8`), keeping
/// discovery shelves strictly decoupled from arbitrary cached search works.
final class HomeDiscoveryData {
  const HomeDiscoveryData({
    required this.spotlightItems,
    required this.curatedItems,
    required this.currentlyWatchingItems,
  });

  final List<TrackedMediaItem> spotlightItems;
  final List<TrackedMediaItem> curatedItems;
  final List<TrackedMediaItem> currentlyWatchingItems;
}

TrackedMediaItem _overlayWork(
  MediaWork work,
  Map<String, PersonalWorkOverlay> overlays,
) {
  final PersonalWorkOverlay? overlay = overlays[work.id];
  return TrackedMediaItem(
    work: work,
    entry: overlay?.entry,
    watchLogs: overlay?.watchLogs ?? const <ResolvedWatchLog>[],
  );
}

/// Curated discovery feed (`media_works` curated IDs only — never raw search
/// cache entries).
final StreamProvider<DiscoveryFeed> discoveryFeedProvider =
    StreamProvider<DiscoveryFeed>((Ref ref) {
      return ref.watch(catalogueRepositoryProvider).watchDiscoveryFeed();
    }, retry: (int retryCount, Object error) => null);

/// Lightweight map of personal tracking state keyed by `workId` (`M-8`).
final StreamProvider<Map<String, PersonalWorkOverlay>>
trackedOverlayMapProvider = StreamProvider<Map<String, PersonalWorkOverlay>>((
  Ref ref,
) {
  return ref.watch(libraryRepositoryProvider).watchTrackedOverlayMap();
}, retry: (int retryCount, Object error) => null);

/// Targeted stream of active Personal Collection items (`isInCollection == true`).
final StreamProvider<List<TrackedMediaItem>> _personalCollectionStreamProvider =
    StreamProvider<List<TrackedMediaItem>>((Ref ref) {
      return ref.watch(libraryRepositoryProvider).watchPersonalLibraryItems();
    }, retry: (int retryCount, Object error) => null);

/// Active Personal Collection items (`H-2` / `M-8`).
final Provider<AsyncValue<List<TrackedMediaItem>>>
personalLibraryItemsProvider = Provider<AsyncValue<List<TrackedMediaItem>>>((
  Ref ref,
) {
  return ref.watch(_personalCollectionStreamProvider);
});

/// Targeted stream of chronological Viewing Logs (`watch_logs`), independent of
/// active Collection membership (`H-2` / `M-8`).
final StreamProvider<List<WatchDiaryItem>> _watchDiaryStreamProvider =
    StreamProvider<List<WatchDiaryItem>>((Ref ref) {
      return ref.watch(libraryRepositoryProvider).watchViewingDiary();
    }, retry: (int retryCount, Object error) => null);

/// Chronological Viewing History diary across all logged titles (newest first).
final Provider<AsyncValue<List<WatchDiaryItem>>> watchDiaryItemsProvider =
    Provider<AsyncValue<List<WatchDiaryItem>>>((Ref ref) {
      return ref.watch(_watchDiaryStreamProvider);
    });

/// Curated Home Discovery shelves + active *Currently watching* items (`M-7` / `M-8`).
final Provider<AsyncValue<HomeDiscoveryData>>
homeDiscoveryDataProvider = Provider<AsyncValue<HomeDiscoveryData>>((Ref ref) {
  final AsyncValue<DiscoveryFeed> feedAsync = ref.watch(discoveryFeedProvider);
  final AsyncValue<Map<String, PersonalWorkOverlay>> overlayAsync = ref.watch(
    trackedOverlayMapProvider,
  );
  final AsyncValue<List<TrackedMediaItem>> collectionAsync = ref.watch(
    personalLibraryItemsProvider,
  );

  if (overlayAsync case AsyncError<Map<String, PersonalWorkOverlay>>(
    :final Object error,
    :final StackTrace stackTrace,
  )) {
    return AsyncValue<HomeDiscoveryData>.error(error, stackTrace);
  }
  if (collectionAsync case AsyncError<List<TrackedMediaItem>>(
    :final Object error,
    :final StackTrace stackTrace,
  )) {
    return AsyncValue<HomeDiscoveryData>.error(error, stackTrace);
  }
  if (feedAsync case AsyncError<DiscoveryFeed>(
    :final Object error,
    :final StackTrace stackTrace,
  )) {
    return AsyncValue<HomeDiscoveryData>.error(error, stackTrace);
  }

  if (!feedAsync.hasValue ||
      !overlayAsync.hasValue ||
      !collectionAsync.hasValue) {
    return const AsyncValue<HomeDiscoveryData>.loading();
  }

  final DiscoveryFeed feed = feedAsync.requireValue;
  final Map<String, PersonalWorkOverlay> overlays = overlayAsync.requireValue;
  final List<TrackedMediaItem> collection = collectionAsync.requireValue;

  final List<TrackedMediaItem> spotlights = feed.spotlightWorks
      .map((MediaWork w) => _overlayWork(w, overlays))
      .toList(growable: false);
  final List<TrackedMediaItem> curated = feed.curatedWorks
      .map((MediaWork w) => _overlayWork(w, overlays))
      .toList(growable: false);
  final List<TrackedMediaItem> watchingNow = collection
      .where((TrackedMediaItem item) => item.isWatching)
      .toList(growable: false);

  return AsyncValue<HomeDiscoveryData>.data(
    HomeDiscoveryData(
      spotlightItems: spotlights,
      curatedItems: curated,
      currentlyWatchingItems: watchingNow,
    ),
  );
});

/// Live stream of all locally cached works paired with personal tracking state,
/// used by Unified Local Search (`SearchScreen`).
final StreamProvider<List<TrackedMediaItem>> trackedCatalogueProvider =
    StreamProvider<List<TrackedMediaItem>>((Ref ref) {
      return ref.watch(libraryRepositoryProvider).watchTrackedCatalogue();
    }, retry: (int retryCount, Object error) => null);

/// Targeted single-title SQLite lookup (`WHERE id = :workId`) avoiding
/// full-catalogue fetches and scans (`M-8`).
final trackedItemByIdProvider =
    StreamProvider.family<TrackedMediaItem?, String>((Ref ref, String workId) {
      return ref.watch(libraryRepositoryProvider).watchTrackedItem(workId);
    }, retry: (int retryCount, Object error) => null);

/// Active Watchlist items (`status == watchlist`), derived from the targeted
/// Personal Collection stream (`M-8`).
final Provider<AsyncValue<List<TrackedMediaItem>>> watchlistItemsProvider =
    Provider<AsyncValue<List<TrackedMediaItem>>>((Ref ref) {
      return ref.watch(personalLibraryItemsProvider).whenData((
        List<TrackedMediaItem> collection,
      ) {
        final List<TrackedMediaItem> queued = collection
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

/// Curated starter suggestions for an empty Watchlist, sourced strictly from
/// `homeDiscoveryDataProvider` rather than raw search cache (`M-8`).
final Provider<List<TrackedMediaItem>> watchlistStarterItemsProvider =
    Provider<List<TrackedMediaItem>>((Ref ref) {
      final HomeDiscoveryData? discovery = ref
          .watch(homeDiscoveryDataProvider)
          .asData
          ?.value;
      if (discovery == null) {
        return const <TrackedMediaItem>[];
      }
      return discovery.curatedItems
          .where((TrackedMediaItem item) => !item.hasAnyPersonalActivity)
          .take(6)
          .toList(growable: false);
    });

/// Aggregated personal counts for Library & Profile headers (`H-2`).
final Provider<LibrarySummaryCounts> librarySummaryCountsProvider =
    Provider<LibrarySummaryCounts>((Ref ref) {
      final List<TrackedMediaItem>? collection = ref
          .watch(personalLibraryItemsProvider)
          .asData
          ?.value;
      final List<WatchDiaryItem>? diary = ref
          .watch(watchDiaryItemsProvider)
          .asData
          ?.value;

      int completed = 0;
      int watching = 0;
      int watchlist = 0;
      int favourites = 0;
      for (final TrackedMediaItem item
          in collection ?? const <TrackedMediaItem>[]) {
        if (item.isCompleted) completed++;
        if (item.isWatching) watching++;
        if (item.isOnWatchlist) watchlist++;
        if (item.isFavourite) favourites++;
      }

      return LibrarySummaryCounts(
        totalTracked: collection?.length ?? 0,
        completed: completed,
        watching: watching,
        watchlist: watchlist,
        favourites: favourites,
        watchLogs: diary?.length ?? 0,
      );
    });

/// Live stream of device-local viewer preferences (`user_preferences`).
final StreamProvider<UserPreferences> userPreferencesProvider =
    StreamProvider<UserPreferences>((Ref ref) {
      return ref.watch(preferencesRepositoryProvider).watchPreferences();
    }, retry: (int retryCount, Object error) => null);

class _PendingRatingRequest {
  _PendingRatingRequest({
    required this.work,
    required this.rating,
    required this.showBanner,
  });

  final MediaWork work;
  final HalfStarRating? rating;
  final bool showBanner;
  final List<Completer<void>> waiters = <Completer<void>>[];
}

/// Application workflow controller guarding against rapid duplicate taps,
/// coalescing rapid consecutive rating writes (`H-1`), and coordinating
/// repository mutations with `5s Undo` & confirmation banners.
class TrackingActionsController {
  TrackingActionsController(this._ref);

  final Ref _ref;
  final Set<String> _inFlightLocks = <String>{};
  final Map<String, _PendingRatingRequest> _pendingRatings =
      <String, _PendingRatingRequest>{};
  final Set<String> _activeRatingWorkers = <String>{};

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

  /// Serialises per-work rating writes and coalesces rapid consecutive updates
  /// (`H-1`) so the final intended rating is always persisted in order without
  /// intermediate banner spam or dropped updates.
  Future<void> setRating(
    MediaWork work,
    HalfStarRating? rating, {
    bool showBanner = false,
  }) {
    final Completer<void> waiter = Completer<void>();
    final _PendingRatingRequest existing =
        _pendingRatings[work.id] ??
        _PendingRatingRequest(
          work: work,
          rating: rating,
          showBanner: showBanner,
        );
    final _PendingRatingRequest updated = _PendingRatingRequest(
      work: work,
      rating: rating,
      showBanner: existing.showBanner || showBanner,
    )..waiters.addAll(<Completer<void>>[...existing.waiters, waiter]);
    _pendingRatings[work.id] = updated;

    if (!_activeRatingWorkers.contains(work.id)) {
      _activeRatingWorkers.add(work.id);
      unawaited(_drainPendingRatings(work.id));
    }
    return waiter.future;
  }

  Future<void> _drainPendingRatings(String workId) async {
    try {
      while (_pendingRatings.containsKey(workId)) {
        final _PendingRatingRequest current = _pendingRatings.remove(workId)!;
        try {
          await _libraryRepo.setPersonalRating(current.work.id, current.rating);
          // Only display a confirmation banner when no newer rating change has
          // already superseded this write in the queue.
          if (current.showBanner && !_pendingRatings.containsKey(workId)) {
            _feedback.showConfirmation(
              current.rating == null
                  ? 'Cleared rating for "${current.work.title}"'
                  : 'Rated "${current.work.title}" ${current.rating!.displayLabel}★',
            );
          }
          for (final Completer<void> w in current.waiters) {
            if (!w.isCompleted) w.complete();
          }
        } on DomainValidationException catch (validation) {
          _feedback.showError(validation.userMessage);
          for (final Completer<void> w in current.waiters) {
            if (!w.isCompleted) w.complete();
          }
        } on StorageFailure catch (failure) {
          _feedback.showError(failure.userMessage);
          for (final Completer<void> w in current.waiters) {
            if (!w.isCompleted) w.complete();
          }
        }
      }
    } finally {
      _activeRatingWorkers.remove(workId);
    }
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
            message: 'Removed "${work.title}" from Collection',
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
        final DeletedWatchLogUndo? undoBundle = await _libraryRepo
            .deleteViewingLogWithReconciliation(logId);
        if (undoBundle != null) {
          _feedback.showUndoable(
            message:
                'Removed viewing log (${undoBundle.deletedLog.watchDate.formatCompact()})',
            onUndo: () async {
              await _libraryRepo.restoreDeletedWatchLog(undoBundle);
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
