import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../database/afterglow_database.dart';
import 'row_mappers.dart';

/// Local-first Drift SQLite implementation of [PreferencesRepository].
final class DriftPreferencesRepository implements PreferencesRepository {
  DriftPreferencesRepository(
    this._db, {
    this.activeAccountUserId,
    DateTime Function()? clock,
  }) : _clock = clock ?? _defaultUtcClock;

  final AfterglowDatabase _db;
  final String? activeAccountUserId;
  final DateTime Function() _clock;

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  Expression<bool> _scope($UserPreferencesTableTable t) {
    final String? uid = activeAccountUserId;
    return uid == null ? t.accountUserId.isNull() : t.accountUserId.equals(uid);
  }

  @override
  Stream<UserPreferences> watchPreferences() {
    return (_db.select(_db.userPreferencesTable)..where(_scope))
        .watchSingleOrNull()
        .map(RowMappers.toUserPreferences)
        .handleError((Object error) {
          throw StorageFailure(
            userMessage: 'Unable to load your display preferences.',
            debugCause: error,
          );
        });
  }

  @override
  Future<UserPreferences> getPreferences() async {
    try {
      final UserPreferencesRow? row = await (_db.select(
        _db.userPreferencesTable,
      )..where(_scope)).getSingleOrNull();
      return RowMappers.toUserPreferences(row);
    } catch (error) {
      throw StorageFailure(
        userMessage: 'Unable to read your display preferences.',
        debugCause: error,
      );
    }
  }

  @override
  Future<void> setThemePreference(AppThemePreference preference) async {
    await _upsertPreferences(themeMode: Value<String>(preference.storageKey));
  }

  @override
  Future<void> setPreferOriginalTitles(bool enabled) async {
    await _upsertPreferences(preferOriginalTitles: Value<bool>(enabled));
  }

  @override
  Future<void> setHideUnwatchedEpisodeSpoilers(bool enabled) async {
    await _upsertPreferences(
      hideUnwatchedEpisodeSpoilers: Value<bool>(enabled),
    );
  }

  Future<void> _upsertPreferences({
    Value<String> themeMode = const Value<String>.absent(),
    Value<bool> preferOriginalTitles = const Value<bool>.absent(),
    Value<bool> hideUnwatchedEpisodeSpoilers = const Value<bool>.absent(),
  }) async {
    try {
      await _db.transaction(() async {
        final UserPreferencesRow? existing = await (_db.select(
          _db.userPreferencesTable,
        )..where(_scope)).getSingleOrNull();
        final int now = _clock().millisecondsSinceEpoch;

        if (existing == null) {
          await _db
              .into(_db.userPreferencesTable)
              .insert(
                UserPreferencesTableCompanion.insert(
                  accountUserId: Value<String?>(activeAccountUserId),
                  themeMode: themeMode,
                  preferOriginalTitles: preferOriginalTitles,
                  hideUnwatchedEpisodeSpoilers: hideUnwatchedEpisodeSpoilers,
                  clientEditedAt: now,
                ),
              );
        } else {
          await (_db.update(_db.userPreferencesTable)..where(
                ($UserPreferencesTableTable t) =>
                    t.localId.equals(existing.localId),
              ))
              .write(
                UserPreferencesTableCompanion(
                  themeMode: themeMode,
                  preferOriginalTitles: preferOriginalTitles,
                  hideUnwatchedEpisodeSpoilers: hideUnwatchedEpisodeSpoilers,
                  clientEditedAt: Value<int>(now),
                ),
              );
        }
      });
    } catch (error) {
      throw StorageFailure(
        userMessage: 'Could not save your preference locally.',
        debugCause: error,
      );
    }
  }
}
