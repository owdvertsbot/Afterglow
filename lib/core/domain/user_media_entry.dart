import 'domain_failure.dart';
import 'half_star_rating.dart';

/// Personal library tracking status (`DATABASE_DESIGN.md` §3.2.2).
enum TrackingStatus {
  watchlist('watchlist', 'Watchlist'),
  watching('watching', 'Watching'),
  completed('completed', 'Completed'),
  paused('paused', 'Paused'),
  dropped('dropped', 'Dropped');

  const TrackingStatus(this.storageKey, this.displayLabel);

  final String storageKey;
  final String displayLabel;

  static TrackingStatus fromStorageKey(String raw) {
    for (final TrackingStatus status in values) {
      if (status.storageKey == raw) {
        return status;
      }
    }
    throw DomainValidationException(
      'Unsupported tracking status: $raw',
      field: 'status',
    );
  }

  static TrackingStatus? tryFromStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) {
      return null;
    }
    return fromStorageKey(raw);
  }
}

/// User-owned tracking entry for a [MediaWork] (`user_media_entries`).
///
/// Kept intentionally separate from [WatchLog]s so a title's current collection
/// status (`Watchlist`, `Watching`, `Completed`, `Paused`, `Dropped`), favourite
/// flag, and overall personal rating never conflict with its individual viewing
/// history entries.
final class UserMediaEntry {
  const UserMediaEntry({
    this.localId,
    this.accountUserId,
    required this.workId,
    this.status,
    this.isStatusAutoFromLog = false,
    this.statusPriorToAutoLog,
    this.isFavourite = false,
    this.rating,
    this.deletedAtMs,
    required this.addedAtMs,
    this.completedAtMs,
    required this.statusClientEditedAtMs,
    required this.favouriteClientEditedAtMs,
    required this.ratingClientEditedAtMs,
  });

  final int? localId;

  /// Strictly `null` for device-local data; 36-char account UUID only when
  /// cloud sync is linked in Milestone 6.
  final String? accountUserId;
  final String workId;
  final TrackingStatus? status;

  /// `true` when [status] was automatically assigned by logging a viewing
  /// rather than explicitly chosen by the user (`M-3`).
  final bool isStatusAutoFromLog;

  /// Optional prior status (e.g. [TrackingStatus.watchlist]) recorded before
  /// [logViewing] auto-transitioned [status], restored if the sole viewing log
  /// is deleted.
  final TrackingStatus? statusPriorToAutoLog;
  final bool isFavourite;
  final HalfStarRating? rating;
  final int? deletedAtMs;
  final int addedAtMs;
  final int? completedAtMs;
  final int statusClientEditedAtMs;
  final int favouriteClientEditedAtMs;
  final int ratingClientEditedAtMs;

  bool get isDeleted => deletedAtMs != null;

  bool get isOnWatchlist => !isDeleted && status == TrackingStatus.watchlist;

  bool get isActiveInCollection =>
      !isDeleted && (status != null || isFavourite || rating != null);

  /// Most recent user edit across status, favourite, or rating.
  int get latestEditMs {
    int maxVal = addedAtMs;
    if (statusClientEditedAtMs > maxVal) maxVal = statusClientEditedAtMs;
    if (favouriteClientEditedAtMs > maxVal) maxVal = favouriteClientEditedAtMs;
    if (ratingClientEditedAtMs > maxVal) maxVal = ratingClientEditedAtMs;
    return maxVal;
  }
}
