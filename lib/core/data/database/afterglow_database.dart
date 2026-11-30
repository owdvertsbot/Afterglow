import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../../domain/media_work.dart';
import '../fixtures/local_preview_catalogue.dart';

part 'afterglow_database.g.dart';

/// Canonical local catalogue cache (`media_works` — `DATABASE_DESIGN.md` §3.1).
@DataClassName('MediaWorkRow')
class MediaWorksTable extends Table {
  @override
  String get tableName => 'media_works';

  TextColumn get id => text()();
  TextColumn get mediaType => text().named('media_type')();
  IntColumn get tmdbId => integer().named('tmdb_id')();
  TextColumn get title => text()();
  TextColumn get originalTitle => text().named('original_title').nullable()();
  TextColumn get originalLanguage =>
      text().named('original_language').nullable()();
  IntColumn get releaseYear => integer().named('release_year').nullable()();
  TextColumn get firstAirDate => text().named('first_air_date').nullable()();
  TextColumn get status => text().nullable()();
  IntColumn get runtimeMinutes =>
      integer().named('runtime_minutes').nullable()();
  IntColumn get seasonCount => integer().named('season_count').nullable()();
  IntColumn get episodeCount => integer().named('episode_count').nullable()();
  TextColumn get posterPath => text().named('poster_path').nullable()();
  TextColumn get posterThumbhash =>
      text().named('poster_thumbhash').nullable()();
  TextColumn get backdropPath => text().named('backdrop_path').nullable()();
  TextColumn get backdropThumbhash =>
      text().named('backdrop_thumbhash').nullable()();
  TextColumn get genresJson =>
      text().named('genres_json').withDefault(const Constant<String>('[]'))();
  TextColumn get originCountriesJson => text()
      .named('origin_countries_json')
      .withDefault(const Constant<String>('[]'))();
  TextColumn get creatorName => text().named('creator_name').nullable()();
  TextColumn get synopsis => text().nullable()();
  RealColumn get communityRating =>
      real().named('community_rating').nullable()();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => <Set<Column<Object>>>[
    <Column<Object>>{mediaType, tmdbId},
  ];

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (length(id) = 36)',
    "CHECK (media_type IN ('movie', 'tv'))",
  ];
}

/// Personal Library, Watchlist, Favourites & Half-Star Ratings
/// (`user_media_entries` — `DATABASE_DESIGN.md` §3.2.2).
///
/// Uses `account_user_id IS NULL` for local-only data (never literal `'local'`)
/// enforced via partial unique indexes.
@DataClassName('UserMediaEntryRow')
class UserMediaEntriesTable extends Table {
  @override
  String get tableName => 'user_media_entries';

  IntColumn get localId => integer().named('local_id').autoIncrement()();
  TextColumn get accountUserId => text().named('account_user_id').nullable()();
  TextColumn get workId => text()
      .named('work_id')
      .references(MediaWorksTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get status => text().nullable()();
  BoolColumn get isStatusAutoFromLog => boolean()
      .named('is_status_auto_from_log')
      .withDefault(const Constant<bool>(false))();
  TextColumn get statusPriorToAutoLog =>
      text().named('status_prior_to_auto_log').nullable()();
  BoolColumn get isFavourite => boolean()
      .named('is_favourite')
      .withDefault(const Constant<bool>(false))();
  IntColumn get ratingSteps => integer().named('rating_steps').nullable()();
  IntColumn get deletedAt => integer().named('deleted_at').nullable()();
  IntColumn get addedAt => integer().named('added_at')();
  IntColumn get completedAt => integer().named('completed_at').nullable()();
  IntColumn get statusClientEditedAt =>
      integer().named('status_client_edited_at')();
  IntColumn get favouriteClientEditedAt =>
      integer().named('favourite_client_edited_at')();
  IntColumn get ratingClientEditedAt =>
      integer().named('rating_client_edited_at')();
  IntColumn get serverReceivedAt =>
      integer().named('server_received_at').nullable()();
  IntColumn get serverChangeSeq =>
      integer().named('server_change_seq').nullable()();

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (account_user_id IS NULL OR length(account_user_id) = 36)',
    "CHECK (status IS NULL OR status IN ('watchlist', 'watching', 'completed', 'paused', 'dropped'))",
    "CHECK (status_prior_to_auto_log IS NULL OR status_prior_to_auto_log IN ('watchlist'))",
    'CHECK (rating_steps IS NULL OR (rating_steps >= 1 AND rating_steps <= 10))',
  ];
}

