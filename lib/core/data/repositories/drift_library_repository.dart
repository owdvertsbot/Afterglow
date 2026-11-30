import 'dart:async';

import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../database/afterglow_database.dart';
import 'row_mappers.dart';

/// Local-first Drift SQLite implementation of [LibraryRepository].
///
/// Scopes all Milestone 2 reads and writes strictly to `account_user_id IS NULL`
/// (device-local mode), separates active Collection membership from historical
/// `watch_logs` (`H-2`), applies truthful Movie vs. TV Series status rules
/// (`H-3`), reconciles auto-derived statuses on log deletion (`M-3`), and uses
/// targeted SQLite streams (`M-8`).
final class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository(
    this._db, {
    this.activeAccountUserId,
    DateTime Function()? clock,
    DateTime Function()? localDateClock,
  }) : _clock = clock ?? _defaultUtcClock,
       _localDateClock =
           localDateClock ?? (() => (clock ?? _defaultUtcClock)().toLocal());

  final AfterglowDatabase _db;

  /// `null` for device-local data; 36-char account UUID when linked in M6.
  final String? activeAccountUserId;
  final DateTime Function() _clock;
  final DateTime Function() _localDateClock;

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  int _nowMs() => _clock().millisecondsSinceEpoch;

  Expression<bool> _entryScope($UserMediaEntriesTableTable t) {
    final String? uid = activeAccountUserId;
    return uid == null ? t.accountUserId.isNull() : t.accountUserId.equals(uid);
  }

  Expression<bool> _logScope($WatchLogsTableTable t) {
    final String? uid = activeAccountUserId;
    return uid == null ? t.accountUserId.isNull() : t.accountUserId.equals(uid);
  }

  @override
  Stream<Map<String, PersonalWorkOverlay>> watchTrackedOverlayMap() {
    return _combineTwoStreams<
      List<UserMediaEntryRow>,
      List<WatchLogRow>,
      Map<String, PersonalWorkOverlay>
    >(
      (_db.select(_db.userMediaEntriesTable)..where(_entryScope)).watch(),
      (_db.select(_db.watchLogsTable)..where(
            ($WatchLogsTableTable t) => _logScope(t) & t.deletedAt.isNull(),
          ))
          .watch(),
      (List<UserMediaEntryRow> entryRows, List<WatchLogRow> logRows) {
        final Map<String, UserMediaEntry> entriesByWork =
            <String, UserMediaEntry>{
              for (final UserMediaEntryRow row in entryRows)
                row.workId: RowMappers.toUserMediaEntry(row),
            };
        final Map<String, List<WatchLog>> rawLogsByWork =
            <String, List<WatchLog>>{};
        for (final WatchLogRow row in logRows) {
          (rawLogsByWork[row.workId] ??= <WatchLog>[]).add(
            RowMappers.toWatchLog(row),
          );
        }

        final Set<String> touchedWorkIds = <String>{
          ...entriesByWork.keys,
          ...rawLogsByWork.keys,
        };
        final Map<String, PersonalWorkOverlay> overlays =
            <String, PersonalWorkOverlay>{};
        for (final String workId in touchedWorkIds) {
          overlays[workId] = (
            entry: entriesByWork[workId],
            watchLogs: WatchHistoryPolicy.resolveForWork(
              rawLogsByWork[workId] ?? const <WatchLog>[],
            ),
          );
        }
        return overlays;
      },
    );
  }

  @override
  Stream<List<TrackedMediaItem>> watchPersonalLibraryItems() {
    final Stream<List<UserMediaEntryRow>> activeEntriesStream =
        (_db.select(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  _entryScope(t) & t.deletedAt.isNull(),
            ))
            .watch();
    final Stream<List<WatchLogRow>> activeLogsStream =
        (_db.select(_db.watchLogsTable)..where(
              ($WatchLogsTableTable t) => _logScope(t) & t.deletedAt.isNull(),
            ))
            .watch();

    return _combineTwoStreamsAsync<
      List<UserMediaEntryRow>,
      List<WatchLogRow>,
      List<TrackedMediaItem>
    >(activeEntriesStream, activeLogsStream, (
      List<UserMediaEntryRow> entryRows,
      List<WatchLogRow> logRows,
    ) async {
      final Map<String, UserMediaEntry> activeCollectionEntries =
          <String, UserMediaEntry>{};
      for (final UserMediaEntryRow row in entryRows) {
        final UserMediaEntry mapped = RowMappers.toUserMediaEntry(row);
        if (mapped.isActiveInCollection) {
          activeCollectionEntries[mapped.workId] = mapped;
        }
      }
      if (activeCollectionEntries.isEmpty) {
        return const <TrackedMediaItem>[];
      }

      final List<String> workIds = activeCollectionEntries.keys.toList(
        growable: false,
      );
      final List<MediaWorkRow> workRows = await (_db.select(
        _db.mediaWorksTable,
      )..where(($MediaWorksTableTable t) => t.id.isIn(workIds))).get();

      final Map<String, List<WatchLog>> logsByWork = <String, List<WatchLog>>{};
      for (final WatchLogRow row in logRows) {
        if (activeCollectionEntries.containsKey(row.workId)) {
          (logsByWork[row.workId] ??= <WatchLog>[]).add(
            RowMappers.toWatchLog(row),
          );
        }
      }

      final List<TrackedMediaItem> items = <TrackedMediaItem>[];
      for (final MediaWorkRow workRow in workRows) {
        final UserMediaEntry? entry = activeCollectionEntries[workRow.id];
        if (entry == null) continue;
        items.add(
          TrackedMediaItem(
            work: RowMappers.toMediaWork(workRow),
            entry: entry,
            watchLogs: WatchHistoryPolicy.resolveForWork(
              logsByWork[workRow.id] ?? const <WatchLog>[],
            ),
          ),
        );
      }
      items.sort(
        (TrackedMediaItem a, TrackedMediaItem b) =>
            b.lastActivityMs.compareTo(a.lastActivityMs),
      );
      return items;
    });
  }

  @override
  Stream<List<WatchDiaryItem>> watchViewingDiary() {
    final Stream<List<WatchLogRow>> activeLogsStream =
        (_db.select(_db.watchLogsTable)..where(
              ($WatchLogsTableTable t) => _logScope(t) & t.deletedAt.isNull(),
            ))
            .watch();
    final Stream<List<UserMediaEntryRow>> entriesStream = (_db.select(
      _db.userMediaEntriesTable,
    )..where(_entryScope)).watch();

    return _combineTwoStreamsAsync<
      List<WatchLogRow>,
      List<UserMediaEntryRow>,
      List<WatchDiaryItem>
    >(activeLogsStream, entriesStream, (
      List<WatchLogRow> logRows,
      List<UserMediaEntryRow> entryRows,
    ) async {
      if (logRows.isEmpty) {
        return const <WatchDiaryItem>[];
      }

      final Map<String, List<WatchLog>> logsByWork = <String, List<WatchLog>>{};
      for (final WatchLogRow row in logRows) {
        (logsByWork[row.workId] ??= <WatchLog>[]).add(
          RowMappers.toWatchLog(row),
        );
      }

      final List<String> workIds = logsByWork.keys.toList(growable: false);
      final List<MediaWorkRow> workRows = await (_db.select(
        _db.mediaWorksTable,
      )..where(($MediaWorksTableTable t) => t.id.isIn(workIds))).get();
      final Map<String, MediaWork> worksById = <String, MediaWork>{
        for (final MediaWorkRow row in workRows)
          row.id: RowMappers.toMediaWork(row),
      };
      final Map<String, UserMediaEntry> entriesByWork =
          <String, UserMediaEntry>{
            for (final UserMediaEntryRow row in entryRows)
              row.workId: RowMappers.toUserMediaEntry(row),
          };

      final List<WatchDiaryItem> diary = <WatchDiaryItem>[];
      for (final MapEntry<String, List<WatchLog>> group in logsByWork.entries) {
        final MediaWork? work = worksById[group.key];
        if (work == null) continue;
        final List<ResolvedWatchLog> resolved =
            WatchHistoryPolicy.resolveForWork(group.value);
        for (final ResolvedWatchLog log in resolved) {
          diary.add(
            WatchDiaryItem(
              work: work,
              resolvedLog: log,
              entry: entriesByWork[work.id],
            ),
          );
        }
      }
      diary.sort(
        (WatchDiaryItem a, WatchDiaryItem b) =>
            WatchHistoryPolicy.compareNewestFirst(a.resolvedLog, b.resolvedLog),
      );
      return diary;
    });
  }

  @override
  Stream<List<TrackedMediaItem>> watchTrackedCatalogue() {
    return _combineThreeStreams<
      List<MediaWorkRow>,
      List<UserMediaEntryRow>,
      List<WatchLogRow>,
      List<TrackedMediaItem>
    >(
      _db.select(_db.mediaWorksTable).watch(),
      (_db.select(_db.userMediaEntriesTable)..where(_entryScope)).watch(),
      (_db.select(_db.watchLogsTable)..where(_logScope)).watch(),
      (
        List<MediaWorkRow> workRows,
        List<UserMediaEntryRow> entryRows,
        List<WatchLogRow> logRows,
      ) {
        final Map<String, UserMediaEntry> entriesByWork =
            <String, UserMediaEntry>{
              for (final UserMediaEntryRow row in entryRows)
                row.workId: RowMappers.toUserMediaEntry(row),
            };
        final Map<String, List<WatchLog>> logsByWork =
            <String, List<WatchLog>>{};
        for (final WatchLogRow row in logRows) {
          (logsByWork[row.workId] ??= <WatchLog>[]).add(
            RowMappers.toWatchLog(row),
          );
        }

        return workRows
            .map((MediaWorkRow workRow) {
              final MediaWork work = RowMappers.toMediaWork(workRow);
              final List<ResolvedWatchLog> resolvedLogs =
                  WatchHistoryPolicy.resolveForWork(
                    logsByWork[work.id] ?? const <WatchLog>[],
                  );
              return TrackedMediaItem(
                work: work,
                entry: entriesByWork[work.id],
                watchLogs: resolvedLogs,
              );
            })
            .toList(growable: false);
      },
    );
  }

  @override
  Stream<TrackedMediaItem?> watchTrackedItem(String workId) {
    final Stream<MediaWorkRow?> workStream =
        (_db.select(_db.mediaWorksTable)
              ..where(($MediaWorksTableTable t) => t.id.equals(workId)))
            .watchSingleOrNull();

    final Stream<UserMediaEntryRow?> entryStream =
        (_db.select(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.workId.equals(workId) & _entryScope(t),
            ))
            .watchSingleOrNull();

    final Stream<List<WatchLogRow>> logsStream =
        (_db.select(_db.watchLogsTable)..where(
              ($WatchLogsTableTable t) =>
                  t.workId.equals(workId) & _logScope(t),
            ))
            .watch();

    return _combineThreeStreams<
      MediaWorkRow?,
      UserMediaEntryRow?,
      List<WatchLogRow>,
      TrackedMediaItem?
    >(workStream, entryStream, logsStream, (
      MediaWorkRow? workRow,
      UserMediaEntryRow? entryRow,
      List<WatchLogRow> logRows,
    ) {
      if (workRow == null) {
        return null;
      }
      final List<ResolvedWatchLog> resolvedLogs =
          WatchHistoryPolicy.resolveForWork(logRows.map(RowMappers.toWatchLog));
      return TrackedMediaItem(
        work: RowMappers.toMediaWork(workRow),
        entry: entryRow == null ? null : RowMappers.toUserMediaEntry(entryRow),
        watchLogs: resolvedLogs,
      );
    });
  }

  @override
  Future<({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})>
  toggleWatchlist(String workId) async {
    return _guardStorage<
      ({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})
    >('Could not update your Watchlist.', () async {
      return _db.transaction(() async {
        final UserMediaEntryRow? existing = await _findEntryRow(workId);
        final EntryUndoSnapshot snapshot = _captureSnapshot(workId, existing);
        final int now = _nowMs();

        final bool currentlyWatchlisted =
            existing != null &&
            existing.deletedAt == null &&
            existing.status == TrackingStatus.watchlist.storageKey;

        if (currentlyWatchlisted) {
          await _removeWatchlistFromExisting(existing, now);
          return (addedToWatchlist: false, undoSnapshot: snapshot);
        }

        if (existing == null) {
          await _db
              .into(_db.userMediaEntriesTable)
              .insert(
                UserMediaEntriesTableCompanion.insert(
                  accountUserId: Value<String?>(activeAccountUserId),
                  workId: workId,
                  status: Value<String?>(TrackingStatus.watchlist.storageKey),
                  isStatusAutoFromLog: const Value<bool>(false),
                  statusPriorToAutoLog: const Value<String?>(null),
                  isFavourite: const Value<bool>(false),
                  addedAt: now,
                  statusClientEditedAt: now,
                  favouriteClientEditedAt: now,
                  ratingClientEditedAt: now,
                ),
              );
        } else {
          await (_db.update(_db.userMediaEntriesTable)..where(
                ($UserMediaEntriesTableTable t) =>
                    t.localId.equals(existing.localId),
              ))
              .write(
                UserMediaEntriesTableCompanion(
                  status: Value<String?>(TrackingStatus.watchlist.storageKey),
                  isStatusAutoFromLog: const Value<bool>(false),
                  statusPriorToAutoLog: const Value<String?>(null),
                  deletedAt: const Value<int?>(null),
                  addedAt: existing.deletedAt != null
                      ? Value<int>(now)
                      : const Value<int>.absent(),
                  statusClientEditedAt: Value<int>(now),
                ),
              );
        }

        return (addedToWatchlist: true, undoSnapshot: snapshot);
      });
    });
  }

  @override
  Future<EntryUndoSnapshot> removeFromWatchlist(String workId) async {
    return _guardStorage<EntryUndoSnapshot>(
      'Could not remove this title from your Watchlist.',
      () async {
        return _db.transaction(() async {
          final UserMediaEntryRow? existing = await _findEntryRow(workId);
          final EntryUndoSnapshot snapshot = _captureSnapshot(workId, existing);
          if (existing == null ||
              existing.deletedAt != null ||
              existing.status != TrackingStatus.watchlist.storageKey) {
            return snapshot;
          }
          await _removeWatchlistFromExisting(existing, _nowMs());
          return snapshot;
        });
      },
    );
  }

  Future<void> _removeWatchlistFromExisting(
    UserMediaEntryRow existing,
    int now,
  ) async {
    final int activeLogsCount = await _countActiveLogsForWork(existing.workId);
    String? fallbackStatus;
    bool nextIsAuto = false;
    if (activeLogsCount > 0) {
      final MediaWorkRow? workRow =
          await (_db.select(_db.mediaWorksTable)..where(
                ($MediaWorksTableTable t) => t.id.equals(existing.workId),
              ))
              .getSingleOrNull();
      final bool isTv = workRow?.mediaType == MediaType.tv.storageKey;
      // Never imply an entire TV series is completed from a title-level log (H-3).
      fallbackStatus = isTv
          ? TrackingStatus.watching.storageKey
          : TrackingStatus.completed.storageKey;
      nextIsAuto = true;
    }

    final bool keepActiveRow =
        fallbackStatus != null ||
        existing.isFavourite ||
        existing.ratingSteps != null;

    await (_db.update(_db.userMediaEntriesTable)..where(
          ($UserMediaEntriesTableTable t) => t.localId.equals(existing.localId),
        ))
        .write(
          UserMediaEntriesTableCompanion(
            status: Value<String?>(fallbackStatus),
            isStatusAutoFromLog: Value<bool>(nextIsAuto),
            statusPriorToAutoLog: const Value<String?>(null),
            completedAt: fallbackStatus == TrackingStatus.completed.storageKey
                ? Value<int?>(existing.completedAt ?? now)
                : const Value<int?>(null),
            deletedAt: Value<int?>(keepActiveRow ? null : now),
            statusClientEditedAt: Value<int>(now),
          ),
        );
  }

  @override
  Future<void> setTrackingStatus(String workId, TrackingStatus? status) async {
    return _guardStorage<void>('Could not update tracking status.', () async {
      await _db.transaction(() async {
        final UserMediaEntryRow? existing = await _findEntryRow(workId);
        final int now = _nowMs();

        if (status == null) {
          if (existing == null || existing.deletedAt != null) {
            return;
          }
          final bool keepRow =
              existing.isFavourite || existing.ratingSteps != null;
          await (_db.update(_db.userMediaEntriesTable)..where(
                ($UserMediaEntriesTableTable t) =>
                    t.localId.equals(existing.localId),
              ))
              .write(
                UserMediaEntriesTableCompanion(
                  status: const Value<String?>(null),
                  isStatusAutoFromLog: const Value<bool>(false),
                  statusPriorToAutoLog: const Value<String?>(null),
                  completedAt: const Value<int?>(null),
                  deletedAt: Value<int?>(keepRow ? null : now),
                  statusClientEditedAt: Value<int>(now),
                ),
              );
          return;
        }

        final int? completedAt = status == TrackingStatus.completed
            ? (existing?.completedAt ?? now)
            : null;

        if (existing == null) {
          await _db
              .into(_db.userMediaEntriesTable)
              .insert(
                UserMediaEntriesTableCompanion.insert(
                  accountUserId: Value<String?>(activeAccountUserId),
                  workId: workId,
                  status: Value<String?>(status.storageKey),
                  isStatusAutoFromLog: const Value<bool>(false),
                  statusPriorToAutoLog: const Value<String?>(null),
                  completedAt: Value<int?>(completedAt),
                  addedAt: now,
                  statusClientEditedAt: now,
                  favouriteClientEditedAt: now,
                  ratingClientEditedAt: now,
                ),
              );
        } else {
          await (_db.update(_db.userMediaEntriesTable)..where(
                ($UserMediaEntriesTableTable t) =>
                    t.localId.equals(existing.localId),
              ))
              .write(
                UserMediaEntriesTableCompanion(
                  status: Value<String?>(status.storageKey),
                  isStatusAutoFromLog: const Value<bool>(false),
                  statusPriorToAutoLog: const Value<String?>(null),
                  completedAt: Value<int?>(completedAt),
                  deletedAt: const Value<int?>(null),
                  addedAt: existing.deletedAt != null
                      ? Value<int>(now)
                      : const Value<int>.absent(),
                  statusClientEditedAt: Value<int>(now),
                ),
              );
        }
      });
    });
  }

  @override
  Future<bool> toggleFavourite(String workId) async {
    return _guardStorage<bool>('Could not update favourites.', () async {
      return _db.transaction(() async {
        final UserMediaEntryRow? existing = await _findEntryRow(workId);
        final int now = _nowMs();

        if (existing == null) {
          await _db
              .into(_db.userMediaEntriesTable)
              .insert(
                UserMediaEntriesTableCompanion.insert(
                  accountUserId: Value<String?>(activeAccountUserId),
                  workId: workId,
                  isFavourite: const Value<bool>(true),
                  addedAt: now,
                  statusClientEditedAt: now,
                  favouriteClientEditedAt: now,
                  ratingClientEditedAt: now,
                ),
              );
          return true;
        }

        final bool wasDeleted = existing.deletedAt != null;
        final bool nextFavourite = wasDeleted ? true : !existing.isFavourite;
        final String? preservedStatus = wasDeleted ? null : existing.status;
        final int? preservedRating = wasDeleted ? null : existing.ratingSteps;
        final bool keepRow =
            nextFavourite || preservedStatus != null || preservedRating != null;

        await (_db.update(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.localId.equals(existing.localId),
            ))
            .write(
              UserMediaEntriesTableCompanion(
                status: Value<String?>(preservedStatus),
                isStatusAutoFromLog: wasDeleted
                    ? const Value<bool>(false)
                    : const Value<bool>.absent(),
                statusPriorToAutoLog: wasDeleted
                    ? const Value<String?>(null)
                    : const Value<String?>.absent(),
                isFavourite: Value<bool>(nextFavourite),
                ratingSteps: Value<int?>(preservedRating),
                addedAt: wasDeleted
                    ? Value<int>(now)
                    : const Value<int>.absent(),
                deletedAt: Value<int?>(keepRow ? null : now),
                favouriteClientEditedAt: Value<int>(now),
              ),
            );
        return nextFavourite;
      });
    });
  }

  @override
  Future<void> setPersonalRating(String workId, HalfStarRating? rating) async {
    return _guardStorage<void>('Could not save your rating.', () async {
      await _db.transaction(() async {
        final UserMediaEntryRow? existing = await _findEntryRow(workId);
        final int now = _nowMs();

        if (existing == null) {
          if (rating == null) {
            return;
          }
          await _db
              .into(_db.userMediaEntriesTable)
              .insert(
                UserMediaEntriesTableCompanion.insert(
                  accountUserId: Value<String?>(activeAccountUserId),
                  workId: workId,
                  ratingSteps: Value<int?>(rating.steps),
                  addedAt: now,
                  statusClientEditedAt: now,
                  favouriteClientEditedAt: now,
                  ratingClientEditedAt: now,
                ),
              );
          return;
        }

        final bool wasDeleted = existing.deletedAt != null;
        final String? effectiveStatus = wasDeleted ? null : existing.status;
        final bool effectiveFav = wasDeleted ? false : existing.isFavourite;
        final bool keepRow =
            rating != null || effectiveStatus != null || effectiveFav;

        await (_db.update(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.localId.equals(existing.localId),
            ))
            .write(
              UserMediaEntriesTableCompanion(
                status: Value<String?>(effectiveStatus),
                isStatusAutoFromLog: wasDeleted
                    ? const Value<bool>(false)
                    : const Value<bool>.absent(),
                statusPriorToAutoLog: wasDeleted
                    ? const Value<String?>(null)
                    : const Value<String?>.absent(),
                isFavourite: Value<bool>(effectiveFav),
                ratingSteps: Value<int?>(rating?.steps),
                addedAt: wasDeleted
                    ? Value<int>(now)
                    : const Value<int>.absent(),
                deletedAt: Value<int?>(keepRow ? null : now),
                ratingClientEditedAt: Value<int>(now),
              ),
            );
      });
    });
  }

  @override
  Future<EntryUndoSnapshot> removeFromLibrary(String workId) async {
    return _guardStorage<EntryUndoSnapshot>(
      'Could not remove this title from your Collection.',
      () async {
        return _db.transaction(() async {
          final UserMediaEntryRow? existing = await _findEntryRow(workId);
          final EntryUndoSnapshot snapshot = _captureSnapshot(workId, existing);
          if (existing == null || existing.deletedAt != null) {
            return snapshot;
          }
          final int now = _nowMs();
          await (_db.update(_db.userMediaEntriesTable)..where(
                ($UserMediaEntriesTableTable t) =>
                    t.localId.equals(existing.localId),
              ))
              .write(
                UserMediaEntriesTableCompanion(
                  status: const Value<String?>(null),
                  isStatusAutoFromLog: const Value<bool>(false),
                  statusPriorToAutoLog: const Value<String?>(null),
                  completedAt: const Value<int?>(null),
                  isFavourite: const Value<bool>(false),
                  ratingSteps: const Value<int?>(null),
                  deletedAt: Value<int?>(now),
                  statusClientEditedAt: Value<int>(now),
                  favouriteClientEditedAt: Value<int>(now),
                  ratingClientEditedAt: Value<int>(now),
                ),
              );
          return snapshot;
        });
      },
    );
  }

  @override
  Future<void> restoreEntrySnapshot(EntryUndoSnapshot snapshot) async {
    return _guardStorage<void>('Could not undo that change.', () async {
      await _db.transaction(() async {
        await _restoreEntrySnapshotInTxn(snapshot, _nowMs());
      });
    });
  }

  Future<void> _restoreEntrySnapshotInTxn(
    EntryUndoSnapshot snapshot,
    int now,
  ) async {
    final UserMediaEntryRow? existing = await _findEntryRow(snapshot.workId);

    if (!snapshot.hadActiveRow) {
      if (existing != null) {
        await (_db.update(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.localId.equals(existing.localId),
            ))
            .write(
              UserMediaEntriesTableCompanion(
                status: const Value<String?>(null),
                isStatusAutoFromLog: const Value<bool>(false),
                statusPriorToAutoLog: const Value<String?>(null),
                completedAt: const Value<int?>(null),
                isFavourite: const Value<bool>(false),
                ratingSteps: const Value<int?>(null),
                deletedAt: Value<int?>(now),
                statusClientEditedAt: Value<int>(now),
              ),
            );
      }
      return;
    }

    if (existing == null) {
      await _db
          .into(_db.userMediaEntriesTable)
          .insert(
            UserMediaEntriesTableCompanion.insert(
              accountUserId: Value<String?>(activeAccountUserId),
              workId: snapshot.workId,
              status: Value<String?>(snapshot.previousStatus?.storageKey),
              isStatusAutoFromLog: Value<bool>(
                snapshot.previousIsStatusAutoFromLog,
              ),
              statusPriorToAutoLog: Value<String?>(
                snapshot.previousStatusPriorToAutoLog?.storageKey,
              ),
              isFavourite: Value<bool>(snapshot.previousIsFavourite),
              ratingSteps: Value<int?>(snapshot.previousRating?.steps),
              addedAt: snapshot.previousAddedAtMs ?? now,
              completedAt: Value<int?>(snapshot.previousCompletedAtMs),
              statusClientEditedAt: now,
              favouriteClientEditedAt: now,
              ratingClientEditedAt: now,
            ),
          );
    } else {
      await (_db.update(_db.userMediaEntriesTable)..where(
            ($UserMediaEntriesTableTable t) =>
                t.localId.equals(existing.localId),
          ))
          .write(
            UserMediaEntriesTableCompanion(
              status: Value<String?>(snapshot.previousStatus?.storageKey),
              isStatusAutoFromLog: Value<bool>(
                snapshot.previousIsStatusAutoFromLog,
              ),
              statusPriorToAutoLog: Value<String?>(
                snapshot.previousStatusPriorToAutoLog?.storageKey,
              ),
              isFavourite: Value<bool>(snapshot.previousIsFavourite),
              ratingSteps: Value<int?>(snapshot.previousRating?.steps),
              addedAt: Value<int>(
                snapshot.previousAddedAtMs ?? existing.addedAt,
              ),
              completedAt: Value<int?>(snapshot.previousCompletedAtMs),
              deletedAt: const Value<int?>(null),
              statusClientEditedAt: Value<int>(now),
              favouriteClientEditedAt: Value<int>(now),
              ratingClientEditedAt: Value<int>(now),
            ),
          );
    }
  }

  @override
  Future<WatchLog> logViewing({
    required String workId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? rating,
    bool updateOverallRating = true,
    bool? isRewatchOverride,
    bool markCompletedIfQueued = true,
  }) async {
    return _guardStorage<
      WatchLog
    >('Could not save your viewing log.', () async {
      return _db.transaction(() async {
        final MediaWorkRow? workRow =
            await (_db.select(_db.mediaWorksTable)
                  ..where(($MediaWorksTableTable t) => t.id.equals(workId)))
                .getSingleOrNull();
        if (workRow == null) {
          throw const DomainValidationException(
            'Title could not be found in local catalogue.',
          );
        }
        final MediaType mediaType = MediaType.fromStorageKey(workRow.mediaType);

        watchDate.ensureNotInFuture(_localDateClock());
        final DateTime currentUtc = _clock();
        final int now = currentUtc.millisecondsSinceEpoch;
        final String logId = UuidV7.generate(now: currentUtc);

        await _db
            .into(_db.watchLogsTable)
            .insert(
              WatchLogsTableCompanion.insert(
                id: logId,
                accountUserId: Value<String?>(activeAccountUserId),
                workId: workId,
                datePrecision: watchDate.precision.storageKey,
                watchedYear: Value<int?>(watchDate.year),
                watchedMonth: Value<int?>(watchDate.month),
                watchedDay: Value<int?>(watchDate.day),
                isRewatchOverride: Value<bool?>(isRewatchOverride),
                ratingStepsAtLog: Value<int?>(rating?.steps),
                createdAt: now,
                clientEditedAt: now,
              ),
            );

        final UserMediaEntryRow? existing = await _findEntryRow(workId);
        final bool wasDeleted = existing != null && existing.deletedAt != null;
        final TrackingStatus? currentStatus = (existing != null && !wasDeleted)
            ? TrackingStatus.tryFromStorageKey(existing.status)
            : null;

        // Truthful Movie vs. TV Series status transitions (H-3 & M-3):
        // - Movies auto-transition untracked/watchlisted items to Completed.
        // - TV Series NEVER auto-transition to Completed before M5 episode
        //   tracking; untracked/watchlisted TV series transition to Watching
        //   while preserving explicit Watching, Paused, Dropped, or Completed!
        final TrackingStatus targetAutoStatus = mediaType == MediaType.tv
            ? TrackingStatus.watching
            : TrackingStatus.completed;

        TrackingStatus? nextStatus = currentStatus;
        bool nextIsAuto = (existing != null && !wasDeleted)
            ? existing.isStatusAutoFromLog
            : false;
        TrackingStatus? nextPrior = (existing != null && !wasDeleted)
            ? TrackingStatus.tryFromStorageKey(existing.statusPriorToAutoLog)
            : null;
        bool statusChanged = false;

        if (currentStatus == null) {
          if (markCompletedIfQueued) {
            nextStatus = targetAutoStatus;
            nextIsAuto = true;
            nextPrior = null;
            statusChanged = true;
          }
        } else if (currentStatus == TrackingStatus.watchlist) {
          if (markCompletedIfQueued) {
            nextStatus = targetAutoStatus;
            nextIsAuto = true;
            nextPrior = TrackingStatus.watchlist;
            statusChanged = true;
          }
        }

        if (existing == null) {
          final int? effectiveRating = updateOverallRating
              ? rating?.steps
              : null;
          if (nextStatus != null || effectiveRating != null) {
            await _db
                .into(_db.userMediaEntriesTable)
                .insert(
                  UserMediaEntriesTableCompanion.insert(
                    accountUserId: Value<String?>(activeAccountUserId),
                    workId: workId,
                    status: Value<String?>(nextStatus?.storageKey),
                    isStatusAutoFromLog: Value<bool>(nextIsAuto),
                    statusPriorToAutoLog: Value<String?>(nextPrior?.storageKey),
                    ratingSteps: Value<int?>(effectiveRating),
                    addedAt: now,
                    completedAt: Value<int?>(
                      nextStatus == TrackingStatus.completed ? now : null,
                    ),
                    statusClientEditedAt: now,
                    favouriteClientEditedAt: now,
                    ratingClientEditedAt: now,
                  ),
                );
          }
        } else {
          final int? nextRatingSteps = (updateOverallRating && rating != null)
              ? rating.steps
              : (wasDeleted ? null : existing.ratingSteps);
          final bool nextFav = wasDeleted ? false : existing.isFavourite;
          final bool keepActive =
              nextStatus != null || nextFav || nextRatingSteps != null;
          if (keepActive) {
            await (_db.update(_db.userMediaEntriesTable)..where(
                  ($UserMediaEntriesTableTable t) =>
                      t.localId.equals(existing.localId),
                ))
                .write(
                  UserMediaEntriesTableCompanion(
                    status: Value<String?>(nextStatus?.storageKey),
                    isStatusAutoFromLog: Value<bool>(nextIsAuto),
                    statusPriorToAutoLog: Value<String?>(nextPrior?.storageKey),
                    isFavourite: Value<bool>(nextFav),
                    ratingSteps: Value<int?>(nextRatingSteps),
                    addedAt: wasDeleted
                        ? Value<int>(now)
                        : const Value<int>.absent(),
                    completedAt: Value<int?>(
                      nextStatus == TrackingStatus.completed
                          ? (wasDeleted ? now : (existing.completedAt ?? now))
                          : (wasDeleted ? null : existing.completedAt),
                    ),
                    deletedAt: const Value<int?>(null),
                    statusClientEditedAt: statusChanged || wasDeleted
                        ? Value<int>(now)
                        : const Value<int>.absent(),
                    ratingClientEditedAt:
                        (updateOverallRating && rating != null)
                        ? Value<int>(now)
                        : const Value<int>.absent(),
                  ),
                );
          }
        }

        final WatchLogRow inserted = await (_db.select(
          _db.watchLogsTable,
        )..where(($WatchLogsTableTable t) => t.id.equals(logId))).getSingle();
        return RowMappers.toWatchLog(inserted);
      });
    });
  }

  @override
  Future<WatchLog> updateViewingLog({
    required String logId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? ratingAtLog,
    bool? isRewatchOverride,
    bool syncOverallRating = false,
  }) async {
    return _guardStorage<WatchLog>(
      'Could not update this viewing log.',
      () async {
        return _db.transaction(() async {
          final WatchLogRow? existing =
              await (_db.select(_db.watchLogsTable)..where(
                    ($WatchLogsTableTable t) =>
                        t.id.equals(logId) & _logScope(t),
                  ))
                  .getSingleOrNull();
          if (existing == null || existing.deletedAt != null) {
            throw const DomainValidationException(
              'Viewing log could not be found.',
            );
          }

          watchDate.ensureNotInFuture(_localDateClock());
          final int now = _nowMs();
          await (_db.update(
            _db.watchLogsTable,
          )..where(($WatchLogsTableTable t) => t.id.equals(logId))).write(
            WatchLogsTableCompanion(
              datePrecision: Value<String>(watchDate.precision.storageKey),
              watchedYear: Value<int?>(watchDate.year),
              watchedMonth: Value<int?>(watchDate.month),
              watchedDay: Value<int?>(watchDate.day),
              ratingStepsAtLog: Value<int?>(ratingAtLog?.steps),
              isRewatchOverride: Value<bool?>(isRewatchOverride),
              clientEditedAt: Value<int>(now),
            ),
          );

          if (syncOverallRating && ratingAtLog != null) {
            await setPersonalRating(existing.workId, ratingAtLog);
          }

          final WatchLogRow updated = await (_db.select(
            _db.watchLogsTable,
          )..where(($WatchLogsTableTable t) => t.id.equals(logId))).getSingle();
          return RowMappers.toWatchLog(updated);
        });
      },
    );
  }

  @override
  Future<DeletedWatchLogUndo?> deleteViewingLogWithReconciliation(
    String logId,
  ) async {
    return _guardStorage<DeletedWatchLogUndo?>(
      'Could not remove this viewing log.',
      () async {
        return _db.transaction(() async {
          final WatchLogRow? existing =
              await (_db.select(_db.watchLogsTable)..where(
                    ($WatchLogsTableTable t) =>
                        t.id.equals(logId) & _logScope(t),
                  ))
                  .getSingleOrNull();
          if (existing == null || existing.deletedAt != null) {
            return null;
          }

          final int now = _nowMs();
          await (_db.update(
            _db.watchLogsTable,
          )..where(($WatchLogsTableTable t) => t.id.equals(logId))).write(
            WatchLogsTableCompanion(
              deletedAt: Value<int?>(now),
              clientEditedAt: Value<int>(now),
            ),
          );

          EntryUndoSnapshot? reconciledEntrySnapshot;
          final int remainingLogs = await _countActiveLogsForWork(
            existing.workId,
          );
          if (remainingLogs == 0) {
            final UserMediaEntryRow? entryRow = await _findEntryRow(
              existing.workId,
            );
            if (entryRow != null &&
                entryRow.deletedAt == null &&
                entryRow.isStatusAutoFromLog) {
              reconciledEntrySnapshot = _captureSnapshot(
                existing.workId,
                entryRow,
              );
              final String? revertedStatus = entryRow.statusPriorToAutoLog;
              final bool keepRow =
                  revertedStatus != null ||
                  entryRow.isFavourite ||
                  entryRow.ratingSteps != null;
              await (_db.update(_db.userMediaEntriesTable)..where(
                    ($UserMediaEntriesTableTable t) =>
                        t.localId.equals(entryRow.localId),
                  ))
                  .write(
                    UserMediaEntriesTableCompanion(
                      status: Value<String?>(revertedStatus),
                      isStatusAutoFromLog: const Value<bool>(false),
                      statusPriorToAutoLog: const Value<String?>(null),
                      completedAt: const Value<int?>(null),
                      deletedAt: Value<int?>(keepRow ? null : now),
                      statusClientEditedAt: Value<int>(now),
                    ),
                  );
            }
          }

          return DeletedWatchLogUndo(
            deletedLog: RowMappers.toWatchLog(existing),
            reconciledEntrySnapshot: reconciledEntrySnapshot,
          );
        });
      },
    );
  }

  @override
  Future<WatchLog?> deleteViewingLog(String logId) async {
    final DeletedWatchLogUndo? result =
        await deleteViewingLogWithReconciliation(logId);
    return result?.deletedLog;
  }

  @override
  Future<void> restoreViewingLog(String logId) async {
    return _guardStorage<void>('Could not restore this viewing log.', () async {
      final int now = _nowMs();
      await (_db.update(_db.watchLogsTable)..where(
            ($WatchLogsTableTable t) => t.id.equals(logId) & _logScope(t),
          ))
          .write(
            WatchLogsTableCompanion(
              deletedAt: const Value<int?>(null),
              clientEditedAt: Value<int>(now),
            ),
          );
    });
  }

  @override
  Future<void> restoreDeletedWatchLog(DeletedWatchLogUndo undo) async {
    return _guardStorage<void>('Could not restore this viewing log.', () async {
      await _db.transaction(() async {
        final int now = _nowMs();
        await (_db.update(_db.watchLogsTable)..where(
              ($WatchLogsTableTable t) =>
                  t.id.equals(undo.deletedLog.id) & _logScope(t),
            ))
            .write(
              WatchLogsTableCompanion(
                deletedAt: const Value<int?>(null),
                clientEditedAt: Value<int>(now),
              ),
            );
        if (undo.reconciledEntrySnapshot != null) {
          await _restoreEntrySnapshotInTxn(undo.reconciledEntrySnapshot!, now);
        }
      });
    });
  }

  Future<UserMediaEntryRow?> _findEntryRow(String workId) {
    return (_db.select(_db.userMediaEntriesTable)..where(
          ($UserMediaEntriesTableTable t) =>
              t.workId.equals(workId) & _entryScope(t),
        ))
        .getSingleOrNull();
  }

  Future<int> _countActiveLogsForWork(String workId) async {
    final Expression<int> countExp = _db.watchLogsTable.id.count();
    final JoinedSelectStatement<$WatchLogsTableTable, WatchLogRow> query =
        _db.selectOnly(_db.watchLogsTable)
          ..addColumns(<Expression<Object>>[countExp])
          ..where(
            _db.watchLogsTable.workId.equals(workId) &
                _db.watchLogsTable.deletedAt.isNull() &
                _logScope(_db.watchLogsTable),
          );
    final TypedResult row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  EntryUndoSnapshot _captureSnapshot(String workId, UserMediaEntryRow? row) {
    if (row == null || row.deletedAt != null) {
      return EntryUndoSnapshot(workId: workId, hadActiveRow: false);
    }
    return EntryUndoSnapshot(
      workId: workId,
      hadActiveRow: true,
      previousStatus: TrackingStatus.tryFromStorageKey(row.status),
      previousIsStatusAutoFromLog: row.isStatusAutoFromLog,
      previousStatusPriorToAutoLog: TrackingStatus.tryFromStorageKey(
        row.statusPriorToAutoLog,
      ),
      previousIsFavourite: row.isFavourite,
      previousRating: HalfStarRating.tryFromSteps(row.ratingSteps),
      previousAddedAtMs: row.addedAt,
      previousCompletedAtMs: row.completedAt,
    );
  }

  Future<T> _guardStorage<T>(
    String fallbackUserMessage,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on DomainValidationException {
      rethrow;
    } on StorageFailure {
      rethrow;
    } catch (error) {
      throw StorageFailure(userMessage: fallbackUserMessage, debugCause: error);
    }
  }
}

