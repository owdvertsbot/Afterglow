import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../database/afterglow_database.dart';
import '../fixtures/local_preview_catalogue.dart';
import 'row_mappers.dart';

/// Local SQLite implementation of [CatalogueRepository].
///
/// Isolates [LocalPreviewCatalogue] fixture knowledge strictly inside the data
/// layer (`M-7` / `M-8`) and reconciles composite `(media_type, tmdb_id)`
/// identity safely during upserts (`H-4`).
final class DriftCatalogueRepository implements CatalogueRepository {
  DriftCatalogueRepository(this._db);

  final AfterglowDatabase _db;

  @override
  Stream<DiscoveryFeed> watchDiscoveryFeed() {
    final List<String> curatedIds = LocalPreviewCatalogue.curatedDiscoveryIds;
    const List<String> spotlightIds = LocalPreviewCatalogue.spotlightIds;
    final SimpleSelectStatement<$MediaWorksTableTable, MediaWorkRow> query =
        _db.select(_db.mediaWorksTable)
          ..where(($MediaWorksTableTable t) => t.id.isIn(curatedIds));

    return query
        .watch()
        .map((List<MediaWorkRow> rows) {
          final Map<String, MediaWork> byId = <String, MediaWork>{
            for (final MediaWorkRow row in rows)
              row.id: RowMappers.toMediaWork(row),
          };
          final List<MediaWork> curated = <MediaWork>[
            for (final String id in curatedIds)
              if (byId[id] != null) byId[id]!,
          ];
          final List<MediaWork> spotlights = <MediaWork>[
            for (final String id in spotlightIds)
              if (byId[id] != null) byId[id]!,
          ];
          return DiscoveryFeed(
            spotlightWorks: spotlights.isNotEmpty
                ? spotlights
                : curated.take(3).toList(growable: false),
            curatedWorks: curated,
          );
        })
        .handleError((Object error) {
          throw StorageFailure(
            userMessage: 'Unable to load your cinema discovery stage.',
            debugCause: error,
          );
        });
  }

  @override
  Stream<List<MediaWork>> watchAllWorks() {
    final SimpleSelectStatement<$MediaWorksTableTable, MediaWorkRow> query = _db
        .select(_db.mediaWorksTable);
    return query
        .watch()
        .map(
          (List<MediaWorkRow> rows) =>
              rows.map(RowMappers.toMediaWork).toList(growable: false),
        )
        .handleError((Object error) {
          throw StorageFailure(
            userMessage: 'Unable to load your local cinema catalogue.',
            debugCause: error,
          );
        });
  }

  @override
  Future<List<MediaWork>> getAllWorks() async {
    try {
      final List<MediaWorkRow> rows = await _db
          .select(_db.mediaWorksTable)
          .get();
      return rows.map(RowMappers.toMediaWork).toList(growable: false);
    } catch (error) {
      throw StorageFailure(
        userMessage: 'Unable to read your local cinema catalogue.',
        debugCause: error,
      );
    }
  }

  @override
  Future<MediaWork?> getWorkById(String workId) async {
    try {
      final MediaWorkRow? row =
          await (_db.select(_db.mediaWorksTable)
                ..where(($MediaWorksTableTable t) => t.id.equals(workId)))
              .getSingleOrNull();
      return row == null ? null : RowMappers.toMediaWork(row);
    } catch (error) {
      throw StorageFailure(
        userMessage: 'Unable to load details for this title.',
        debugCause: error,
      );
    }
  }