/// Multiple Viewings, Rewatches & Non-Fabricated Historical Dates
/// (`watch_logs` — `DATABASE_DESIGN.md` §3.2.3).
@DataClassName('WatchLogRow')
class WatchLogsTable extends Table {
  @override
  String get tableName => 'watch_logs';

  TextColumn get id => text()();
  TextColumn get accountUserId => text().named('account_user_id').nullable()();
  TextColumn get workId => text()
      .named('work_id')
      .references(MediaWorksTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get episodeId => text().named('episode_id').nullable()();
  TextColumn get datePrecision => text().named('date_precision')();
  IntColumn get watchedYear => integer().named('watched_year').nullable()();
  IntColumn get watchedMonth => integer().named('watched_month').nullable()();
  IntColumn get watchedDay => integer().named('watched_day').nullable()();
  BoolColumn get isRewatchOverride =>
      boolean().named('is_rewatch_override').nullable()();
  IntColumn get ratingStepsAtLog =>
      integer().named('rating_steps_at_log').nullable()();
  IntColumn get deletedAt => integer().named('deleted_at').nullable()();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get clientEditedAt => integer().named('client_edited_at')();
  IntColumn get serverReceivedAt =>
      integer().named('server_received_at').nullable()();
  IntColumn get serverChangeSeq =>
      integer().named('server_change_seq').nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (length(id) = 36)',
    'CHECK (account_user_id IS NULL OR length(account_user_id) = 36)',
    "CHECK (date_precision IN ('exact_day', 'year_month', 'year_only', 'unknown_past'))",
    'CHECK (watched_year IS NULL OR (watched_year >= 1888 AND watched_year <= 2100))',
    'CHECK (watched_month IS NULL OR (watched_month >= 1 AND watched_month <= 12))',
    'CHECK (watched_day IS NULL OR (watched_day >= 1 AND watched_day <= 31))',
    'CHECK (rating_steps_at_log IS NULL OR (rating_steps_at_log >= 1 AND rating_steps_at_log <= 10))',
    '''CHECK (
      (date_precision = 'exact_day'
        AND watched_year IS NOT NULL
        AND watched_month IS NOT NULL
        AND watched_day IS NOT NULL
        AND (
          (watched_month IN (1, 3, 5, 7, 8, 10, 12) AND watched_day <= 31) OR
          (watched_month IN (4, 6, 9, 11) AND watched_day <= 30) OR
          (watched_month = 2 AND watched_day <= CASE
            WHEN (watched_year % 4 = 0 AND (watched_year % 100 != 0 OR watched_year % 400 = 0))
            THEN 29 ELSE 28 END)
        )
      ) OR
      (date_precision = 'year_month'
        AND watched_year IS NOT NULL
        AND watched_month IS NOT NULL
        AND watched_day IS NULL) OR
      (date_precision = 'year_only'
        AND watched_year IS NOT NULL
        AND watched_month IS NULL
        AND watched_day IS NULL) OR
      (date_precision = 'unknown_past'
        AND watched_year IS NULL
        AND watched_month IS NULL
        AND watched_day IS NULL)
    )''',
  ];
}

/// Device-local & syncable viewer preferences (`user_preferences` —
/// `DATABASE_DESIGN.md` §3.2.1).
@DataClassName('UserPreferencesRow')
class UserPreferencesTable extends Table {
  @override
  String get tableName => 'user_preferences';

  IntColumn get localId => integer().named('local_id').autoIncrement()();
  TextColumn get accountUserId => text().named('account_user_id').nullable()();
  TextColumn get themeMode =>
      text().named('theme_mode').withDefault(const Constant<String>('dark'))();
  BoolColumn get preferOriginalTitles => boolean()
      .named('prefer_original_titles')
      .withDefault(const Constant<bool>(false))();
  BoolColumn get hideUnwatchedEpisodeSpoilers => boolean()
      .named('hide_unwatched_episode_spoilers')
      .withDefault(const Constant<bool>(true))();
  TextColumn get preferredMetadataLocale => text()
      .named('preferred_metadata_locale')
      .withDefault(const Constant<String>('en-US'))();
  IntColumn get clientEditedAt => integer().named('client_edited_at')();
  IntColumn get serverReceivedAt =>
      integer().named('server_received_at').nullable()();
  IntColumn get serverChangeSeq =>
      integer().named('server_change_seq').nullable()();

  @override
  List<String> get customConstraints => const <String>[
    'CHECK (account_user_id IS NULL OR length(account_user_id) = 36)',
    "CHECK (theme_mode IN ('system', 'dark', 'light'))",
  ];
}