Stream<R> _combineTwoStreams<A, B, R>(
  Stream<A> streamA,
  Stream<B> streamB,
  R Function(A a, B b) combiner,
) {
  return Stream<R>.multi((MultiStreamController<R> controller) {
    A? latestA;
    B? latestB;
    bool hasA = false;
    bool hasB = false;

    void emitIfReady() {
      if (hasA && hasB && !controller.isClosed) {
        try {
          controller.add(combiner(latestA as A, latestB as B));
        } catch (error, stackTrace) {
          controller.addError(
            StorageFailure(
              userMessage: 'Unable to load your personal cinema library.',
              debugCause: error,
            ),
            stackTrace,
          );
        }
      }
    }

    void handleStreamError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(
          error is StorageFailure
              ? error
              : StorageFailure(
                  userMessage: 'Unable to read local library storage.',
                  debugCause: error,
                ),
          stackTrace,
        );
      }
    }

    final StreamSubscription<A> subA = streamA.listen((A value) {
      latestA = value;
      hasA = true;
      emitIfReady();
    }, onError: handleStreamError);
    final StreamSubscription<B> subB = streamB.listen((B value) {
      latestB = value;
      hasB = true;
      emitIfReady();
    }, onError: handleStreamError);

    controller.onCancel = () async {
      await subA.cancel();
      await subB.cancel();
    };
  });
}

