import 'domain_failure.dart';

/// Canonical media type (`'movie'` or `'tv'`).
enum MediaType {
  movie('movie', 'Movie'),
  tv('tv', 'Series');

  const MediaType(this.storageKey, this.displayLabel);

  final String storageKey;
  final String displayLabel;

  static MediaType fromStorageKey(String raw) {
    return switch (raw) {
      'movie' => MediaType.movie,
      'tv' => MediaType.tv,
      _ => throw DomainValidationException(
        'Unsupported media type: $raw',
        field: 'mediaType',
      ),
    };
  }
}

/// Shared media-format & anime filter used consistently across Home, Search,
/// Watchlist, and Personal Library (`M-4`).
///
/// - [movies] matches all feature films (`mediaType == movie`, including anime
///   films such as *Spirited Away*).
/// - [series] matches all episodic series (`mediaType == tv`, including anime
///   series such as *Frieren*).
/// - [anime] matches all anime works (`work.isAnime`, across both films and
///   series).
enum MediaCategoryFilter {
  all('All'),
  movies('Movies'),
  series('Series'),
  anime('Anime');

  const MediaCategoryFilter(this.label);

  final String label;

  bool matches(MediaWork work) {
    return switch (this) {
      MediaCategoryFilter.all => true,
      MediaCategoryFilter.movies => work.mediaType == MediaType.movie,
      MediaCategoryFilter.series => work.mediaType == MediaType.tv,
      MediaCategoryFilter.anime => work.isAnime,
    };
  }
}

/// Canonical film, television series, or anime work cached locally in
/// `media_works` (`DATABASE_DESIGN.md` §3.1).
final class MediaWork {
  const MediaWork({
    required this.id,
    required this.mediaType,
    required this.tmdbId,
    required this.title,
    this.originalTitle,
    this.originalLanguage,
    this.releaseYear,
    this.firstAirDate,
    this.status,
    this.runtimeMinutes,
    this.seasonCount,
    this.episodeCount,
    this.posterPath,
    this.posterThumbhash,
    this.backdropPath,
    this.backdropThumbhash,
    this.genres = const <String>[],
    this.originCountries = const <String>[],
    this.creatorName,
    this.synopsis,
    this.communityRating,
    required this.updatedAtMs,
  });

  final String id;
  final MediaType mediaType;
  final int tmdbId;
  final String title;
  final String? originalTitle;
  final String? originalLanguage;
  final int? releaseYear;
  final String? firstAirDate;
  final String? status;
  final int? runtimeMinutes;
  final int? seasonCount;
  final int? episodeCount;

  /// Bundled asset path (`assets/...`) in local preview fixtures or TMDB path
  /// (`/abc.jpg`) once hydrated from the catalogue gateway.
  final String? posterPath;
  final String? posterThumbhash;
  final String? backdropPath;
  final String? backdropThumbhash;
  final List<String> genres;
  final List<String> originCountries;
  final String? creatorName;
  final String? synopsis;
  final double? communityRating;
  final int updatedAtMs;

  bool get isBundledPoster =>
      posterPath != null && posterPath!.startsWith('assets/');

  bool get isBundledBackdrop =>
      backdropPath != null && backdropPath!.startsWith('assets/');

  bool get isAnime {
    for (final String genre in genres) {
      if (genre.toLowerCase() == 'anime') {
        return true;
      }
    }
    final bool isAnimation = genres.any(
      (String g) => g.toLowerCase() == 'animation',
    );
    return isAnimation &&
        (originalLanguage == 'ja' || originCountries.contains('JP'));
  }

  String get mediumBadgeLabel {
    if (isAnime) {
      return mediaType == MediaType.movie ? 'Anime Film' : 'Anime';
    }
    return mediaType.displayLabel;
  }

  /// Human-readable runtime or season/episode summary (`'2h 46m'`, `'2 Seasons'`).
  String? get formattedDuration {
    if (mediaType == MediaType.movie) {
      final int? minutes = runtimeMinutes;
      if (minutes == null || minutes <= 0) {
        return null;
      }
      final int hours = minutes ~/ 60;
      final int rem = minutes % 60;
      if (hours == 0) {
        return '${rem}m';
      }
      if (rem == 0) {
        return '${hours}h';
      }
      return '${hours}h ${rem.toString().padLeft(2, '0')}m';
    }

    if (seasonCount != null && seasonCount! > 1) {
      return '$seasonCount Seasons';
    }
    if (episodeCount != null && episodeCount! > 0) {
      return '$episodeCount Eps';
    }
    if (runtimeMinutes != null && runtimeMinutes! > 0) {
      return '${runtimeMinutes}m eps';
    }
    return null;
  }

  /// Compact genre + duration summary (`'Sci-Fi • 2h 46m'`).
  String get genreAndDurationSummary {
    final List<String> parts = <String>[
      if (genres.isNotEmpty) genres.first,
      ?formattedDuration,
    ];
    return parts.join(' • ');
  }

  /// Whether this title fits an evening `< 2h` movie or episodic viewing window.
  bool get isUnderTwoHours {
    if (mediaType == MediaType.movie) {
      return runtimeMinutes != null && runtimeMinutes! <= 120;
    }
    return runtimeMinutes == null || runtimeMinutes! <= 65;
  }

  /// Resolves the primary headline respecting `preferOriginalTitles`.
  String primaryTitle({required bool preferOriginalTitles}) {
    final String? trimmedOriginal = originalTitle?.trim();
    if (preferOriginalTitles &&
        trimmedOriginal != null &&
        trimmedOriginal.isNotEmpty) {
      return trimmedOriginal;
    }
    return title;
  }

  /// Returns the secondary title when `originalTitle` differs from `title`.
  String? secondaryTitle({required bool preferOriginalTitles}) {
    final String? trimmedOriginal = originalTitle?.trim();
    if (trimmedOriginal == null ||
        trimmedOriginal.isEmpty ||
        trimmedOriginal.toLowerCase() == title.trim().toLowerCase()) {
      return null;
    }
    return preferOriginalTitles ? title : trimmedOriginal;
  }
}