/// Local-first SQLite database for Afterglow (`Drift` + `drift_flutter`).
@DriftDatabase(
  tables: <Type>[
    MediaWorksTable,
    UserMediaEntriesTable,
    WatchLogsTable,
    UserPreferencesTable,
  ],
)
class AfterglowDatabase extends _$AfterglowDatabase {
  AfterglowDatabase({QueryExecutor? executor, this.seedPreviewCatalogue = true})
    : super(executor ?? _openDefaultConnection());

  /// When `true` (default in Milestone 2 ahead of Milestone 3's live TMDB
  /// gateway), idempotently seeds [LocalPreviewCatalogue.seedWorks] into
  /// `media_works` while leaving personal tracking tables untouched.
  final bool seedPreviewCatalogue;

  static const int currentSchemaVersion = 3;

  @override
  int get schemaVersion => currentSchemaVersion;

  static QueryExecutor _openDefaultConnection() {
    return driftDatabase(
      name: 'afterglow_local',
      native: const DriftNativeOptions(shareAcrossIsolates: true),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createV1PartialIndexes();
      await _createV2WatchLogIndexes();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      await transaction(() async {
        if (from < 2) {
          await _createV1PartialIndexes();
          await m.createTable(watchLogsTable);
          await _createV2WatchLogIndexes();
        }
        if (from < 3) {
          await m.addColumn(
            userMediaEntriesTable,
            userMediaEntriesTable.isStatusAutoFromLog,
          );
          await m.addColumn(
            userMediaEntriesTable,
            userMediaEntriesTable.statusPriorToAutoLog,
          );
        }
      });
    },
    beforeOpen: (OpeningDetails details) async {
      await customStatement('PRAGMA foreign_keys = ON');
      if (seedPreviewCatalogue) {
        await _ensurePreviewCatalogueSeeded();
      }
    },
  );

  Future<void> _createV1PartialIndexes() async {
    // Partial unique indexes guaranteeing at most 1 local-only (`NULL`) row per
    // work and 1 row per `(account_user_id, work_id)`.
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_user_media_entries_local_unique '
      'ON user_media_entries (work_id) WHERE account_user_id IS NULL',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_user_media_entries_account_unique '
      'ON user_media_entries (account_user_id, work_id) '
      'WHERE account_user_id IS NOT NULL',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_user_preferences_local_unique '
      'ON user_preferences ((1)) WHERE account_user_id IS NULL',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_user_preferences_account_unique '
      'ON user_preferences (account_user_id) WHERE account_user_id IS NOT NULL',
    );
  }

  Future<void> _createV2WatchLogIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_watch_logs_work_local '
      'ON watch_logs (work_id, deleted_at) WHERE account_user_id IS NULL',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_watch_logs_account_work '
      'ON watch_logs (account_user_id, work_id, deleted_at) '
      'WHERE account_user_id IS NOT NULL',
    );
  }

  Future<void> _ensurePreviewCatalogueSeeded() async {
    await batch((Batch b) {
      for (final MediaWork work in LocalPreviewCatalogue.seedWorks) {
        b.insert(
          mediaWorksTable,
          mediaWorkToCompanion(work),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  static MediaWorksTableCompanion mediaWorkToCompanion(MediaWork work) {
    return MediaWorksTableCompanion.insert(
      id: work.id,
      mediaType: work.mediaType.storageKey,
      tmdbId: work.tmdbId,
      title: work.title,
      originalTitle: Value<String?>(work.originalTitle),
      originalLanguage: Value<String?>(work.originalLanguage),
      releaseYear: Value<int?>(work.releaseYear),
      firstAirDate: Value<String?>(work.firstAirDate),
      status: Value<String?>(work.status),
      runtimeMinutes: Value<int?>(work.runtimeMinutes),
      seasonCount: Value<int?>(work.seasonCount),
      episodeCount: Value<int?>(work.episodeCount),
      posterPath: Value<String?>(work.posterPath),
      posterThumbhash: Value<String?>(work.posterThumbhash),
      backdropPath: Value<String?>(work.backdropPath),
      backdropThumbhash: Value<String?>(work.backdropThumbhash),
      genresJson: Value<String>(jsonEncode(work.genres)),
      originCountriesJson: Value<String>(jsonEncode(work.originCountries)),
      creatorName: Value<String?>(work.creatorName),
      synopsis: Value<String?>(work.synopsis),
      communityRating: Value<double?>(work.communityRating),
      updatedAt: work.updatedAtMs,
    );
  }
}
