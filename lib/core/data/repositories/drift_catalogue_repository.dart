import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../database/afterglow_database.dart';
import 'row_mappers.dart';

/// Local SQLite implementation of [CatalogueRepository].
final class DriftCatalogueRepository implements CatalogueRepository {
  DriftCatalogueRepository(this._db);

  final AfterglowDatabase _db;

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
  Future<void> upsertWork(MediaWork work) async {
    if (!UuidV7.isValidUuid(work.id)) {
      throw const DomainValidationException(
        'Invalid internal title identifier.',
        field: 'id',
      );
    }
    try {
      await _db
          .into(_db.mediaWorksTable)
          .insertOnConflictUpdate(AfterglowDatabase.mediaWorkToCompanion(work));
    } catch (error) {
      throw StorageFailure(
        userMessage: 'Unable to cache title metadata locally.',
        debugCause: error,
      );
    }
  }
}
