import 'dart:async';

import 'package:afterglow/core/application/database_providers.dart';
import 'package:afterglow/core/application/feedback_controller.dart';
import 'package:afterglow/core/application/tracking_providers.dart';
import 'package:afterglow/core/data/database/afterglow_database.dart';
import 'package:afterglow/core/data/fixtures/local_preview_catalogue.dart';
import 'package:afterglow/core/data/repositories/drift_catalogue_repository.dart';
import 'package:afterglow/core/data/repositories/drift_library_repository.dart';
import 'package:afterglow/core/domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Delegating wrapper around [DriftLibraryRepository] that adds a small async
/// delay to [setPersonalRating] so rapid concurrent calls overlap deterministically.
final class _DelayedRatingLibraryRepository implements LibraryRepository {
  _DelayedRatingLibraryRepository(this._inner, {required this.writeDelay});

  final DriftLibraryRepository _inner;
  final Duration writeDelay;
  final List<HalfStarRating?> recordedWrites = <HalfStarRating?>[];

  @override
  Future<void> setPersonalRating(String workId, HalfStarRating? rating) async {
    await Future<void>.delayed(writeDelay);
    recordedWrites.add(rating);
    await _inner.setPersonalRating(workId, rating);
  }

  @override
  Stream<List<TrackedMediaItem>> watchPersonalLibraryItems() =>
      _inner.watchPersonalLibraryItems();

  @override
  Stream<List<WatchDiaryItem>> watchViewingDiary() =>
      _inner.watchViewingDiary();

  @override
  Stream<Map<String, PersonalWorkOverlay>> watchTrackedOverlayMap() =>
      _inner.watchTrackedOverlayMap();

  @override
  Stream<List<TrackedMediaItem>> watchTrackedCatalogue() =>
      _inner.watchTrackedCatalogue();

  @override
  Stream<TrackedMediaItem?> watchTrackedItem(String workId) =>
      _inner.watchTrackedItem(workId);

  @override
  Future<({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})>
  toggleWatchlist(String workId) => _inner.toggleWatchlist(workId);

  @override
  Future<EntryUndoSnapshot> removeFromWatchlist(String workId) =>
      _inner.removeFromWatchlist(workId);

  @override
  Future<void> setTrackingStatus(String workId, TrackingStatus? status) =>
      _inner.setTrackingStatus(workId, status);

  @override
  Future<bool> toggleFavourite(String workId) => _inner.toggleFavourite(workId);

  @override
  Future<EntryUndoSnapshot> removeFromLibrary(String workId) =>
      _inner.removeFromLibrary(workId);

  @override
  Future<void> restoreEntrySnapshot(EntryUndoSnapshot snapshot) =>
      _inner.restoreEntrySnapshot(snapshot);

  @override
  Future<WatchLog> logViewing({
    required String workId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? rating,
    bool updateOverallRating = true,
    bool? isRewatchOverride,
    bool markCompletedIfQueued = true,
  }) => _inner.logViewing(
    workId: workId,
    watchDate: watchDate,
    rating: rating,
    updateOverallRating: updateOverallRating,
    isRewatchOverride: isRewatchOverride,
    markCompletedIfQueued: markCompletedIfQueued,
  );

  @override
  Future<WatchLog> updateViewingLog({
    required String logId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? ratingAtLog,
    bool? isRewatchOverride,
    bool syncOverallRating = false,
  }) => _inner.updateViewingLog(
    logId: logId,
    watchDate: watchDate,
    ratingAtLog: ratingAtLog,
    isRewatchOverride: isRewatchOverride,
    syncOverallRating: syncOverallRating,
  );

  @override
  Future<WatchLog?> deleteViewingLog(String logId) =>
      _inner.deleteViewingLog(logId);

  @override
  Future<DeletedWatchLogUndo?> deleteViewingLogWithReconciliation(
    String logId,
  ) => _inner.deleteViewingLogWithReconciliation(logId);

  @override
  Future<void> restoreViewingLog(String logId) =>
      _inner.restoreViewingLog(logId);

  @override
  Future<void> restoreDeletedWatchLog(DeletedWatchLogUndo undo) =>
      _inner.restoreDeletedWatchLog(undo);
}