  @override
  Future<MediaWork> upsertAndResolveWork(MediaWork work) async {
    if (!UuidV7.isValidUuid(work.id)) {
      throw const DomainValidationException(
        'Invalid internal title identifier.',
        field: 'id',
      );
    }
    try {
      return await _db.transaction(() async {
        final MediaWorkRow? byComposite =
            await (_db.select(_db.mediaWorksTable)..where(
                  ($MediaWorksTableTable t) =>
                      t.mediaType.equals(work.mediaType.storageKey) &
                      t.tmdbId.equals(work.tmdbId),
                ))
                .getSingleOrNull();

        final MediaWorkRow? byId =
            await (_db.select(_db.mediaWorksTable)
                  ..where(($MediaWorksTableTable t) => t.id.equals(work.id)))
                .getSingleOrNull();

        if (byComposite != null) {
          if (byId != null && byId.id != byComposite.id) {
            await _repointAndDeleteDuplicateWork(
              obsoleteId: byId.id,
              canonicalLocalId: byComposite.id,
            );
          }

          // Preserve byComposite.id so existing foreign-key references in
          // user_media_entries and watch_logs remain intact without cascade
          // deletion, while refreshing metadata in place.
          await (_db.update(_db.mediaWorksTable)..where(
                ($MediaWorksTableTable t) => t.id.equals(byComposite.id),
              ))
              .write(_metadataUpdateCompanion(work));

          final MediaWorkRow updated =
              await (_db.select(_db.mediaWorksTable)..where(
                    ($MediaWorksTableTable t) => t.id.equals(byComposite.id),
                  ))
                  .getSingle();
          return RowMappers.toMediaWork(updated);
        }

        if (byId != null) {
          await (_db.update(
            _db.mediaWorksTable,
          )..where(($MediaWorksTableTable t) => t.id.equals(byId.id))).write(
            _metadataUpdateCompanion(work).copyWith(
              mediaType: Value<String>(work.mediaType.storageKey),
              tmdbId: Value<int>(work.tmdbId),
            ),
          );
          final MediaWorkRow updated =
              await (_db.select(_db.mediaWorksTable)
                    ..where(($MediaWorksTableTable t) => t.id.equals(byId.id)))
                  .getSingle();
          return RowMappers.toMediaWork(updated);
        }

        await _db
            .into(_db.mediaWorksTable)
            .insert(AfterglowDatabase.mediaWorkToCompanion(work));
        final MediaWorkRow inserted =
            await (_db.select(_db.mediaWorksTable)
                  ..where(($MediaWorksTableTable t) => t.id.equals(work.id)))
                .getSingle();
        return RowMappers.toMediaWork(inserted);
      });
    } on DomainValidationException {
      rethrow;
    } on StorageFailure {
      rethrow;
    } catch (error) {
      throw StorageFailure(
        userMessage: 'Unable to cache title metadata locally.',
        debugCause: error,
      );
    }
  }

  @override
  Future<void> upsertWork(MediaWork work) async {
    await upsertAndResolveWork(work);
  }

  Future<void> _repointAndDeleteDuplicateWork({
    required String obsoleteId,
    required String canonicalLocalId,
  }) async {
    // Only move user_media_entries where canonicalLocalId does not already hold
    // an entry for the same account scope.
    final List<UserMediaEntryRow> obsoleteEntries =
        await (_db.select(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) => t.workId.equals(obsoleteId),
            ))
            .get();
    for (final UserMediaEntryRow entry in obsoleteEntries) {
      final Expression<bool> sameOwner = entry.accountUserId == null
          ? _db.userMediaEntriesTable.accountUserId.isNull()
          : _db.userMediaEntriesTable.accountUserId.equals(
              entry.accountUserId!,
            );
      final UserMediaEntryRow? collision =
          await (_db.select(_db.userMediaEntriesTable)..where(
                ($UserMediaEntriesTableTable t) =>
                    t.workId.equals(canonicalLocalId) & sameOwner,
              ))
              .getSingleOrNull();
      if (collision == null) {
        await (_db.update(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.localId.equals(entry.localId),
            ))
            .write(
              UserMediaEntriesTableCompanion(
                workId: Value<String>(canonicalLocalId),
              ),
            );
      }
    }

    await (_db.update(
      _db.watchLogsTable,
    )..where(($WatchLogsTableTable t) => t.workId.equals(obsoleteId))).write(
      WatchLogsTableCompanion(workId: Value<String>(canonicalLocalId)),
    );

    await (_db.delete(
      _db.mediaWorksTable,
    )..where(($MediaWorksTableTable t) => t.id.equals(obsoleteId))).go();
  }

  static MediaWorksTableCompanion _metadataUpdateCompanion(MediaWork work) {
    return MediaWorksTableCompanion(
      title: Value<String>(work.title),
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
      updatedAt: Value<int>(work.updatedAtMs),
    );
  }
}
