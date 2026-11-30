import 'flexible_watch_date.dart';
import 'half_star_rating.dart';

/// Individual viewing record (`watch_logs`, `DATABASE_DESIGN.md` §3.2.3).
///
/// Multiple [WatchLog] rows per [workId] represent rewatches over time with
/// non-fabricated historical dates (`Exact Day`, `Month & Year`, `Year Only`,
/// or `Watched in Past`).
final class WatchLog {
  const WatchLog({
    required this.id,
    this.accountUserId,
    required this.workId,
    this.episodeId,
    required this.watchDate,
    this.isRewatchOverride,
    this.ratingAtLog,
    this.deletedAtMs,
    required this.createdAtMs,
    required this.clientEditedAtMs,
  });

  /// 36-char RFC 9562 `UUIDv7` primary key.
  final String id;

  /// `null` for device-local logs; 36-char UUID when synced in Milestone 6.
  final String? accountUserId;
  final String workId;
  final String? episodeId;
  final FlexibleWatchDate watchDate;

  /// Optional explicit override (`true` when logging a first entry in Afterglow
  /// for a title the viewer already saw earlier in life; `false` when forced
  /// first-watch; `null` for automatic chronological derivation).
  final bool? isRewatchOverride;
  final HalfStarRating? ratingAtLog;
  final int? deletedAtMs;
  final int createdAtMs;
  final int clientEditedAtMs;

  bool get isDeleted => deletedAtMs != null;
}

/// A [WatchLog] enriched with its derived viewing ordinal (`1, 2, 3...`) and
/// computed [isRewatch] flag across all active logs for the same work.
final class ResolvedWatchLog {
  const ResolvedWatchLog({
    required this.log,
    required this.viewingNumber,
    required this.isRewatch,
  });

  final WatchLog log;

  /// 1-indexed chronological viewing ordinal among active logs for this title.
  final int viewingNumber;

  /// `true` when this viewing is a rewatch (derived chronologically from
  /// earlier logs or via [WatchLog.isRewatchOverride]).
  final bool isRewatch;
}

/// Pure-Dart domain policy deriving chronological order, rewatch flags, and
/// viewing counts deterministically without mutable counter columns.
abstract final class WatchHistoryPolicy {
  /// Resolves active logs for a single `workId`, returning them **newest-first**
  /// for timeline display while numbering `viewingNumber` chronologically from
  /// oldest (`#1`) to newest (`#N`).
  static List<ResolvedWatchLog> resolveForWork(Iterable<WatchLog> rawLogs) {
    final List<WatchLog> active = rawLogs
        .where((WatchLog log) => !log.isDeleted)
        .toList();
    if (active.isEmpty) {
      return const <ResolvedWatchLog>[];
    }

    // Sort oldest -> newest so viewing #1 is the earliest watch.
    active.sort(_compareOldestFirst);

    bool seenPriorWatch = false;
    final List<ResolvedWatchLog> chronological = <ResolvedWatchLog>[];
    for (int index = 0; index < active.length; index++) {
      final WatchLog current = active[index];
      final bool computedRewatch = switch (current.isRewatchOverride) {
        final bool explicit => explicit,
        null => seenPriorWatch || index > 0,
      };
      chronological.add(
        ResolvedWatchLog(
          log: current,
          viewingNumber: index + 1,
          isRewatch: computedRewatch,
        ),
      );
      seenPriorWatch = true;
    }

    return chronological.reversed.toList(growable: false);
  }

  /// Orders resolved logs across multiple titles newest-first for a unified
  /// viewing history diary:
  /// - Dated logs sort newest calendar date first.
  /// - Undated `unknownPast` logs appear after dated logs, ordered by their
  ///   most recent `createdAtMs`.
  static int compareNewestFirst(ResolvedWatchLog a, ResolvedWatchLog b) {
    final bool aUnknown =
        a.log.watchDate.precision == WatchDatePrecision.unknownPast;
    final bool bUnknown =
        b.log.watchDate.precision == WatchDatePrecision.unknownPast;
    if (aUnknown != bUnknown) {
      return aUnknown ? 1 : -1;
    }
    if (!aUnknown) {
      final int dateCmp = b.log.watchDate.compareChronologicallyTo(
        a.log.watchDate,
      );
      if (dateCmp != 0) {
        return dateCmp;
      }
    }
    final int createdCmp = b.log.createdAtMs.compareTo(a.log.createdAtMs);
    if (createdCmp != 0) {
      return createdCmp;
    }
    return b.log.id.compareTo(a.log.id);
  }

  static int _compareOldestFirst(WatchLog a, WatchLog b) {
    final int dateCmp = a.watchDate.compareChronologicallyTo(b.watchDate);
    if (dateCmp != 0) {
      return dateCmp;
    }
    final int createdCmp = a.createdAtMs.compareTo(b.createdAtMs);
    if (createdCmp != 0) {
      return createdCmp;
    }
    return a.id.compareTo(b.id);
  }
}
