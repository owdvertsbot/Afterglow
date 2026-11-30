import 'dart:async';

import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import '../database/afterglow_database.dart';
import 'row_mappers.dart';

/// Local-first Drift SQLite implementation of [LibraryRepository].
///
/// Scopes all Milestone 2 reads and writes strictly to `account_user_id IS NULL`
/// (device-local mode) and wraps multi-step status + viewing-log mutations in
/// atomic SQLite transactions.
final class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository(
    this._db, {
    this.activeAccountUserId,
    DateTime Function()? clock,
  }) : _clock = clock ?? _defaultUtcClock;

  final AfterglowDatabase _db;

  /// `null` for device-local data; 36-char account UUID when linked in M6.
  final String? activeAccountUserId;
  final DateTime Function() _clock;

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
    return watchTrackedCatalogue().map((List<TrackedMediaItem> items) {
      for (final TrackedMediaItem item in items) {
        if (item.work.id == workId) {
          return item;
        }
      }
      return null;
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
    final String? fallbackStatus = activeLogsCount > 0
        ? TrackingStatus.completed.storageKey
        : null;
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
            completedAt: fallbackStatus == TrackingStatus.completed.storageKey
                ? Value<int?>(existing.completedAt ?? now)
                : const Value<int?>.absent(),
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
                  deletedAt: Value<int?>(keepRow ? null : now),
                  statusClientEditedAt: Value<int>(now),
                ),
              );
          return;
        }

        final int? completedAt = status == TrackingStatus.completed
            ? (existing?.completedAt ?? now)
            : existing?.completedAt;

        if (existing == null) {
          await _db
              .into(_db.userMediaEntriesTable)
              .insert(
                UserMediaEntriesTableCompanion.insert(
                  accountUserId: Value<String?>(activeAccountUserId),
                  workId: workId,
                  status: Value<String?>(status.storageKey),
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

        final bool nextFavourite = existing.deletedAt != null
            ? true
            : !existing.isFavourite;
        final bool keepRow =
            nextFavourite ||
            existing.status != null ||
            existing.ratingSteps != null;

        await (_db.update(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.localId.equals(existing.localId),
            ))
            .write(
              UserMediaEntriesTableCompanion(
                isFavourite: Value<bool>(nextFavourite),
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

        final String? effectiveStatus = existing.deletedAt != null
            ? null
            : existing.status;
        final bool effectiveFav = existing.deletedAt != null
            ? false
            : existing.isFavourite;
        final bool keepRow =
            rating != null || effectiveStatus != null || effectiveFav;

        await (_db.update(_db.userMediaEntriesTable)..where(
              ($UserMediaEntriesTableTable t) =>
                  t.localId.equals(existing.localId),
            ))
            .write(
              UserMediaEntriesTableCompanion(
                status: Value<String?>(effectiveStatus),
                isFavourite: Value<bool>(effectiveFav),
                ratingSteps: Value<int?>(rating?.steps),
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
      'Could not remove this title from your Library.',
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
        final UserMediaEntryRow? existing = await _findEntryRow(
          snapshot.workId,
        );
        final int now = _nowMs();

        if (!snapshot.hadActiveRow) {
          if (existing != null) {
            await (_db.update(_db.userMediaEntriesTable)..where(
                  ($UserMediaEntriesTableTable t) =>
                      t.localId.equals(existing.localId),
                ))
                .write(
                  UserMediaEntriesTableCompanion(
                    status: const Value<String?>(null),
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
      });
    });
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
    return _guardStorage<WatchLog>(
      'Could not save your viewing log.',
      () async {
        return _db.transaction(() async {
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
          final bool shouldSetCompleted =
              existing == null ||
              existing.deletedAt != null ||
              existing.status == null ||
              (markCompletedIfQueued &&
                  existing.status == TrackingStatus.watchlist.storageKey);

          final String? nextStatus = shouldSetCompleted
              ? TrackingStatus.completed.storageKey
              : existing.status;

          if (existing == null) {
            await _db
                .into(_db.userMediaEntriesTable)
                .insert(
                  UserMediaEntriesTableCompanion.insert(
                    accountUserId: Value<String?>(activeAccountUserId),
                    workId: workId,
                    status: Value<String?>(nextStatus),
                    ratingSteps: Value<int?>(
                      updateOverallRating ? rating?.steps : null,
                    ),
                    addedAt: now,
                    completedAt: Value<int?>(
                      nextStatus == TrackingStatus.completed.storageKey
                          ? now
                          : null,
                    ),
                    statusClientEditedAt: now,
                    favouriteClientEditedAt: now,
                    ratingClientEditedAt: now,
                  ),
                );
          } else {
            final bool wasDeleted = existing.deletedAt != null;
            final int? nextRatingSteps = (updateOverallRating && rating != null)
                ? rating.steps
                : (wasDeleted ? null : existing.ratingSteps);
            await (_db.update(_db.userMediaEntriesTable)..where(
                  ($UserMediaEntriesTableTable t) =>
                      t.localId.equals(existing.localId),
                ))
                .write(
                  UserMediaEntriesTableCompanion(
                    status: Value<String?>(nextStatus),
                    isFavourite: Value<bool>(
                      wasDeleted ? false : existing.isFavourite,
                    ),
                    ratingSteps: Value<int?>(nextRatingSteps),
                    completedAt: Value<int?>(
                      nextStatus == TrackingStatus.completed.storageKey
                          ? (existing.completedAt ?? now)
                          : existing.completedAt,
                    ),
                    deletedAt: const Value<int?>(null),
                    statusClientEditedAt: shouldSetCompleted
                        ? Value<int>(now)
                        : const Value<int>.absent(),
                    ratingClientEditedAt:
                        (updateOverallRating && rating != null)
                        ? Value<int>(now)
                        : const Value<int>.absent(),
                  ),
                );
          }

          final WatchLogRow inserted = await (_db.select(
            _db.watchLogsTable,
          )..where(($WatchLogsTableTable t) => t.id.equals(logId))).getSingle();
          return RowMappers.toWatchLog(inserted);
        });
      },
    );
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
  Future<WatchLog?> deleteViewingLog(String logId) async {
    return _guardStorage<WatchLog?>(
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
          return RowMappers.toWatchLog(existing);
        });
      },
    );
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
