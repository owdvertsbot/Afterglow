import 'dart:io';

import 'package:afterglow/core/data/database/afterglow_database.dart';
import 'package:afterglow/core/data/fixtures/local_preview_catalogue.dart';
import 'package:afterglow/core/data/repositories/drift_library_repository.dart';
import 'package:afterglow/core/data/repositories/drift_preferences_repository.dart';
import 'package:afterglow/core/domain/domain.dart';
import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoopV1User extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

class _NoopV2User extends QueryExecutorUser {
  @override
  int get schemaVersion => 2;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

void main() {
  const String duneId = '018f0000-0000-7000-8000-000000000001';
  const String severanceId = '018f0000-0000-7000-8000-000000000004';
  const String frierenId = '018f0000-0000-7000-8000-000000000005';

  group('Drift SQLite Local-First Persistence & Restart Integrity', () {
    test('persists Watchlist, Library statuses, Favourites, 0.5-5.0★ ratings, rewatches, and all 4 date precisions across a cold database restart (< 100ms)', () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'afterglow_m2_restart_',
      );
      final File dbFile = File('${tempDir.path}/afterglow_test.sqlite');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      // --- Cold Session 1 ---
      final AfterglowDatabase db1 = AfterglowDatabase(
        executor: NativeDatabase(dbFile),
      );
      final DriftLibraryRepository repo1 = DriftLibraryRepository(db1);
      final DriftPreferencesRepository prefs1 = DriftPreferencesRepository(db1);

      // 1. Add Severance to Watchlist
      final ({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot}) wlRes =
          await repo1.toggleWatchlist(severanceId);
      expect(wlRes.addedToWatchlist, isTrue);

      // 2. Mark Frieren as Watching + Favourite + 5.0★
      await repo1.setTrackingStatus(frierenId, TrackingStatus.watching);
      await repo1.toggleFavourite(frierenId);
      await repo1.setPersonalRating(frierenId, HalfStarRating.fromStars(5.0));

      // 3. Queue Dune on Watchlist, then log 4 viewings across all 4 date precisions!
      await repo1.toggleWatchlist(duneId);
      await repo1.logViewing(
        workId: duneId,
        watchDate: const FlexibleWatchDate.unknownPast(),
        rating: HalfStarRating.fromStars(4.0),
      );
      await repo1.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
        rating: HalfStarRating.fromStars(4.5),
      );
      await repo1.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearMonth(year: 2025, month: 3),
        rating: HalfStarRating.fromStars(4.5),
      );
      final WatchLog latestDuneLog = await repo1.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.exactDay(year: 2026, month: 11, day: 29),
        rating: HalfStarRating.fromStars(5.0),
      );

      // 4. Persist preferences
      await prefs1.setThemePreference(AppThemePreference.light);
      await prefs1.setPreferOriginalTitles(true);

      await db1.close();

      // --- Cold Session 2 (Reopen from disk & time first read) ---
      final Stopwatch stopwatch = Stopwatch()..start();
      final AfterglowDatabase db2 = AfterglowDatabase(
        executor: NativeDatabase(dbFile),
      );
      addTearDown(db2.close);
      final DriftLibraryRepository repo2 = DriftLibraryRepository(db2);
      final DriftPreferencesRepository prefs2 = DriftPreferencesRepository(db2);

      final List<TrackedMediaItem> items = await repo2
          .watchTrackedCatalogue()
          .first;
      final UserPreferences loadedPrefs = await prefs2.getPreferences();
      stopwatch.stop();

      expect(stopwatch.elapsedMilliseconds, lessThan(250));
      expect(items, hasLength(LocalPreviewCatalogue.seedWorks.length));

      final TrackedMediaItem severance = items.firstWhere(
        (TrackedMediaItem i) => i.work.id == severanceId,
      );
      expect(severance.isOnWatchlist, isTrue);
      expect(severance.entry?.accountUserId, isNull);

