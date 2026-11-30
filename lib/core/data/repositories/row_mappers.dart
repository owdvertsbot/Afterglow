import 'dart:convert';

import '../../domain/domain.dart';
import '../database/afterglow_database.dart';

/// Maps Drift SQLite rows cleanly to pure-Dart domain entities.
abstract final class RowMappers {
  static MediaWork toMediaWork(MediaWorkRow row) {
    return MediaWork(
      id: row.id,
      mediaType: MediaType.fromStorageKey(row.mediaType),
      tmdbId: row.tmdbId,
      title: row.title,
      originalTitle: row.originalTitle,
      originalLanguage: row.originalLanguage,
      releaseYear: row.releaseYear,
      firstAirDate: row.firstAirDate,
      status: row.status,
      runtimeMinutes: row.runtimeMinutes,
      seasonCount: row.seasonCount,
      episodeCount: row.episodeCount,
      posterPath: row.posterPath,
      posterThumbhash: row.posterThumbhash,
      backdropPath: row.backdropPath,
      backdropThumbhash: row.backdropThumbhash,
      genres: _decodeStringList(row.genresJson),
      originCountries: _decodeStringList(row.originCountriesJson),
      creatorName: row.creatorName,
      synopsis: row.synopsis,
      communityRating: row.communityRating,
      updatedAtMs: row.updatedAt,
    );
  }

  static UserMediaEntry toUserMediaEntry(UserMediaEntryRow row) {
    return UserMediaEntry(
      localId: row.localId,
      accountUserId: row.accountUserId,
      workId: row.workId,
      status: TrackingStatus.tryFromStorageKey(row.status),
      isStatusAutoFromLog: row.isStatusAutoFromLog,
      statusPriorToAutoLog: TrackingStatus.tryFromStorageKey(
        row.statusPriorToAutoLog,
      ),
      isFavourite: row.isFavourite,
      rating: HalfStarRating.tryFromSteps(row.ratingSteps),
      deletedAtMs: row.deletedAt,
      addedAtMs: row.addedAt,
      completedAtMs: row.completedAt,
      statusClientEditedAtMs: row.statusClientEditedAt,
      favouriteClientEditedAtMs: row.favouriteClientEditedAt,
      ratingClientEditedAtMs: row.ratingClientEditedAt,
    );
  }

  static WatchLog toWatchLog(WatchLogRow row) {
    final WatchDatePrecision precision = WatchDatePrecision.fromStorageKey(
      row.datePrecision,
    );
    final FlexibleWatchDate watchDate = FlexibleWatchDate.validated(
      precision: precision,
      year: row.watchedYear,
      month: row.watchedMonth,
      day: row.watchedDay,
    );
    return WatchLog(
      id: row.id,
      accountUserId: row.accountUserId,
      workId: row.workId,
      episodeId: row.episodeId,
      watchDate: watchDate,
      isRewatchOverride: row.isRewatchOverride,
      ratingAtLog: HalfStarRating.tryFromSteps(row.ratingStepsAtLog),
      deletedAtMs: row.deletedAt,
      createdAtMs: row.createdAt,
      clientEditedAtMs: row.clientEditedAt,
    );
  }

  static UserPreferences toUserPreferences(UserPreferencesRow? row) {
    if (row == null) {
      return const UserPreferences();
    }
    return UserPreferences(
      themePreference: AppThemePreference.fromStorageKey(row.themeMode),
      preferOriginalTitles: row.preferOriginalTitles,
      hideUnwatchedEpisodeSpoilers: row.hideUnwatchedEpisodeSpoilers,
      preferredMetadataLocale: row.preferredMetadataLocale,
      clientEditedAtMs: row.clientEditedAt,
    );
  }

  static List<String> _decodeStringList(String rawJson) {
    try {
      final Object? decoded = jsonDecode(rawJson);
      if (decoded is List<Object?>) {
        return decoded.whereType<String>().toList(growable: false);
      }
    } catch (_) {
      // Fallback to empty list if stored JSON array is malformed.
    }
    return const <String>[];
  }
}