Stream<R> _combineTwoStreamsAsync<A, B, R>(
  Stream<A> streamA,
  Stream<B> streamB,
  Future<R> Function(A a, B b) combiner,
) {
  return Stream<R>.multi((MultiStreamController<R> controller) {
    A? latestA;
    B? latestB;
    bool hasA = false;
    bool hasB = false;
    int generation = 0;

    void emitIfReady() {
      if (hasA && hasB && !controller.isClosed) {
        final int currentGen = ++generation;
        final A snapA = latestA as A;
        final B snapB = latestB as B;
        combiner(snapA, snapB).then(
          (R result) {
            if (!controller.isClosed && currentGen == generation) {
              controller.add(result);
            }
          },
          onError: (Object error, StackTrace stackTrace) {
            if (!controller.isClosed && currentGen == generation) {
              controller.addError(
                error is StorageFailure
                    ? error
                    : StorageFailure(
                        userMessage:
                            'Unable to load your personal cinema library.',
                        debugCause: error,
                      ),
                stackTrace,
              );
            }
          },
        );
      }
    }

    void handleStreamError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(
          error is StorageFailure
              ? error
              : StorageFailure(
                  userMessage: 'Unable to read local library storage.',
                  debugCause: error,
                ),
          stackTrace,
        );
      }
    }

    final StreamSubscription<A> subA = streamA.listen((A value) {
      latestA = value;
      hasA = true;
      emitIfReady();
    }, onError: handleStreamError);
    final StreamSubscription<B> subB = streamB.listen((B value) {
      latestB = value;
      hasB = true;
      emitIfReady();
    }, onError: handleStreamError);

    controller.onCancel = () async {
      await subA.cancel();
      await subB.cancel();
    };
  });
}