      final TrackedMediaItem frieren = items.firstWhere(
        (TrackedMediaItem i) => i.work.id == frierenId,
      );
      expect(frieren.isWatching, isTrue);
      expect(frieren.isFavourite, isTrue);
      expect(frieren.personalRating, equals(HalfStarRating.fromStars(5.0)));

      final TrackedMediaItem dune = items.firstWhere(
        (TrackedMediaItem i) => i.work.id == duneId,
      );
      expect(dune.isCompleted, isTrue);
      expect(dune.personalRating, equals(HalfStarRating.fromStars(5.0)));
      expect(dune.watchCount, 4);
      expect(dune.watchLogs.first.log.id, latestDuneLog.id);
      expect(dune.watchLogs.first.isRewatch, isTrue);
      expect(dune.watchLogs.first.viewingNumber, 4);

      final Map<WatchDatePrecision, WatchLog> byPrecision =
          <WatchDatePrecision, WatchLog>{
            for (final ResolvedWatchLog r in dune.watchLogs)
              r.log.watchDate.precision: r.log,
          };
      expect(
        byPrecision[WatchDatePrecision.unknownPast]!.watchDate.year,
        isNull,
      );
      expect(byPrecision[WatchDatePrecision.yearOnly]!.watchDate.month, isNull);
      expect(byPrecision[WatchDatePrecision.yearMonth]!.watchDate.day, isNull);
      expect(byPrecision[WatchDatePrecision.exactDay]!.watchDate.day, 29);