void main() {
  const String duneId = '018f0000-0000-7000-8000-000000000001';
  const String severanceId = '018f0000-0000-7000-8000-000000000004';
  const String frierenId = '018f0000-0000-7000-8000-000000000005';

  group('H-1: Deterministic Coalesced Half-Star Rating Persistence', () {
    test('rapid consecutive setRating calls coalesce to the final intended value without dropping updates or spamming banners', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);

      final _DelayedRatingLibraryRepository delayedRepo =
          _DelayedRatingLibraryRepository(
            DriftLibraryRepository(db),
            writeDelay: const Duration(milliseconds: 25),
          );

      final ProviderContainer container = ProviderContainer(
        overrides: [
          afterglowDatabaseProvider.overrideWithValue(db),
          libraryRepositoryProvider.overrideWithValue(delayedRepo),
        ],
      );
      addTearDown(container.dispose);

      final List<String> bannerMessages = <String>[];
      container.listen<FeedbackBannerMessage?>(feedbackBannerProvider, (
        FeedbackBannerMessage? previous,
        FeedbackBannerMessage? next,
      ) {
        if (next != null) {
          bannerMessages.add(next.message);
        }
      });

      final MediaWork dune = LocalPreviewCatalogue.seedWorks.firstWhere(
        (MediaWork w) => w.id == duneId,
      );
      final TrackingActionsController actions = container.read(
        trackingActionsProvider,
      );

      // Fire 5 rapid consecutive changes while the first write is still in flight
      final List<Future<void>> futures = <Future<void>>[
        actions.setRating(
          dune,
          HalfStarRating.fromStars(1.0),
          showBanner: true,
        ),
        actions.setRating(
          dune,
          HalfStarRating.fromStars(2.5),
          showBanner: true,
        ),
        actions.setRating(
          dune,
          HalfStarRating.fromStars(3.5),
          showBanner: true,
        ),
        actions.setRating(dune, null, showBanner: true),
        actions.setRating(
          dune,
          HalfStarRating.fromStars(4.5),
          showBanner: true,
        ),
      ];
      await Future.wait(futures);

      final TrackedMediaItem persisted = (await delayedRepo
          .watchTrackedItem(duneId)
          .first)!;
      expect(persisted.personalRating, equals(HalfStarRating.fromStars(4.5)));
      // First write (1.0) ran immediately; intermediate (2.5, 3.5, null) coalesced
      // into a single trailing write (4.5), emitting only 1 final banner!
      expect(
        delayedRepo.recordedWrites,
        equals(<HalfStarRating?>[
          HalfStarRating.fromStars(1.0),
          HalfStarRating.fromStars(4.5),
        ]),
      );
      expect(bannerMessages, equals(<String>['Rated "Dune: Part Two" 4.5★']));

      // Rapid sequence ending on Clear (null) persists null cleanly
      bannerMessages.clear();
      await Future.wait(<Future<void>>[
        actions.setRating(
          dune,
          HalfStarRating.fromStars(5.0),
          showBanner: true,
        ),
        actions.setRating(
          dune,
          HalfStarRating.fromStars(3.0),
          showBanner: true,
        ),
        actions.setRating(dune, null, showBanner: true),
      ]);

      final TrackedMediaItem afterClear = (await delayedRepo
          .watchTrackedItem(duneId)
          .first)!;
      expect(afterClear.personalRating, isNull);
      expect(
        bannerMessages,
        equals(<String>['Cleared rating for "Dune: Part Two"']),
      );
    });
  });

  group('H-2: Independent Collection Membership vs. Viewing History', () {
    test('removing a title from Collection removes it from Personal Library while preserving watch_logs, Undo, and future re-addition', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(db);

      await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
        rating: HalfStarRating.fromStars(4.5),
      );
      await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.exactDay(year: 2026, month: 3, day: 10),
        rating: HalfStarRating.fromStars(5.0),
      );
      await repo.toggleFavourite(duneId);

      List<TrackedMediaItem> collection = await repo
          .watchPersonalLibraryItems()
          .first;
      List<WatchDiaryItem> diary = await repo.watchViewingDiary().first;
      expect(
        collection.map((TrackedMediaItem i) => i.work.id),
        contains(duneId),
      );
      expect(diary, hasLength(2));

      // Remove from Collection: must leave Personal Library Collection AND preserve all watch_logs!
      final EntryUndoSnapshot undoSnapshot = await repo.removeFromLibrary(
        duneId,
      );
      expect(undoSnapshot.hadActiveRow, isTrue);

      collection = await repo.watchPersonalLibraryItems().first;
      diary = await repo.watchViewingDiary().first;
      final TrackedMediaItem removedDune = (await repo
          .watchTrackedItem(duneId)
          .first)!;

      expect(collection, isEmpty);
      expect(removedDune.isInCollection, isFalse);
      expect(removedDune.hasViewingHistory, isTrue);
      expect(removedDune.watchCount, 2);
      expect(diary, hasLength(2));

      // Undo restores exact prior Collection status, Favourite, and 5.0★ rating
      await repo.restoreEntrySnapshot(undoSnapshot);
      final TrackedMediaItem restoredDune = (await repo
          .watchTrackedItem(duneId)
          .first)!;
      expect(restoredDune.isInCollection, isTrue);
      expect(restoredDune.isCompleted, isTrue);
      expect(restoredDune.isFavourite, isTrue);
      expect(
        restoredDune.personalRating,
        equals(HalfStarRating.fromStars(5.0)),
      );
      expect(restoredDune.watchCount, 2);

      // Remove again, then re-add via Watchlist: keeps original 2 logs without duplicating history
      await repo.removeFromLibrary(duneId);
      await repo.toggleWatchlist(duneId);
      final TrackedMediaItem reQueuedDune = (await repo
          .watchTrackedItem(duneId)
          .first)!;
      expect(reQueuedDune.isInCollection, isTrue);
      expect(reQueuedDune.isOnWatchlist, isTrue);
      expect(reQueuedDune.watchCount, 2);

      // Deleting a viewing log on an explicitly collected item preserves Collection membership
      await repo.setTrackingStatus(frierenId, TrackingStatus.watching);
      await repo.setPersonalRating(frierenId, HalfStarRating.fromStars(4.5));
      final WatchLog frierenLog = await repo.logViewing(
        workId: frierenId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2025),
      );
      await repo.deleteViewingLogWithReconciliation(frierenLog.id);
      final TrackedMediaItem frierenAfterDelete = (await repo
          .watchTrackedItem(frierenId)
          .first)!;
      expect(frierenAfterDelete.isInCollection, isTrue);
      expect(frierenAfterDelete.isWatching, isTrue);
      expect(
        frierenAfterDelete.personalRating,
        equals(HalfStarRating.fromStars(4.5)),
      );
    });
  });

  group('H-3 & M-3: Truthful TV Series Semantics & Auto-Status Log Reconciliation', () {
    test('logging viewings on a TV series sets Watching (never auto-Completed) while preserving explicit statuses', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(db);

      // 1. Untracked TV series -> Watching (never Completed)
      final WatchLog firstTvLog = await repo.logViewing(
        workId: severanceId,
        watchDate: FlexibleWatchDate.yearMonth(year: 2025, month: 2),
        rating: HalfStarRating.fromStars(4.5),
      );
      TrackedMediaItem sev = (await repo.watchTrackedItem(severanceId).first)!;
      expect(sev.isWatching, isTrue);
      expect(sev.isCompleted, isFalse);
      expect(sev.hasBeenWatched, isFalse);
      expect(sev.hasViewingHistory, isTrue);
      expect(sev.entry?.isStatusAutoFromLog, isTrue);

      // 2. Rewatch on TV series keeps Watching and increments watchCount
      final WatchLog secondTvLog = await repo.logViewing(
        workId: severanceId,
        watchDate: FlexibleWatchDate.yearMonth(year: 2026, month: 1),
      );
      sev = (await repo.watchTrackedItem(severanceId).first)!;
      expect(sev.watchCount, 2);
      expect(sev.watchLogs.first.isRewatch, isTrue);
      expect(sev.isWatching, isTrue);
      expect(sev.isCompleted, isFalse);

      // Cleanup logs to test explicit Paused / Dropped / Completed preservation
      await repo.deleteViewingLogWithReconciliation(secondTvLog.id);
      await repo.deleteViewingLogWithReconciliation(firstTvLog.id);

      for (final TrackingStatus explicit in <TrackingStatus>[
        TrackingStatus.paused,
        TrackingStatus.dropped,
        TrackingStatus.completed,
      ]) {
        await repo.setTrackingStatus(frierenId, explicit);
        await repo.logViewing(
          workId: frierenId,
          watchDate: FlexibleWatchDate.yearOnly(year: 2025),
        );
        final TrackedMediaItem frieren = (await repo
            .watchTrackedItem(frierenId)
            .first)!;
        expect(frieren.status, explicit);
        expect(frieren.entry?.isStatusAutoFromLog, isFalse);
      }
    });

    test('deleting auto-status viewing logs reconciles status back to null or Watchlist and supports atomic Undo (M-3)', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(db);

      // Case A: Untracked movie auto-completed by sole viewing log (no rating/fav)
      final WatchLog autoMovieLog = await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
      );
      TrackedMediaItem dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.isInCollection, isTrue);
      expect(dune.entry?.isStatusAutoFromLog, isTrue);

      final DeletedWatchLogUndo? undoA = await repo
          .deleteViewingLogWithReconciliation(autoMovieLog.id);
      expect(undoA, isNotNull);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.status, isNull);
      expect(dune.isInCollection, isFalse);
      expect(dune.watchCount, 0);

      // Atomic Undo restores both the viewing log AND Completed status
      await repo.restoreDeletedWatchLog(undoA!);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.isInCollection, isTrue);
      expect(dune.watchCount, 1);

      // Clean up Case A
      await repo.deleteViewingLogWithReconciliation(autoMovieLog.id);

      // Case B: Watchlisted movie with 2 logs -> deleting 1st keeps Completed; deleting 2nd restores Watchlist
      await repo.toggleWatchlist(duneId);
      final WatchLog wlLog1 = await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
      );
      final WatchLog wlLog2 = await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2025),
      );
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.entry?.statusPriorToAutoLog, TrackingStatus.watchlist);

      await repo.deleteViewingLogWithReconciliation(wlLog2.id);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.watchCount, 1);

      final DeletedWatchLogUndo? undoB = await repo
          .deleteViewingLogWithReconciliation(wlLog1.id);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isOnWatchlist, isTrue);
      expect(dune.watchCount, 0);

      await repo.restoreDeletedWatchLog(undoB!);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.watchCount, 1);

      // Case C: Explicitly Completed movie keeps Completed even after sole log is deleted
      await repo.setTrackingStatus(duneId, TrackingStatus.completed);
      await repo.deleteViewingLogWithReconciliation(wlLog1.id);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.watchCount, 0);
    });
  });

  group('M-5: Repository Boundary Future-Date Enforcement', () {
    test('rejects future exact_day, year_month, and year_only dates in logViewing and updateViewingLog', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(
        db,
        localDateClock: () => DateTime(2026, 4, 15),
      );

      await expectLater(
        repo.logViewing(
          workId: duneId,
          watchDate: FlexibleWatchDate.exactDay(year: 2026, month: 4, day: 16),
        ),
        throwsA(isA<DomainValidationException>()),
      );
      await expectLater(
        repo.logViewing(
          workId: duneId,
          watchDate: FlexibleWatchDate.yearMonth(year: 2026, month: 5),
        ),
        throwsA(isA<DomainValidationException>()),
      );
      await expectLater(
        repo.logViewing(
          workId: duneId,
          watchDate: FlexibleWatchDate.yearOnly(year: 2027),
        ),
        throwsA(isA<DomainValidationException>()),
      );

      final WatchLog validToday = await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.exactDay(year: 2026, month: 4, day: 15),
      );
      await expectLater(
        repo.updateViewingLog(
          logId: validToday.id,
          watchDate: FlexibleWatchDate.yearMonth(year: 2026, month: 6),
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });
  });

  group('H-4, M-7 & M-8: Composite (media_type, tmdb_id) Upsert Reconciliation & Discovery Isolation', () {
    test('reconciles composite (media_type, tmdb_id) upserts with differing UUIDs without breaking local FK entries or watch_logs', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      final DriftCatalogueRepository catalogueRepo = DriftCatalogueRepository(
        db,
      );
      final DriftLibraryRepository libraryRepo = DriftLibraryRepository(db);

      // Attach local entry + watch log to seeded Dune: Part Two ('movie', 693134)
      await libraryRepo.toggleFavourite(duneId);
      await libraryRepo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
        rating: HalfStarRating.fromStars(5.0),
      );

      // 1. Upsert with SAME (media_type, tmdb_id) = ('movie', 693134) but DIFFERENT UUID!
      final MediaWork remoteDuneWithDifferentUuid = MediaWork(
        id: '018f9999-9999-7000-8000-000000000001',
        mediaType: MediaType.movie,
        tmdbId: 693134,
        title: 'Dune: Part Two',
        originalTitle: 'Dune: Part Two',
        originalLanguage: 'en',
        releaseYear: 2024,
        runtimeMinutes: 167,
        posterPath: 'asset://assets/showcase/posters/dune_part_two_poster.jpg',
        backdropPath: 'asset://assets/showcase/posters/dune_part_two_hero.jpg',
        genres: const <String>['Sci-Fi', 'Adventure', 'Drama'],
        originCountries: const <String>['US', 'CA'],
        creatorName: 'Denis Villeneuve',
        synopsis: 'Refreshed canonical synopsis from gateway.',
        communityRating: 8.6,
        updatedAtMs: DateTime.utc(2026, 11, 29).millisecondsSinceEpoch,
      );

      final MediaWork reconciled = await catalogueRepo.upsertAndResolveWork(
        remoteDuneWithDifferentUuid,
      );
      expect(reconciled.id, duneId);
      expect(reconciled.runtimeMinutes, 167);
      expect(reconciled.synopsis, 'Refreshed canonical synopsis from gateway.');

      // Local entry, favourite, 5.0★ rating, and viewing log remain 100% intact!
      final TrackedMediaItem duneAfterUpsert = (await libraryRepo
          .watchTrackedItem(duneId)
          .first)!;
      expect(duneAfterUpsert.isFavourite, isTrue);
      expect(duneAfterUpsert.isCompleted, isTrue);
      expect(
        duneAfterUpsert.personalRating,
        equals(HalfStarRating.fromStars(5.0)),
      );
      expect(duneAfterUpsert.watchCount, 1);

      // 2. Same numeric tmdbId (693134) with DIFFERENT mediaType ('tv') inserts cleanly!
      final MediaWork distinctTvSameTmdbId = MediaWork(
        id: '018f0000-0000-7000-8000-000000000777',
        mediaType: MediaType.tv,
        tmdbId: 693134,
        title: 'Synthetic Series With Shared Numeric TMDB ID',
        releaseYear: 2025,
        seasonCount: 1,
        episodeCount: 8,
        genres: const <String>['Drama'],
        updatedAtMs: DateTime.utc(2026, 11, 29).millisecondsSinceEpoch,
      );
      final MediaWork insertedTv = await catalogueRepo.upsertAndResolveWork(
        distinctTvSameTmdbId,
      );
      expect(insertedTv.id, '018f0000-0000-7000-8000-000000000777');
      expect(insertedTv.mediaType, MediaType.tv);

      // 3. Repeated idempotent upserts do not duplicate rows
      await catalogueRepo.upsertWork(remoteDuneWithDifferentUuid);
      await catalogueRepo.upsertWork(distinctTvSameTmdbId);
      final List<MediaWork> allWorks = await catalogueRepo
          .watchAllWorks()
          .first;
      expect(allWorks, hasLength(LocalPreviewCatalogue.seedWorks.length + 1));

      // 4. Discovery feed (M-7/M-8) stays strictly curated and never leaks arbitrary cached works!
      final DiscoveryFeed discovery = await catalogueRepo
          .watchDiscoveryFeed()
          .first;
      expect(
        discovery.curatedWorks.map((MediaWork w) => w.id),
        isNot(contains('018f0000-0000-7000-8000-000000000777')),
      );
      expect(
        discovery.curatedWorks,
        hasLength(LocalPreviewCatalogue.curatedDiscoveryIds.length),
      );
    });
  });
}