Stream<R> _combineThreeStreams<A, B, C, R>(
  Stream<A> streamA,
  Stream<B> streamB,
  Stream<C> streamC,
  R Function(A a, B b, C c) combiner,
) {
  return Stream<R>.multi((MultiStreamController<R> controller) {
    A? latestA;
    B? latestB;
    C? latestC;
    bool hasA = false;
    bool hasB = false;
    bool hasC = false;

    void emitIfReady() {
      if (hasA && hasB && hasC && !controller.isClosed) {
        try {
          controller.add(combiner(latestA as A, latestB as B, latestC as C));
        } catch (error, stackTrace) {
          controller.addError(
            StorageFailure(
              userMessage: 'Unable to load your personal cinema library.',
              debugCause: error,
            ),
            stackTrace,
          );
        }
      }
    }

    void handleStreamError(Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(
          error is StorageFailure
              ? error
              : StorageFailure(
                  userMessage: 'Unable to read local library storage.',
                  debugCause: error,
                ),
          stackTrace,
        );
      }
    }

    final StreamSubscription<A> subA = streamA.listen((A value) {
      latestA = value;
      hasA = true;
      emitIfReady();
    }, onError: handleStreamError);
    final StreamSubscription<B> subB = streamB.listen((B value) {
      latestB = value;
      hasB = true;
      emitIfReady();
    }, onError: handleStreamError);
    final StreamSubscription<C> subC = streamC.listen((C value) {
      latestC = value;
      hasC = true;
      emitIfReady();
    }, onError: handleStreamError);

    controller.onCancel = () async {
      await subA.cancel();
      await subB.cancel();
      await subC.cancel();
    };
  });
}