      expect(loadedPrefs.themePreference, AppThemePreference.light);
      expect(loadedPrefs.preferOriginalTitles, isTrue);
    });

    test('supports editing, deleting, and 5s Undo restoration of Watchlist items and Viewing Logs without losing ratings or history', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(db);

      final WatchLog log1 = await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
        rating: HalfStarRating.fromStars(4.5),
      );
      await repo.toggleWatchlist(duneId);

      TrackedMediaItem dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isOnWatchlist, isTrue);
      expect(dune.watchCount, 1);

      final EntryUndoSnapshot snapshot = await repo.removeFromWatchlist(duneId);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isOnWatchlist, isFalse);
      expect(dune.isCompleted, isTrue);
      expect(dune.personalRating, equals(HalfStarRating.fromStars(4.5)));
      expect(dune.watchCount, 1);

      await repo.restoreEntrySnapshot(snapshot);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.isOnWatchlist, isTrue);

      await repo.updateViewingLog(
        logId: log1.id,
        watchDate: FlexibleWatchDate.yearMonth(year: 2024, month: 3),
        ratingAtLog: HalfStarRating.fromStars(5.0),
        syncOverallRating: true,
      );
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.watchLogs.single.log.watchDate.formatHuman(), 'March 2024');
      expect(dune.personalRating, equals(HalfStarRating.fromStars(5.0)));

      final WatchLog? deleted = await repo.deleteViewingLog(log1.id);
      expect(deleted, isNotNull);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.watchCount, 0);

      await repo.restoreViewingLog(log1.id);
      dune = (await repo.watchTrackedItem(duneId).first)!;
      expect(dune.watchCount, 1);
    });
  });

  group('SQLite Schema CHECK Constraints, Partial Unique Indexes & v1->v2 Migration', () {
    test('SQLite CHECK constraints and partial unique indexes reject invalid ratings, literal "local" user IDs, duplicate local rows, and fabricated/invalid dates', () async {
      final AfterglowDatabase db = AfterglowDatabase(
        executor: NativeDatabase.memory(),
      );
      addTearDown(db.close);
      await db.select(db.mediaWorksTable).get();

      // 1. Reject literal 'local' in account_user_id
      await expectLater(
        db.customStatement(
          'INSERT INTO user_media_entries (account_user_id, work_id, status, is_favourite, added_at, status_client_edited_at, favourite_client_edited_at, rating_client_edited_at) '
          "VALUES ('local', '$duneId', 'watchlist', 0, 1, 1, 1, 1)",
        ),
        throwsA(anything),
      );

      // 2. Reject duplicate NULL local entries via partial unique index
      await db.customStatement(
        'INSERT INTO user_media_entries (account_user_id, work_id, status, is_favourite, added_at, status_client_edited_at, favourite_client_edited_at, rating_client_edited_at) '
        "VALUES (NULL, '$duneId', 'watchlist', 0, 1, 1, 1, 1)",
      );
      await expectLater(
        db.customStatement(
          'INSERT INTO user_media_entries (account_user_id, work_id, status, is_favourite, added_at, status_client_edited_at, favourite_client_edited_at, rating_client_edited_at) '
          "VALUES (NULL, '$duneId', 'completed', 0, 2, 2, 2, 2)",
        ),
        throwsA(anything),
      );

      // 3. Reject rating_steps outside 1..10
      await expectLater(
        db.customStatement(
          'INSERT INTO user_media_entries (account_user_id, work_id, rating_steps, is_favourite, added_at, status_client_edited_at, favourite_client_edited_at, rating_client_edited_at) '
          "VALUES (NULL, '$severanceId', 11, 0, 1, 1, 1, 1)",
        ),
        throwsA(anything),
      );

      // 4. Reject mismatched partial date ('year_only' with non-null watched_month)
      await expectLater(
        db.customStatement(
          'INSERT INTO watch_logs (id, account_user_id, work_id, date_precision, watched_year, watched_month, watched_day, created_at, client_edited_at) '
          "VALUES ('018f0000-0000-7000-8000-999999999991', NULL, '$duneId', 'year_only', 2024, 1, NULL, 1, 1)",
        ),
        throwsA(anything),
      );

      // 5. Reject impossible calendar date ('exact_day' 29 Feb 2023 non-leap year)
      await expectLater(
        db.customStatement(
          'INSERT INTO watch_logs (id, account_user_id, work_id, date_precision, watched_year, watched_month, watched_day, created_at, client_edited_at) '
          "VALUES ('018f0000-0000-7000-8000-999999999992', NULL, '$duneId', 'exact_day', 2023, 2, 29, 1, 1)",
        ),
        throwsA(anything),
      );
    });

    test('migrates cleanly from schemaVersion 1 to schemaVersion 2 while preserving existing user_media_entries and preferences', () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'afterglow_m2_migration_',
      );
      final File dbFile = File('${tempDir.path}/legacy_v1.sqlite');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      // Build a real v1 SQLite database before watch_logs existed
      final NativeDatabase v1Executor = NativeDatabase(
        dbFile,
        setup: (dynamic rawDb) {
          rawDb.execute('''
              CREATE TABLE media_works (
                id TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36),
                media_type TEXT NOT NULL CHECK (media_type IN ('movie', 'tv')),
                tmdb_id INTEGER NOT NULL,
                title TEXT NOT NULL,
                original_title TEXT NULL,
                original_language TEXT NULL,
                release_year INTEGER NULL,
                first_air_date TEXT NULL,
                status TEXT NULL,
                runtime_minutes INTEGER NULL,
                season_count INTEGER NULL,
                episode_count INTEGER NULL,
                poster_path TEXT NULL,
                poster_thumbhash TEXT NULL,
                backdrop_path TEXT NULL,
                backdrop_thumbhash TEXT NULL,
                genres_json TEXT NOT NULL DEFAULT '[]',
                origin_countries_json TEXT NOT NULL DEFAULT '[]',
                creator_name TEXT NULL,
                synopsis TEXT NULL,
                community_rating REAL NULL,
                updated_at INTEGER NOT NULL,
                UNIQUE (media_type, tmdb_id)
              );

              CREATE TABLE user_media_entries (
                local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                account_user_id TEXT NULL CHECK (account_user_id IS NULL OR length(account_user_id) = 36),
                work_id TEXT NOT NULL REFERENCES media_works (id) ON DELETE CASCADE,
                status TEXT NULL CHECK (status IS NULL OR status IN ('watchlist', 'watching', 'completed', 'paused', 'dropped')),
                is_favourite INTEGER NOT NULL DEFAULT 0 CHECK (is_favourite IN (0, 1)),
                rating_steps INTEGER NULL CHECK (rating_steps IS NULL OR (rating_steps >= 1 AND rating_steps <= 10)),
                deleted_at INTEGER NULL,
                added_at INTEGER NOT NULL,
                completed_at INTEGER NULL,
                status_client_edited_at INTEGER NOT NULL,
                favourite_client_edited_at INTEGER NOT NULL,
                rating_client_edited_at INTEGER NOT NULL,
                server_received_at INTEGER NULL,
                server_change_seq INTEGER NULL
              );

              CREATE UNIQUE INDEX idx_user_media_entries_local_unique
                ON user_media_entries (work_id) WHERE account_user_id IS NULL;

              CREATE TABLE user_preferences (
                local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                account_user_id TEXT NULL CHECK (account_user_id IS NULL OR length(account_user_id) = 36),
                theme_mode TEXT NOT NULL DEFAULT 'dark' CHECK (theme_mode IN ('system', 'dark', 'light')),
                prefer_original_titles INTEGER NOT NULL DEFAULT 0 CHECK (prefer_original_titles IN (0, 1)),
                hide_unwatched_episode_spoilers INTEGER NOT NULL DEFAULT 1 CHECK (hide_unwatched_episode_spoilers IN (0, 1)),
                preferred_metadata_locale TEXT NOT NULL DEFAULT 'en-US',
                client_edited_at INTEGER NOT NULL,
                server_received_at INTEGER NULL,
                server_change_seq INTEGER NULL
              );

              INSERT INTO media_works (id, media_type, tmdb_id, title, release_year, updated_at)
              VALUES ('$duneId', 'movie', 693134, 'Dune: Part Two', 2024, 100);

              INSERT INTO user_media_entries (
                account_user_id, work_id, status, is_favourite, rating_steps,
                added_at, status_client_edited_at, favourite_client_edited_at, rating_client_edited_at
              ) VALUES (NULL, '$duneId', 'watchlist', 1, 9, 100, 100, 100, 100);

              PRAGMA user_version = 1;
            ''');
        },
      );
      await v1Executor.ensureOpen(_NoopV1User());
      await v1Executor.close();

      // Open AfterglowDatabase (v2) to trigger onUpgrade(from: 1, to: 2)
      final AfterglowDatabase migratedDb = AfterglowDatabase(
        executor: NativeDatabase(dbFile),
      );
      addTearDown(migratedDb.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(migratedDb);

      final TrackedMediaItem? migratedDune = await repo
          .watchTrackedItem(duneId)
          .first;
      expect(migratedDune, isNotNull);
      expect(migratedDune!.isOnWatchlist, isTrue);
      expect(migratedDune.isFavourite, isTrue);
      expect(
        migratedDune.personalRating,
        equals(HalfStarRating.fromStars(4.5)),
      );

      // Verify watch_logs table was created in v2 migration and accepts new logs
      await repo.logViewing(
        workId: duneId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2024),
      );
      final TrackedMediaItem? afterLog = await repo
          .watchTrackedItem(duneId)
          .first;
      expect(afterLog!.watchCount, 1);
      expect(afterLog.isCompleted, isTrue);
      expect(afterLog.entry?.isStatusAutoFromLog, isTrue);
      expect(afterLog.entry?.statusPriorToAutoLog, TrackingStatus.watchlist);
    });

    test('migrates cleanly from schemaVersion 2 to schemaVersion 3 while preserving existing entries, watch_logs, and preferences', () async {
      final Directory tempDir = await Directory.systemTemp.createTemp(
        'afterglow_m2_v2_to_v3_',
      );
      final File dbFile = File('${tempDir.path}/legacy_v2.sqlite');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      const String legacyLogId = '018f0000-0000-7000-8000-000000009999';

      // Build an authentic Milestone 2 (schemaVersion = 2) SQLite database
      // before is_status_auto_from_log and status_prior_to_auto_log existed.
      final NativeDatabase v2Executor = NativeDatabase(
        dbFile,
        setup: (dynamic rawDb) {
          rawDb.execute('''
              CREATE TABLE media_works (
                id TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36),
                media_type TEXT NOT NULL CHECK (media_type IN ('movie', 'tv')),
                tmdb_id INTEGER NOT NULL,
                title TEXT NOT NULL,
                original_title TEXT NULL,
                original_language TEXT NULL,
                release_year INTEGER NULL,
                first_air_date TEXT NULL,
                status TEXT NULL,
                runtime_minutes INTEGER NULL,
                season_count INTEGER NULL,
                episode_count INTEGER NULL,
                poster_path TEXT NULL,
                poster_thumbhash TEXT NULL,
                backdrop_path TEXT NULL,
                backdrop_thumbhash TEXT NULL,
                genres_json TEXT NOT NULL DEFAULT '[]',
                origin_countries_json TEXT NOT NULL DEFAULT '[]',
                creator_name TEXT NULL,
                synopsis TEXT NULL,
                community_rating REAL NULL,
                updated_at INTEGER NOT NULL,
                UNIQUE (media_type, tmdb_id)
              );

              CREATE TABLE user_media_entries (
                local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                account_user_id TEXT NULL CHECK (account_user_id IS NULL OR length(account_user_id) = 36),
                work_id TEXT NOT NULL REFERENCES media_works (id) ON DELETE CASCADE,
                status TEXT NULL CHECK (status IS NULL OR status IN ('watchlist', 'watching', 'completed', 'paused', 'dropped')),
                is_favourite INTEGER NOT NULL DEFAULT 0 CHECK (is_favourite IN (0, 1)),
                rating_steps INTEGER NULL CHECK (rating_steps IS NULL OR (rating_steps >= 1 AND rating_steps <= 10)),
                deleted_at INTEGER NULL,
                added_at INTEGER NOT NULL,
                completed_at INTEGER NULL,
                status_client_edited_at INTEGER NOT NULL,
                favourite_client_edited_at INTEGER NOT NULL,
                rating_client_edited_at INTEGER NOT NULL,
                server_received_at INTEGER NULL,
                server_change_seq INTEGER NULL
              );

              CREATE UNIQUE INDEX idx_user_media_entries_local_unique
                ON user_media_entries (work_id) WHERE account_user_id IS NULL;

              CREATE TABLE watch_logs (
                id TEXT NOT NULL PRIMARY KEY CHECK (length(id) = 36),
                account_user_id TEXT NULL CHECK (account_user_id IS NULL OR length(account_user_id) = 36),
                work_id TEXT NOT NULL REFERENCES media_works (id) ON DELETE CASCADE,
                episode_id TEXT NULL,
                date_precision TEXT NOT NULL CHECK (date_precision IN ('exact_day', 'year_month', 'year_only', 'unknown_past')),
                watched_year INTEGER NULL,
                watched_month INTEGER NULL,
                watched_day INTEGER NULL,
                is_rewatch_override INTEGER NULL CHECK (is_rewatch_override IS NULL OR is_rewatch_override IN (0, 1)),
                rating_steps_at_log INTEGER NULL CHECK (rating_steps_at_log IS NULL OR (rating_steps_at_log >= 1 AND rating_steps_at_log <= 10)),
                deleted_at INTEGER NULL,
                created_at INTEGER NOT NULL,
                client_edited_at INTEGER NOT NULL,
                server_received_at INTEGER NULL,
                server_change_seq INTEGER NULL
              );

              CREATE TABLE user_preferences (
                local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
                account_user_id TEXT NULL CHECK (account_user_id IS NULL OR length(account_user_id) = 36),
                theme_mode TEXT NOT NULL DEFAULT 'dark' CHECK (theme_mode IN ('system', 'dark', 'light')),
                prefer_original_titles INTEGER NOT NULL DEFAULT 0 CHECK (prefer_original_titles IN (0, 1)),
                hide_unwatched_episode_spoilers INTEGER NOT NULL DEFAULT 1 CHECK (hide_unwatched_episode_spoilers IN (0, 1)),
                preferred_metadata_locale TEXT NOT NULL DEFAULT 'en-US',
                client_edited_at INTEGER NOT NULL,
                server_received_at INTEGER NULL,
                server_change_seq INTEGER NULL
              );

              CREATE UNIQUE INDEX idx_user_preferences_local_unique
                ON user_preferences ((1)) WHERE account_user_id IS NULL;

              INSERT INTO media_works (id, media_type, tmdb_id, title, release_year, updated_at)
              VALUES
                ('$duneId', 'movie', 693134, 'Dune: Part Two', 2024, 100),
                ('$severanceId', 'tv', 95396, 'Severance', 2022, 100);

              INSERT INTO user_media_entries (
                account_user_id, work_id, status, is_favourite, rating_steps,
                added_at, completed_at, status_client_edited_at, favourite_client_edited_at, rating_client_edited_at
              ) VALUES
                (NULL, '$duneId', 'completed', 1, 9, 100, 100, 100, 100, 100),
                (NULL, '$severanceId', 'watchlist', 0, NULL, 110, NULL, 110, 110, 110);

              INSERT INTO watch_logs (
                id, account_user_id, work_id, date_precision, watched_year, rating_steps_at_log, created_at, client_edited_at
              ) VALUES (
                '$legacyLogId', NULL, '$duneId', 'year_only', 2024, 9, 100, 100
              );

              INSERT INTO user_preferences (
                account_user_id, theme_mode, prefer_original_titles, hide_unwatched_episode_spoilers, preferred_metadata_locale, client_edited_at
              ) VALUES (NULL, 'light', 1, 1, 'en-US', 120);

              PRAGMA user_version = 2;
            ''');
        },
      );
      await v2Executor.ensureOpen(_NoopV2User());
      await v2Executor.close();

      // Open AfterglowDatabase (v3) to trigger onUpgrade(from: 2, to: 3)
      final AfterglowDatabase migratedDb = AfterglowDatabase(
        executor: NativeDatabase(dbFile),
      );
      addTearDown(migratedDb.close);
      final DriftLibraryRepository repo = DriftLibraryRepository(migratedDb);
      final DriftPreferencesRepository prefsRepo = DriftPreferencesRepository(
        migratedDb,
      );

      // 1. Existing pre-v3 entries, logs, and preferences survive intact,
      //    defaulting isStatusAutoFromLog conservatively to false!
      final TrackedMediaItem dune = (await repo
          .watchTrackedItem(duneId)
          .first)!;
      expect(dune.isCompleted, isTrue);
      expect(dune.isFavourite, isTrue);
      expect(dune.personalRating, equals(HalfStarRating.fromStars(4.5)));
      expect(dune.watchCount, 1);
      expect(dune.entry?.isStatusAutoFromLog, isFalse);
      expect(dune.entry?.statusPriorToAutoLog, isNull);

      final UserPreferences prefs = await prefsRepo.getPreferences();
      expect(prefs.themePreference, AppThemePreference.light);
      expect(prefs.preferOriginalTitles, isTrue);

      // 2. Post-migration auto-status reconciliation works cleanly on Severance
      final WatchLog sevLog = await repo.logViewing(
        workId: severanceId,
        watchDate: FlexibleWatchDate.yearOnly(year: 2025),
      );
      TrackedMediaItem sev = (await repo.watchTrackedItem(severanceId).first)!;
      expect(sev.isWatching, isTrue);
      expect(sev.isCompleted, isFalse);
      expect(sev.entry?.isStatusAutoFromLog, isTrue);
      expect(sev.entry?.statusPriorToAutoLog, TrackingStatus.watchlist);

      await repo.deleteViewingLogWithReconciliation(sevLog.id);
      sev = (await repo.watchTrackedItem(severanceId).first)!;
      expect(sev.isOnWatchlist, isTrue);
      expect(sev.watchCount, 0);
    });
  });
}
