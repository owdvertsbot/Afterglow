// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'afterglow_database.dart';

// ignore_for_file: type=lint
class $MediaWorksTableTable extends MediaWorksTable
    with TableInfo<$MediaWorksTableTable, MediaWorkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MediaWorksTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mediaTypeMeta = const VerificationMeta(
    'mediaType',
  );
  @override
  late final GeneratedColumn<String> mediaType = GeneratedColumn<String>(
    'media_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tmdbIdMeta = const VerificationMeta('tmdbId');
  @override
  late final GeneratedColumn<int> tmdbId = GeneratedColumn<int>(
    'tmdb_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalTitleMeta = const VerificationMeta(
    'originalTitle',
  );
  @override
  late final GeneratedColumn<String> originalTitle = GeneratedColumn<String>(
    'original_title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _originalLanguageMeta = const VerificationMeta(
    'originalLanguage',
  );
  @override
  late final GeneratedColumn<String> originalLanguage = GeneratedColumn<String>(
    'original_language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _releaseYearMeta = const VerificationMeta(
    'releaseYear',
  );
  @override
  late final GeneratedColumn<int> releaseYear = GeneratedColumn<int>(
    'release_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstAirDateMeta = const VerificationMeta(
    'firstAirDate',
  );
  @override
  late final GeneratedColumn<String> firstAirDate = GeneratedColumn<String>(
    'first_air_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _runtimeMinutesMeta = const VerificationMeta(
    'runtimeMinutes',
  );
  @override
  late final GeneratedColumn<int> runtimeMinutes = GeneratedColumn<int>(
    'runtime_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seasonCountMeta = const VerificationMeta(
    'seasonCount',
  );
  @override
  late final GeneratedColumn<int> seasonCount = GeneratedColumn<int>(
    'season_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _episodeCountMeta = const VerificationMeta(
    'episodeCount',
  );
  @override
  late final GeneratedColumn<int> episodeCount = GeneratedColumn<int>(
    'episode_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posterPathMeta = const VerificationMeta(
    'posterPath',
  );
  @override
  late final GeneratedColumn<String> posterPath = GeneratedColumn<String>(
    'poster_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _posterThumbhashMeta = const VerificationMeta(
    'posterThumbhash',
  );
  @override
  late final GeneratedColumn<String> posterThumbhash = GeneratedColumn<String>(
    'poster_thumbhash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backdropPathMeta = const VerificationMeta(
    'backdropPath',
  );
  @override
  late final GeneratedColumn<String> backdropPath = GeneratedColumn<String>(
    'backdrop_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _backdropThumbhashMeta = const VerificationMeta(
    'backdropThumbhash',
  );
  @override
  late final GeneratedColumn<String> backdropThumbhash =
      GeneratedColumn<String>(
        'backdrop_thumbhash',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _genresJsonMeta = const VerificationMeta(
    'genresJson',
  );
  @override
  late final GeneratedColumn<String> genresJson = GeneratedColumn<String>(
    'genres_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('[]'),
  );
  static const VerificationMeta _originCountriesJsonMeta =
      const VerificationMeta('originCountriesJson');
  @override
  late final GeneratedColumn<String> originCountriesJson =
      GeneratedColumn<String>(
        'origin_countries_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('[]'),
      );
  static const VerificationMeta _creatorNameMeta = const VerificationMeta(
    'creatorName',
  );
  @override
  late final GeneratedColumn<String> creatorName = GeneratedColumn<String>(
    'creator_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _synopsisMeta = const VerificationMeta(
    'synopsis',
  );
  @override
  late final GeneratedColumn<String> synopsis = GeneratedColumn<String>(
    'synopsis',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _communityRatingMeta = const VerificationMeta(
    'communityRating',
  );
  @override
  late final GeneratedColumn<double> communityRating = GeneratedColumn<double>(
    'community_rating',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mediaType,
    tmdbId,
    title,
    originalTitle,
    originalLanguage,
    releaseYear,
    firstAirDate,
    status,
    runtimeMinutes,
    seasonCount,
    episodeCount,
    posterPath,
    posterThumbhash,
    backdropPath,
    backdropThumbhash,
    genresJson,
    originCountriesJson,
    creatorName,
    synopsis,
    communityRating,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'media_works';
  @override
  VerificationContext validateIntegrity(
    Insertable<MediaWorkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('media_type')) {
      context.handle(
        _mediaTypeMeta,
        mediaType.isAcceptableOrUnknown(data['media_type']!, _mediaTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mediaTypeMeta);
    }
    if (data.containsKey('tmdb_id')) {
      context.handle(
        _tmdbIdMeta,
        tmdbId.isAcceptableOrUnknown(data['tmdb_id']!, _tmdbIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tmdbIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('original_title')) {
      context.handle(
        _originalTitleMeta,
        originalTitle.isAcceptableOrUnknown(
          data['original_title']!,
          _originalTitleMeta,
        ),
      );
    }
    if (data.containsKey('original_language')) {
      context.handle(
        _originalLanguageMeta,
        originalLanguage.isAcceptableOrUnknown(
          data['original_language']!,
          _originalLanguageMeta,
        ),
      );
    }
    if (data.containsKey('release_year')) {
      context.handle(
        _releaseYearMeta,
        releaseYear.isAcceptableOrUnknown(
          data['release_year']!,
          _releaseYearMeta,
        ),
      );
    }
    if (data.containsKey('first_air_date')) {
      context.handle(
        _firstAirDateMeta,
        firstAirDate.isAcceptableOrUnknown(
          data['first_air_date']!,
          _firstAirDateMeta,
        ),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('runtime_minutes')) {
      context.handle(
        _runtimeMinutesMeta,
        runtimeMinutes.isAcceptableOrUnknown(
          data['runtime_minutes']!,
          _runtimeMinutesMeta,
        ),
      );
    }
    if (data.containsKey('season_count')) {
      context.handle(
        _seasonCountMeta,
        seasonCount.isAcceptableOrUnknown(
          data['season_count']!,
          _seasonCountMeta,
        ),
      );
    }
    if (data.containsKey('episode_count')) {
      context.handle(
        _episodeCountMeta,
        episodeCount.isAcceptableOrUnknown(
          data['episode_count']!,
          _episodeCountMeta,
        ),
      );
    }
    if (data.containsKey('poster_path')) {
      context.handle(
        _posterPathMeta,
        posterPath.isAcceptableOrUnknown(data['poster_path']!, _posterPathMeta),
      );
    }
    if (data.containsKey('poster_thumbhash')) {
      context.handle(
        _posterThumbhashMeta,
        posterThumbhash.isAcceptableOrUnknown(
          data['poster_thumbhash']!,
          _posterThumbhashMeta,
        ),
      );
    }
    if (data.containsKey('backdrop_path')) {
      context.handle(
        _backdropPathMeta,
        backdropPath.isAcceptableOrUnknown(
          data['backdrop_path']!,
          _backdropPathMeta,
        ),
      );
    }
    if (data.containsKey('backdrop_thumbhash')) {
      context.handle(
        _backdropThumbhashMeta,
        backdropThumbhash.isAcceptableOrUnknown(
          data['backdrop_thumbhash']!,
          _backdropThumbhashMeta,
        ),
      );
    }
    if (data.containsKey('genres_json')) {
      context.handle(
        _genresJsonMeta,
        genresJson.isAcceptableOrUnknown(data['genres_json']!, _genresJsonMeta),
      );
    }
    if (data.containsKey('origin_countries_json')) {
      context.handle(
        _originCountriesJsonMeta,
        originCountriesJson.isAcceptableOrUnknown(
          data['origin_countries_json']!,
          _originCountriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('creator_name')) {
      context.handle(
        _creatorNameMeta,
        creatorName.isAcceptableOrUnknown(
          data['creator_name']!,
          _creatorNameMeta,
        ),
      );
    }
    if (data.containsKey('synopsis')) {
      context.handle(
        _synopsisMeta,
        synopsis.isAcceptableOrUnknown(data['synopsis']!, _synopsisMeta),
      );
    }
    if (data.containsKey('community_rating')) {
      context.handle(
        _communityRatingMeta,
        communityRating.isAcceptableOrUnknown(
          data['community_rating']!,
          _communityRatingMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {mediaType, tmdbId},
  ];
  @override
  MediaWorkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MediaWorkRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mediaType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}media_type'],
      )!,
      tmdbId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tmdb_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      originalTitle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_title'],
      ),
      originalLanguage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_language'],
      ),
      releaseYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}release_year'],
      ),
      firstAirDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}first_air_date'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      runtimeMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}runtime_minutes'],
      ),
      seasonCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}season_count'],
      ),
      episodeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}episode_count'],
      ),
      posterPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_path'],
      ),
      posterThumbhash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}poster_thumbhash'],
      ),
      backdropPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backdrop_path'],
      ),
      backdropThumbhash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}backdrop_thumbhash'],
      ),
      genresJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}genres_json'],
      )!,
      originCountriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origin_countries_json'],
      )!,
      creatorName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creator_name'],
      ),
      synopsis: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}synopsis'],
      ),
      communityRating: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}community_rating'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MediaWorksTableTable createAlias(String alias) {
    return $MediaWorksTableTable(attachedDatabase, alias);
  }
}

class MediaWorkRow extends DataClass implements Insertable<MediaWorkRow> {
  final String id;
  final String mediaType;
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
  final String? posterPath;
  final String? posterThumbhash;
  final String? backdropPath;
  final String? backdropThumbhash;
  final String genresJson;
  final String originCountriesJson;
  final String? creatorName;
  final String? synopsis;
  final double? communityRating;
  final int updatedAt;
  const MediaWorkRow({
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
    required this.genresJson,
    required this.originCountriesJson,
    this.creatorName,
    this.synopsis,
    this.communityRating,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['media_type'] = Variable<String>(mediaType);
    map['tmdb_id'] = Variable<int>(tmdbId);
    map['title'] = Variable<String>(title);
    if (!nullToAbsent || originalTitle != null) {
      map['original_title'] = Variable<String>(originalTitle);
    }
    if (!nullToAbsent || originalLanguage != null) {
      map['original_language'] = Variable<String>(originalLanguage);
    }
    if (!nullToAbsent || releaseYear != null) {
      map['release_year'] = Variable<int>(releaseYear);
    }
    if (!nullToAbsent || firstAirDate != null) {
      map['first_air_date'] = Variable<String>(firstAirDate);
    }
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    if (!nullToAbsent || runtimeMinutes != null) {
      map['runtime_minutes'] = Variable<int>(runtimeMinutes);
    }
    if (!nullToAbsent || seasonCount != null) {
      map['season_count'] = Variable<int>(seasonCount);
    }
    if (!nullToAbsent || episodeCount != null) {
      map['episode_count'] = Variable<int>(episodeCount);
    }
    if (!nullToAbsent || posterPath != null) {
      map['poster_path'] = Variable<String>(posterPath);
    }
    if (!nullToAbsent || posterThumbhash != null) {
      map['poster_thumbhash'] = Variable<String>(posterThumbhash);
    }
    if (!nullToAbsent || backdropPath != null) {
      map['backdrop_path'] = Variable<String>(backdropPath);
    }
    if (!nullToAbsent || backdropThumbhash != null) {
      map['backdrop_thumbhash'] = Variable<String>(backdropThumbhash);
    }
    map['genres_json'] = Variable<String>(genresJson);
    map['origin_countries_json'] = Variable<String>(originCountriesJson);
    if (!nullToAbsent || creatorName != null) {
      map['creator_name'] = Variable<String>(creatorName);
    }
    if (!nullToAbsent || synopsis != null) {
      map['synopsis'] = Variable<String>(synopsis);
    }
    if (!nullToAbsent || communityRating != null) {
      map['community_rating'] = Variable<double>(communityRating);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  MediaWorksTableCompanion toCompanion(bool nullToAbsent) {
    return MediaWorksTableCompanion(
      id: Value(id),
      mediaType: Value(mediaType),
      tmdbId: Value(tmdbId),
      title: Value(title),
      originalTitle: originalTitle == null && nullToAbsent
          ? const Value.absent()
          : Value(originalTitle),
      originalLanguage: originalLanguage == null && nullToAbsent
          ? const Value.absent()
          : Value(originalLanguage),
      releaseYear: releaseYear == null && nullToAbsent
          ? const Value.absent()
          : Value(releaseYear),
      firstAirDate: firstAirDate == null && nullToAbsent
          ? const Value.absent()
          : Value(firstAirDate),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      runtimeMinutes: runtimeMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(runtimeMinutes),
      seasonCount: seasonCount == null && nullToAbsent
          ? const Value.absent()
          : Value(seasonCount),
      episodeCount: episodeCount == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeCount),
      posterPath: posterPath == null && nullToAbsent
          ? const Value.absent()
          : Value(posterPath),
      posterThumbhash: posterThumbhash == null && nullToAbsent
          ? const Value.absent()
          : Value(posterThumbhash),
      backdropPath: backdropPath == null && nullToAbsent
          ? const Value.absent()
          : Value(backdropPath),
      backdropThumbhash: backdropThumbhash == null && nullToAbsent
          ? const Value.absent()
          : Value(backdropThumbhash),
      genresJson: Value(genresJson),
      originCountriesJson: Value(originCountriesJson),
      creatorName: creatorName == null && nullToAbsent
          ? const Value.absent()
          : Value(creatorName),
      synopsis: synopsis == null && nullToAbsent
          ? const Value.absent()
          : Value(synopsis),
      communityRating: communityRating == null && nullToAbsent
          ? const Value.absent()
          : Value(communityRating),
      updatedAt: Value(updatedAt),
    );
  }

  factory MediaWorkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MediaWorkRow(
      id: serializer.fromJson<String>(json['id']),
      mediaType: serializer.fromJson<String>(json['mediaType']),
      tmdbId: serializer.fromJson<int>(json['tmdbId']),
      title: serializer.fromJson<String>(json['title']),
      originalTitle: serializer.fromJson<String?>(json['originalTitle']),
      originalLanguage: serializer.fromJson<String?>(json['originalLanguage']),
      releaseYear: serializer.fromJson<int?>(json['releaseYear']),
      firstAirDate: serializer.fromJson<String?>(json['firstAirDate']),
      status: serializer.fromJson<String?>(json['status']),
      runtimeMinutes: serializer.fromJson<int?>(json['runtimeMinutes']),
      seasonCount: serializer.fromJson<int?>(json['seasonCount']),
      episodeCount: serializer.fromJson<int?>(json['episodeCount']),
      posterPath: serializer.fromJson<String?>(json['posterPath']),
      posterThumbhash: serializer.fromJson<String?>(json['posterThumbhash']),
      backdropPath: serializer.fromJson<String?>(json['backdropPath']),
      backdropThumbhash: serializer.fromJson<String?>(
        json['backdropThumbhash'],
      ),
      genresJson: serializer.fromJson<String>(json['genresJson']),
      originCountriesJson: serializer.fromJson<String>(
        json['originCountriesJson'],
      ),
      creatorName: serializer.fromJson<String?>(json['creatorName']),
      synopsis: serializer.fromJson<String?>(json['synopsis']),
      communityRating: serializer.fromJson<double?>(json['communityRating']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mediaType': serializer.toJson<String>(mediaType),
      'tmdbId': serializer.toJson<int>(tmdbId),
      'title': serializer.toJson<String>(title),
      'originalTitle': serializer.toJson<String?>(originalTitle),
      'originalLanguage': serializer.toJson<String?>(originalLanguage),
      'releaseYear': serializer.toJson<int?>(releaseYear),
      'firstAirDate': serializer.toJson<String?>(firstAirDate),
      'status': serializer.toJson<String?>(status),
      'runtimeMinutes': serializer.toJson<int?>(runtimeMinutes),
      'seasonCount': serializer.toJson<int?>(seasonCount),
      'episodeCount': serializer.toJson<int?>(episodeCount),
      'posterPath': serializer.toJson<String?>(posterPath),
      'posterThumbhash': serializer.toJson<String?>(posterThumbhash),
      'backdropPath': serializer.toJson<String?>(backdropPath),
      'backdropThumbhash': serializer.toJson<String?>(backdropThumbhash),
      'genresJson': serializer.toJson<String>(genresJson),
      'originCountriesJson': serializer.toJson<String>(originCountriesJson),
      'creatorName': serializer.toJson<String?>(creatorName),
      'synopsis': serializer.toJson<String?>(synopsis),
      'communityRating': serializer.toJson<double?>(communityRating),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  MediaWorkRow copyWith({
    String? id,
    String? mediaType,
    int? tmdbId,
    String? title,
    Value<String?> originalTitle = const Value.absent(),
    Value<String?> originalLanguage = const Value.absent(),
    Value<int?> releaseYear = const Value.absent(),
    Value<String?> firstAirDate = const Value.absent(),
    Value<String?> status = const Value.absent(),
    Value<int?> runtimeMinutes = const Value.absent(),
    Value<int?> seasonCount = const Value.absent(),
    Value<int?> episodeCount = const Value.absent(),
    Value<String?> posterPath = const Value.absent(),
    Value<String?> posterThumbhash = const Value.absent(),
    Value<String?> backdropPath = const Value.absent(),
    Value<String?> backdropThumbhash = const Value.absent(),
    String? genresJson,
    String? originCountriesJson,
    Value<String?> creatorName = const Value.absent(),
    Value<String?> synopsis = const Value.absent(),
    Value<double?> communityRating = const Value.absent(),
    int? updatedAt,
  }) => MediaWorkRow(
    id: id ?? this.id,
    mediaType: mediaType ?? this.mediaType,
    tmdbId: tmdbId ?? this.tmdbId,
    title: title ?? this.title,
    originalTitle: originalTitle.present
        ? originalTitle.value
        : this.originalTitle,
    originalLanguage: originalLanguage.present
        ? originalLanguage.value
        : this.originalLanguage,
    releaseYear: releaseYear.present ? releaseYear.value : this.releaseYear,
    firstAirDate: firstAirDate.present ? firstAirDate.value : this.firstAirDate,
    status: status.present ? status.value : this.status,
    runtimeMinutes: runtimeMinutes.present
        ? runtimeMinutes.value
        : this.runtimeMinutes,
    seasonCount: seasonCount.present ? seasonCount.value : this.seasonCount,
    episodeCount: episodeCount.present ? episodeCount.value : this.episodeCount,
    posterPath: posterPath.present ? posterPath.value : this.posterPath,
    posterThumbhash: posterThumbhash.present
        ? posterThumbhash.value
        : this.posterThumbhash,
    backdropPath: backdropPath.present ? backdropPath.value : this.backdropPath,
    backdropThumbhash: backdropThumbhash.present
        ? backdropThumbhash.value
        : this.backdropThumbhash,
    genresJson: genresJson ?? this.genresJson,
    originCountriesJson: originCountriesJson ?? this.originCountriesJson,
    creatorName: creatorName.present ? creatorName.value : this.creatorName,
    synopsis: synopsis.present ? synopsis.value : this.synopsis,
    communityRating: communityRating.present
        ? communityRating.value
        : this.communityRating,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MediaWorkRow copyWithCompanion(MediaWorksTableCompanion data) {
    return MediaWorkRow(
      id: data.id.present ? data.id.value : this.id,
      mediaType: data.mediaType.present ? data.mediaType.value : this.mediaType,
      tmdbId: data.tmdbId.present ? data.tmdbId.value : this.tmdbId,
      title: data.title.present ? data.title.value : this.title,
      originalTitle: data.originalTitle.present
          ? data.originalTitle.value
          : this.originalTitle,
      originalLanguage: data.originalLanguage.present
          ? data.originalLanguage.value
          : this.originalLanguage,
      releaseYear: data.releaseYear.present
          ? data.releaseYear.value
          : this.releaseYear,
      firstAirDate: data.firstAirDate.present
          ? data.firstAirDate.value
          : this.firstAirDate,
      status: data.status.present ? data.status.value : this.status,
      runtimeMinutes: data.runtimeMinutes.present
          ? data.runtimeMinutes.value
          : this.runtimeMinutes,
      seasonCount: data.seasonCount.present
          ? data.seasonCount.value
          : this.seasonCount,
      episodeCount: data.episodeCount.present
          ? data.episodeCount.value
          : this.episodeCount,
      posterPath: data.posterPath.present
          ? data.posterPath.value
          : this.posterPath,
      posterThumbhash: data.posterThumbhash.present
          ? data.posterThumbhash.value
          : this.posterThumbhash,
      backdropPath: data.backdropPath.present
          ? data.backdropPath.value
          : this.backdropPath,
      backdropThumbhash: data.backdropThumbhash.present
          ? data.backdropThumbhash.value
          : this.backdropThumbhash,
      genresJson: data.genresJson.present
          ? data.genresJson.value
          : this.genresJson,
      originCountriesJson: data.originCountriesJson.present
          ? data.originCountriesJson.value
          : this.originCountriesJson,
      creatorName: data.creatorName.present
          ? data.creatorName.value
          : this.creatorName,
      synopsis: data.synopsis.present ? data.synopsis.value : this.synopsis,
      communityRating: data.communityRating.present
          ? data.communityRating.value
          : this.communityRating,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MediaWorkRow(')
          ..write('id: $id, ')
          ..write('mediaType: $mediaType, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('title: $title, ')
          ..write('originalTitle: $originalTitle, ')
          ..write('originalLanguage: $originalLanguage, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('firstAirDate: $firstAirDate, ')
          ..write('status: $status, ')
          ..write('runtimeMinutes: $runtimeMinutes, ')
          ..write('seasonCount: $seasonCount, ')
          ..write('episodeCount: $episodeCount, ')
          ..write('posterPath: $posterPath, ')
          ..write('posterThumbhash: $posterThumbhash, ')
          ..write('backdropPath: $backdropPath, ')
          ..write('backdropThumbhash: $backdropThumbhash, ')
          ..write('genresJson: $genresJson, ')
          ..write('originCountriesJson: $originCountriesJson, ')
          ..write('creatorName: $creatorName, ')
          ..write('synopsis: $synopsis, ')
          ..write('communityRating: $communityRating, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    mediaType,
    tmdbId,
    title,
    originalTitle,
    originalLanguage,
    releaseYear,
    firstAirDate,
    status,
    runtimeMinutes,
    seasonCount,
    episodeCount,
    posterPath,
    posterThumbhash,
    backdropPath,
    backdropThumbhash,
    genresJson,
    originCountriesJson,
    creatorName,
    synopsis,
    communityRating,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MediaWorkRow &&
          other.id == this.id &&
          other.mediaType == this.mediaType &&
          other.tmdbId == this.tmdbId &&
          other.title == this.title &&
          other.originalTitle == this.originalTitle &&
          other.originalLanguage == this.originalLanguage &&
          other.releaseYear == this.releaseYear &&
          other.firstAirDate == this.firstAirDate &&
          other.status == this.status &&
          other.runtimeMinutes == this.runtimeMinutes &&
          other.seasonCount == this.seasonCount &&
          other.episodeCount == this.episodeCount &&
          other.posterPath == this.posterPath &&
          other.posterThumbhash == this.posterThumbhash &&
          other.backdropPath == this.backdropPath &&
          other.backdropThumbhash == this.backdropThumbhash &&
          other.genresJson == this.genresJson &&
          other.originCountriesJson == this.originCountriesJson &&
          other.creatorName == this.creatorName &&
          other.synopsis == this.synopsis &&
          other.communityRating == this.communityRating &&
          other.updatedAt == this.updatedAt);
}

class MediaWorksTableCompanion extends UpdateCompanion<MediaWorkRow> {
  final Value<String> id;
  final Value<String> mediaType;
  final Value<int> tmdbId;
  final Value<String> title;
  final Value<String?> originalTitle;
  final Value<String?> originalLanguage;
  final Value<int?> releaseYear;
  final Value<String?> firstAirDate;
  final Value<String?> status;
  final Value<int?> runtimeMinutes;
  final Value<int?> seasonCount;
  final Value<int?> episodeCount;
  final Value<String?> posterPath;
  final Value<String?> posterThumbhash;
  final Value<String?> backdropPath;
  final Value<String?> backdropThumbhash;
  final Value<String> genresJson;
  final Value<String> originCountriesJson;
  final Value<String?> creatorName;
  final Value<String?> synopsis;
  final Value<double?> communityRating;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const MediaWorksTableCompanion({
    this.id = const Value.absent(),
    this.mediaType = const Value.absent(),
    this.tmdbId = const Value.absent(),
    this.title = const Value.absent(),
    this.originalTitle = const Value.absent(),
    this.originalLanguage = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.firstAirDate = const Value.absent(),
    this.status = const Value.absent(),
    this.runtimeMinutes = const Value.absent(),
    this.seasonCount = const Value.absent(),
    this.episodeCount = const Value.absent(),
    this.posterPath = const Value.absent(),
    this.posterThumbhash = const Value.absent(),
    this.backdropPath = const Value.absent(),
    this.backdropThumbhash = const Value.absent(),
    this.genresJson = const Value.absent(),
    this.originCountriesJson = const Value.absent(),
    this.creatorName = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.communityRating = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MediaWorksTableCompanion.insert({
    required String id,
    required String mediaType,
    required int tmdbId,
    required String title,
    this.originalTitle = const Value.absent(),
    this.originalLanguage = const Value.absent(),
    this.releaseYear = const Value.absent(),
    this.firstAirDate = const Value.absent(),
    this.status = const Value.absent(),
    this.runtimeMinutes = const Value.absent(),
    this.seasonCount = const Value.absent(),
    this.episodeCount = const Value.absent(),
    this.posterPath = const Value.absent(),
    this.posterThumbhash = const Value.absent(),
    this.backdropPath = const Value.absent(),
    this.backdropThumbhash = const Value.absent(),
    this.genresJson = const Value.absent(),
    this.originCountriesJson = const Value.absent(),
    this.creatorName = const Value.absent(),
    this.synopsis = const Value.absent(),
    this.communityRating = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mediaType = Value(mediaType),
       tmdbId = Value(tmdbId),
       title = Value(title),
       updatedAt = Value(updatedAt);
  static Insertable<MediaWorkRow> custom({
    Expression<String>? id,
    Expression<String>? mediaType,
    Expression<int>? tmdbId,
    Expression<String>? title,
    Expression<String>? originalTitle,
    Expression<String>? originalLanguage,
    Expression<int>? releaseYear,
    Expression<String>? firstAirDate,
    Expression<String>? status,
    Expression<int>? runtimeMinutes,
    Expression<int>? seasonCount,
    Expression<int>? episodeCount,
    Expression<String>? posterPath,
    Expression<String>? posterThumbhash,
    Expression<String>? backdropPath,
    Expression<String>? backdropThumbhash,
    Expression<String>? genresJson,
    Expression<String>? originCountriesJson,
    Expression<String>? creatorName,
    Expression<String>? synopsis,
    Expression<double>? communityRating,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mediaType != null) 'media_type': mediaType,
      if (tmdbId != null) 'tmdb_id': tmdbId,
      if (title != null) 'title': title,
      if (originalTitle != null) 'original_title': originalTitle,
      if (originalLanguage != null) 'original_language': originalLanguage,
      if (releaseYear != null) 'release_year': releaseYear,
      if (firstAirDate != null) 'first_air_date': firstAirDate,
      if (status != null) 'status': status,
      if (runtimeMinutes != null) 'runtime_minutes': runtimeMinutes,
      if (seasonCount != null) 'season_count': seasonCount,
      if (episodeCount != null) 'episode_count': episodeCount,
      if (posterPath != null) 'poster_path': posterPath,
      if (posterThumbhash != null) 'poster_thumbhash': posterThumbhash,
      if (backdropPath != null) 'backdrop_path': backdropPath,
      if (backdropThumbhash != null) 'backdrop_thumbhash': backdropThumbhash,
      if (genresJson != null) 'genres_json': genresJson,
      if (originCountriesJson != null)
        'origin_countries_json': originCountriesJson,
      if (creatorName != null) 'creator_name': creatorName,
      if (synopsis != null) 'synopsis': synopsis,
      if (communityRating != null) 'community_rating': communityRating,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MediaWorksTableCompanion copyWith({
    Value<String>? id,
    Value<String>? mediaType,
    Value<int>? tmdbId,
    Value<String>? title,
    Value<String?>? originalTitle,
    Value<String?>? originalLanguage,
    Value<int?>? releaseYear,
    Value<String?>? firstAirDate,
    Value<String?>? status,
    Value<int?>? runtimeMinutes,
    Value<int?>? seasonCount,
    Value<int?>? episodeCount,
    Value<String?>? posterPath,
    Value<String?>? posterThumbhash,
    Value<String?>? backdropPath,
    Value<String?>? backdropThumbhash,
    Value<String>? genresJson,
    Value<String>? originCountriesJson,
    Value<String?>? creatorName,
    Value<String?>? synopsis,
    Value<double?>? communityRating,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return MediaWorksTableCompanion(
      id: id ?? this.id,
      mediaType: mediaType ?? this.mediaType,
      tmdbId: tmdbId ?? this.tmdbId,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      originalLanguage: originalLanguage ?? this.originalLanguage,
      releaseYear: releaseYear ?? this.releaseYear,
      firstAirDate: firstAirDate ?? this.firstAirDate,
      status: status ?? this.status,
      runtimeMinutes: runtimeMinutes ?? this.runtimeMinutes,
      seasonCount: seasonCount ?? this.seasonCount,
      episodeCount: episodeCount ?? this.episodeCount,
      posterPath: posterPath ?? this.posterPath,
      posterThumbhash: posterThumbhash ?? this.posterThumbhash,
      backdropPath: backdropPath ?? this.backdropPath,
      backdropThumbhash: backdropThumbhash ?? this.backdropThumbhash,
      genresJson: genresJson ?? this.genresJson,
      originCountriesJson: originCountriesJson ?? this.originCountriesJson,
      creatorName: creatorName ?? this.creatorName,
      synopsis: synopsis ?? this.synopsis,
      communityRating: communityRating ?? this.communityRating,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mediaType.present) {
      map['media_type'] = Variable<String>(mediaType.value);
    }
    if (tmdbId.present) {
      map['tmdb_id'] = Variable<int>(tmdbId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (originalTitle.present) {
      map['original_title'] = Variable<String>(originalTitle.value);
    }
    if (originalLanguage.present) {
      map['original_language'] = Variable<String>(originalLanguage.value);
    }
    if (releaseYear.present) {
      map['release_year'] = Variable<int>(releaseYear.value);
    }
    if (firstAirDate.present) {
      map['first_air_date'] = Variable<String>(firstAirDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (runtimeMinutes.present) {
      map['runtime_minutes'] = Variable<int>(runtimeMinutes.value);
    }
    if (seasonCount.present) {
      map['season_count'] = Variable<int>(seasonCount.value);
    }
    if (episodeCount.present) {
      map['episode_count'] = Variable<int>(episodeCount.value);
    }
    if (posterPath.present) {
      map['poster_path'] = Variable<String>(posterPath.value);
    }
    if (posterThumbhash.present) {
      map['poster_thumbhash'] = Variable<String>(posterThumbhash.value);
    }
    if (backdropPath.present) {
      map['backdrop_path'] = Variable<String>(backdropPath.value);
    }
    if (backdropThumbhash.present) {
      map['backdrop_thumbhash'] = Variable<String>(backdropThumbhash.value);
    }
    if (genresJson.present) {
      map['genres_json'] = Variable<String>(genresJson.value);
    }
    if (originCountriesJson.present) {
      map['origin_countries_json'] = Variable<String>(
        originCountriesJson.value,
      );
    }
    if (creatorName.present) {
      map['creator_name'] = Variable<String>(creatorName.value);
    }
    if (synopsis.present) {
      map['synopsis'] = Variable<String>(synopsis.value);
    }
    if (communityRating.present) {
      map['community_rating'] = Variable<double>(communityRating.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MediaWorksTableCompanion(')
          ..write('id: $id, ')
          ..write('mediaType: $mediaType, ')
          ..write('tmdbId: $tmdbId, ')
          ..write('title: $title, ')
          ..write('originalTitle: $originalTitle, ')
          ..write('originalLanguage: $originalLanguage, ')
          ..write('releaseYear: $releaseYear, ')
          ..write('firstAirDate: $firstAirDate, ')
          ..write('status: $status, ')
          ..write('runtimeMinutes: $runtimeMinutes, ')
          ..write('seasonCount: $seasonCount, ')
          ..write('episodeCount: $episodeCount, ')
          ..write('posterPath: $posterPath, ')
          ..write('posterThumbhash: $posterThumbhash, ')
          ..write('backdropPath: $backdropPath, ')
          ..write('backdropThumbhash: $backdropThumbhash, ')
          ..write('genresJson: $genresJson, ')
          ..write('originCountriesJson: $originCountriesJson, ')
          ..write('creatorName: $creatorName, ')
          ..write('synopsis: $synopsis, ')
          ..write('communityRating: $communityRating, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserMediaEntriesTableTable extends UserMediaEntriesTable
    with TableInfo<$UserMediaEntriesTableTable, UserMediaEntryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserMediaEntriesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _accountUserIdMeta = const VerificationMeta(
    'accountUserId',
  );
  @override
  late final GeneratedColumn<String> accountUserId = GeneratedColumn<String>(
    'account_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workIdMeta = const VerificationMeta('workId');
  @override
  late final GeneratedColumn<String> workId = GeneratedColumn<String>(
    'work_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_works (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isStatusAutoFromLogMeta =
      const VerificationMeta('isStatusAutoFromLog');
  @override
  late final GeneratedColumn<bool> isStatusAutoFromLog = GeneratedColumn<bool>(
    'is_status_auto_from_log',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_status_auto_from_log" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _statusPriorToAutoLogMeta =
      const VerificationMeta('statusPriorToAutoLog');
  @override
  late final GeneratedColumn<String> statusPriorToAutoLog =
      GeneratedColumn<String>(
        'status_prior_to_auto_log',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _isFavouriteMeta = const VerificationMeta(
    'isFavourite',
  );
  @override
  late final GeneratedColumn<bool> isFavourite = GeneratedColumn<bool>(
    'is_favourite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favourite" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _ratingStepsMeta = const VerificationMeta(
    'ratingSteps',
  );
  @override
  late final GeneratedColumn<int> ratingSteps = GeneratedColumn<int>(
    'rating_steps',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addedAtMeta = const VerificationMeta(
    'addedAt',
  );
  @override
  late final GeneratedColumn<int> addedAt = GeneratedColumn<int>(
    'added_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<int> completedAt = GeneratedColumn<int>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusClientEditedAtMeta =
      const VerificationMeta('statusClientEditedAt');
  @override
  late final GeneratedColumn<int> statusClientEditedAt = GeneratedColumn<int>(
    'status_client_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _favouriteClientEditedAtMeta =
      const VerificationMeta('favouriteClientEditedAt');
  @override
  late final GeneratedColumn<int> favouriteClientEditedAt =
      GeneratedColumn<int>(
        'favourite_client_edited_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _ratingClientEditedAtMeta =
      const VerificationMeta('ratingClientEditedAt');
  @override
  late final GeneratedColumn<int> ratingClientEditedAt = GeneratedColumn<int>(
    'rating_client_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverReceivedAtMeta = const VerificationMeta(
    'serverReceivedAt',
  );
  @override
  late final GeneratedColumn<int> serverReceivedAt = GeneratedColumn<int>(
    'server_received_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverChangeSeqMeta = const VerificationMeta(
    'serverChangeSeq',
  );
  @override
  late final GeneratedColumn<int> serverChangeSeq = GeneratedColumn<int>(
    'server_change_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    accountUserId,
    workId,
    status,
    isStatusAutoFromLog,
    statusPriorToAutoLog,
    isFavourite,
    ratingSteps,
    deletedAt,
    addedAt,
    completedAt,
    statusClientEditedAt,
    favouriteClientEditedAt,
    ratingClientEditedAt,
    serverReceivedAt,
    serverChangeSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_media_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserMediaEntryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('account_user_id')) {
      context.handle(
        _accountUserIdMeta,
        accountUserId.isAcceptableOrUnknown(
          data['account_user_id']!,
          _accountUserIdMeta,
        ),
      );
    }
    if (data.containsKey('work_id')) {
      context.handle(
        _workIdMeta,
        workId.isAcceptableOrUnknown(data['work_id']!, _workIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('is_status_auto_from_log')) {
      context.handle(
        _isStatusAutoFromLogMeta,
        isStatusAutoFromLog.isAcceptableOrUnknown(
          data['is_status_auto_from_log']!,
          _isStatusAutoFromLogMeta,
        ),
      );
    }
    if (data.containsKey('status_prior_to_auto_log')) {
      context.handle(
        _statusPriorToAutoLogMeta,
        statusPriorToAutoLog.isAcceptableOrUnknown(
          data['status_prior_to_auto_log']!,
          _statusPriorToAutoLogMeta,
        ),
      );
    }
    if (data.containsKey('is_favourite')) {
      context.handle(
        _isFavouriteMeta,
        isFavourite.isAcceptableOrUnknown(
          data['is_favourite']!,
          _isFavouriteMeta,
        ),
      );
    }
    if (data.containsKey('rating_steps')) {
      context.handle(
        _ratingStepsMeta,
        ratingSteps.isAcceptableOrUnknown(
          data['rating_steps']!,
          _ratingStepsMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('added_at')) {
      context.handle(
        _addedAtMeta,
        addedAt.isAcceptableOrUnknown(data['added_at']!, _addedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_addedAtMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('status_client_edited_at')) {
      context.handle(
        _statusClientEditedAtMeta,
        statusClientEditedAt.isAcceptableOrUnknown(
          data['status_client_edited_at']!,
          _statusClientEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statusClientEditedAtMeta);
    }
    if (data.containsKey('favourite_client_edited_at')) {
      context.handle(
        _favouriteClientEditedAtMeta,
        favouriteClientEditedAt.isAcceptableOrUnknown(
          data['favourite_client_edited_at']!,
          _favouriteClientEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_favouriteClientEditedAtMeta);
    }
    if (data.containsKey('rating_client_edited_at')) {
      context.handle(
        _ratingClientEditedAtMeta,
        ratingClientEditedAt.isAcceptableOrUnknown(
          data['rating_client_edited_at']!,
          _ratingClientEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_ratingClientEditedAtMeta);
    }
    if (data.containsKey('server_received_at')) {
      context.handle(
        _serverReceivedAtMeta,
        serverReceivedAt.isAcceptableOrUnknown(
          data['server_received_at']!,
          _serverReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_change_seq')) {
      context.handle(
        _serverChangeSeqMeta,
        serverChangeSeq.isAcceptableOrUnknown(
          data['server_change_seq']!,
          _serverChangeSeqMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  UserMediaEntryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserMediaEntryRow(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      accountUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_user_id'],
      ),
      workId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      ),
      isStatusAutoFromLog: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_status_auto_from_log'],
      )!,
      statusPriorToAutoLog: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status_prior_to_auto_log'],
      ),
      isFavourite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favourite'],
      )!,
      ratingSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating_steps'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      addedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}added_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}completed_at'],
      ),
      statusClientEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status_client_edited_at'],
      )!,
      favouriteClientEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}favourite_client_edited_at'],
      )!,
      ratingClientEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating_client_edited_at'],
      )!,
      serverReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_received_at'],
      ),
      serverChangeSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_change_seq'],
      ),
    );
  }

  @override
  $UserMediaEntriesTableTable createAlias(String alias) {
    return $UserMediaEntriesTableTable(attachedDatabase, alias);
  }
}

class UserMediaEntryRow extends DataClass
    implements Insertable<UserMediaEntryRow> {
  final int localId;
  final String? accountUserId;
  final String workId;
  final String? status;
  final bool isStatusAutoFromLog;
  final String? statusPriorToAutoLog;
  final bool isFavourite;
  final int? ratingSteps;
  final int? deletedAt;
  final int addedAt;
  final int? completedAt;
  final int statusClientEditedAt;
  final int favouriteClientEditedAt;
  final int ratingClientEditedAt;
  final int? serverReceivedAt;
  final int? serverChangeSeq;
  const UserMediaEntryRow({
    required this.localId,
    this.accountUserId,
    required this.workId,
    this.status,
    required this.isStatusAutoFromLog,
    this.statusPriorToAutoLog,
    required this.isFavourite,
    this.ratingSteps,
    this.deletedAt,
    required this.addedAt,
    this.completedAt,
    required this.statusClientEditedAt,
    required this.favouriteClientEditedAt,
    required this.ratingClientEditedAt,
    this.serverReceivedAt,
    this.serverChangeSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<int>(localId);
    if (!nullToAbsent || accountUserId != null) {
      map['account_user_id'] = Variable<String>(accountUserId);
    }
    map['work_id'] = Variable<String>(workId);
    if (!nullToAbsent || status != null) {
      map['status'] = Variable<String>(status);
    }
    map['is_status_auto_from_log'] = Variable<bool>(isStatusAutoFromLog);
    if (!nullToAbsent || statusPriorToAutoLog != null) {
      map['status_prior_to_auto_log'] = Variable<String>(statusPriorToAutoLog);
    }
    map['is_favourite'] = Variable<bool>(isFavourite);
    if (!nullToAbsent || ratingSteps != null) {
      map['rating_steps'] = Variable<int>(ratingSteps);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['added_at'] = Variable<int>(addedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<int>(completedAt);
    }
    map['status_client_edited_at'] = Variable<int>(statusClientEditedAt);
    map['favourite_client_edited_at'] = Variable<int>(favouriteClientEditedAt);
    map['rating_client_edited_at'] = Variable<int>(ratingClientEditedAt);
    if (!nullToAbsent || serverReceivedAt != null) {
      map['server_received_at'] = Variable<int>(serverReceivedAt);
    }
    if (!nullToAbsent || serverChangeSeq != null) {
      map['server_change_seq'] = Variable<int>(serverChangeSeq);
    }
    return map;
  }

  UserMediaEntriesTableCompanion toCompanion(bool nullToAbsent) {
    return UserMediaEntriesTableCompanion(
      localId: Value(localId),
      accountUserId: accountUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountUserId),
      workId: Value(workId),
      status: status == null && nullToAbsent
          ? const Value.absent()
          : Value(status),
      isStatusAutoFromLog: Value(isStatusAutoFromLog),
      statusPriorToAutoLog: statusPriorToAutoLog == null && nullToAbsent
          ? const Value.absent()
          : Value(statusPriorToAutoLog),
      isFavourite: Value(isFavourite),
      ratingSteps: ratingSteps == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingSteps),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      addedAt: Value(addedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      statusClientEditedAt: Value(statusClientEditedAt),
      favouriteClientEditedAt: Value(favouriteClientEditedAt),
      ratingClientEditedAt: Value(ratingClientEditedAt),
      serverReceivedAt: serverReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverReceivedAt),
      serverChangeSeq: serverChangeSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverChangeSeq),
    );
  }

  factory UserMediaEntryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserMediaEntryRow(
      localId: serializer.fromJson<int>(json['localId']),
      accountUserId: serializer.fromJson<String?>(json['accountUserId']),
      workId: serializer.fromJson<String>(json['workId']),
      status: serializer.fromJson<String?>(json['status']),
      isStatusAutoFromLog: serializer.fromJson<bool>(
        json['isStatusAutoFromLog'],
      ),
      statusPriorToAutoLog: serializer.fromJson<String?>(
        json['statusPriorToAutoLog'],
      ),
      isFavourite: serializer.fromJson<bool>(json['isFavourite']),
      ratingSteps: serializer.fromJson<int?>(json['ratingSteps']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      addedAt: serializer.fromJson<int>(json['addedAt']),
      completedAt: serializer.fromJson<int?>(json['completedAt']),
      statusClientEditedAt: serializer.fromJson<int>(
        json['statusClientEditedAt'],
      ),
      favouriteClientEditedAt: serializer.fromJson<int>(
        json['favouriteClientEditedAt'],
      ),
      ratingClientEditedAt: serializer.fromJson<int>(
        json['ratingClientEditedAt'],
      ),
      serverReceivedAt: serializer.fromJson<int?>(json['serverReceivedAt']),
      serverChangeSeq: serializer.fromJson<int?>(json['serverChangeSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<int>(localId),
      'accountUserId': serializer.toJson<String?>(accountUserId),
      'workId': serializer.toJson<String>(workId),
      'status': serializer.toJson<String?>(status),
      'isStatusAutoFromLog': serializer.toJson<bool>(isStatusAutoFromLog),
      'statusPriorToAutoLog': serializer.toJson<String?>(statusPriorToAutoLog),
      'isFavourite': serializer.toJson<bool>(isFavourite),
      'ratingSteps': serializer.toJson<int?>(ratingSteps),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'addedAt': serializer.toJson<int>(addedAt),
      'completedAt': serializer.toJson<int?>(completedAt),
      'statusClientEditedAt': serializer.toJson<int>(statusClientEditedAt),
      'favouriteClientEditedAt': serializer.toJson<int>(
        favouriteClientEditedAt,
      ),
      'ratingClientEditedAt': serializer.toJson<int>(ratingClientEditedAt),
      'serverReceivedAt': serializer.toJson<int?>(serverReceivedAt),
      'serverChangeSeq': serializer.toJson<int?>(serverChangeSeq),
    };
  }

  UserMediaEntryRow copyWith({
    int? localId,
    Value<String?> accountUserId = const Value.absent(),
    String? workId,
    Value<String?> status = const Value.absent(),
    bool? isStatusAutoFromLog,
    Value<String?> statusPriorToAutoLog = const Value.absent(),
    bool? isFavourite,
    Value<int?> ratingSteps = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
    int? addedAt,
    Value<int?> completedAt = const Value.absent(),
    int? statusClientEditedAt,
    int? favouriteClientEditedAt,
    int? ratingClientEditedAt,
    Value<int?> serverReceivedAt = const Value.absent(),
    Value<int?> serverChangeSeq = const Value.absent(),
  }) => UserMediaEntryRow(
    localId: localId ?? this.localId,
    accountUserId: accountUserId.present
        ? accountUserId.value
        : this.accountUserId,
    workId: workId ?? this.workId,
    status: status.present ? status.value : this.status,
    isStatusAutoFromLog: isStatusAutoFromLog ?? this.isStatusAutoFromLog,
    statusPriorToAutoLog: statusPriorToAutoLog.present
        ? statusPriorToAutoLog.value
        : this.statusPriorToAutoLog,
    isFavourite: isFavourite ?? this.isFavourite,
    ratingSteps: ratingSteps.present ? ratingSteps.value : this.ratingSteps,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    addedAt: addedAt ?? this.addedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    statusClientEditedAt: statusClientEditedAt ?? this.statusClientEditedAt,
    favouriteClientEditedAt:
        favouriteClientEditedAt ?? this.favouriteClientEditedAt,
    ratingClientEditedAt: ratingClientEditedAt ?? this.ratingClientEditedAt,
    serverReceivedAt: serverReceivedAt.present
        ? serverReceivedAt.value
        : this.serverReceivedAt,
    serverChangeSeq: serverChangeSeq.present
        ? serverChangeSeq.value
        : this.serverChangeSeq,
  );
  UserMediaEntryRow copyWithCompanion(UserMediaEntriesTableCompanion data) {
    return UserMediaEntryRow(
      localId: data.localId.present ? data.localId.value : this.localId,
      accountUserId: data.accountUserId.present
          ? data.accountUserId.value
          : this.accountUserId,
      workId: data.workId.present ? data.workId.value : this.workId,
      status: data.status.present ? data.status.value : this.status,
      isStatusAutoFromLog: data.isStatusAutoFromLog.present
          ? data.isStatusAutoFromLog.value
          : this.isStatusAutoFromLog,
      statusPriorToAutoLog: data.statusPriorToAutoLog.present
          ? data.statusPriorToAutoLog.value
          : this.statusPriorToAutoLog,
      isFavourite: data.isFavourite.present
          ? data.isFavourite.value
          : this.isFavourite,
      ratingSteps: data.ratingSteps.present
          ? data.ratingSteps.value
          : this.ratingSteps,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      addedAt: data.addedAt.present ? data.addedAt.value : this.addedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      statusClientEditedAt: data.statusClientEditedAt.present
          ? data.statusClientEditedAt.value
          : this.statusClientEditedAt,
      favouriteClientEditedAt: data.favouriteClientEditedAt.present
          ? data.favouriteClientEditedAt.value
          : this.favouriteClientEditedAt,
      ratingClientEditedAt: data.ratingClientEditedAt.present
          ? data.ratingClientEditedAt.value
          : this.ratingClientEditedAt,
      serverReceivedAt: data.serverReceivedAt.present
          ? data.serverReceivedAt.value
          : this.serverReceivedAt,
      serverChangeSeq: data.serverChangeSeq.present
          ? data.serverChangeSeq.value
          : this.serverChangeSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserMediaEntryRow(')
          ..write('localId: $localId, ')
          ..write('accountUserId: $accountUserId, ')
          ..write('workId: $workId, ')
          ..write('status: $status, ')
          ..write('isStatusAutoFromLog: $isStatusAutoFromLog, ')
          ..write('statusPriorToAutoLog: $statusPriorToAutoLog, ')
          ..write('isFavourite: $isFavourite, ')
          ..write('ratingSteps: $ratingSteps, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('statusClientEditedAt: $statusClientEditedAt, ')
          ..write('favouriteClientEditedAt: $favouriteClientEditedAt, ')
          ..write('ratingClientEditedAt: $ratingClientEditedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('serverChangeSeq: $serverChangeSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    accountUserId,
    workId,
    status,
    isStatusAutoFromLog,
    statusPriorToAutoLog,
    isFavourite,
    ratingSteps,
    deletedAt,
    addedAt,
    completedAt,
    statusClientEditedAt,
    favouriteClientEditedAt,
    ratingClientEditedAt,
    serverReceivedAt,
    serverChangeSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserMediaEntryRow &&
          other.localId == this.localId &&
          other.accountUserId == this.accountUserId &&
          other.workId == this.workId &&
          other.status == this.status &&
          other.isStatusAutoFromLog == this.isStatusAutoFromLog &&
          other.statusPriorToAutoLog == this.statusPriorToAutoLog &&
          other.isFavourite == this.isFavourite &&
          other.ratingSteps == this.ratingSteps &&
          other.deletedAt == this.deletedAt &&
          other.addedAt == this.addedAt &&
          other.completedAt == this.completedAt &&
          other.statusClientEditedAt == this.statusClientEditedAt &&
          other.favouriteClientEditedAt == this.favouriteClientEditedAt &&
          other.ratingClientEditedAt == this.ratingClientEditedAt &&
          other.serverReceivedAt == this.serverReceivedAt &&
          other.serverChangeSeq == this.serverChangeSeq);
}

class UserMediaEntriesTableCompanion
    extends UpdateCompanion<UserMediaEntryRow> {
  final Value<int> localId;
  final Value<String?> accountUserId;
  final Value<String> workId;
  final Value<String?> status;
  final Value<bool> isStatusAutoFromLog;
  final Value<String?> statusPriorToAutoLog;
  final Value<bool> isFavourite;
  final Value<int?> ratingSteps;
  final Value<int?> deletedAt;
  final Value<int> addedAt;
  final Value<int?> completedAt;
  final Value<int> statusClientEditedAt;
  final Value<int> favouriteClientEditedAt;
  final Value<int> ratingClientEditedAt;
  final Value<int?> serverReceivedAt;
  final Value<int?> serverChangeSeq;
  const UserMediaEntriesTableCompanion({
    this.localId = const Value.absent(),
    this.accountUserId = const Value.absent(),
    this.workId = const Value.absent(),
    this.status = const Value.absent(),
    this.isStatusAutoFromLog = const Value.absent(),
    this.statusPriorToAutoLog = const Value.absent(),
    this.isFavourite = const Value.absent(),
    this.ratingSteps = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.addedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.statusClientEditedAt = const Value.absent(),
    this.favouriteClientEditedAt = const Value.absent(),
    this.ratingClientEditedAt = const Value.absent(),
    this.serverReceivedAt = const Value.absent(),
    this.serverChangeSeq = const Value.absent(),
  });
  UserMediaEntriesTableCompanion.insert({
    this.localId = const Value.absent(),
    this.accountUserId = const Value.absent(),
    required String workId,
    this.status = const Value.absent(),
    this.isStatusAutoFromLog = const Value.absent(),
    this.statusPriorToAutoLog = const Value.absent(),
    this.isFavourite = const Value.absent(),
    this.ratingSteps = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int addedAt,
    this.completedAt = const Value.absent(),
    required int statusClientEditedAt,
    required int favouriteClientEditedAt,
    required int ratingClientEditedAt,
    this.serverReceivedAt = const Value.absent(),
    this.serverChangeSeq = const Value.absent(),
  }) : workId = Value(workId),
       addedAt = Value(addedAt),
       statusClientEditedAt = Value(statusClientEditedAt),
       favouriteClientEditedAt = Value(favouriteClientEditedAt),
       ratingClientEditedAt = Value(ratingClientEditedAt);
  static Insertable<UserMediaEntryRow> custom({
    Expression<int>? localId,
    Expression<String>? accountUserId,
    Expression<String>? workId,
    Expression<String>? status,
    Expression<bool>? isStatusAutoFromLog,
    Expression<String>? statusPriorToAutoLog,
    Expression<bool>? isFavourite,
    Expression<int>? ratingSteps,
    Expression<int>? deletedAt,
    Expression<int>? addedAt,
    Expression<int>? completedAt,
    Expression<int>? statusClientEditedAt,
    Expression<int>? favouriteClientEditedAt,
    Expression<int>? ratingClientEditedAt,
    Expression<int>? serverReceivedAt,
    Expression<int>? serverChangeSeq,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (accountUserId != null) 'account_user_id': accountUserId,
      if (workId != null) 'work_id': workId,
      if (status != null) 'status': status,
      if (isStatusAutoFromLog != null)
        'is_status_auto_from_log': isStatusAutoFromLog,
      if (statusPriorToAutoLog != null)
        'status_prior_to_auto_log': statusPriorToAutoLog,
      if (isFavourite != null) 'is_favourite': isFavourite,
      if (ratingSteps != null) 'rating_steps': ratingSteps,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (addedAt != null) 'added_at': addedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (statusClientEditedAt != null)
        'status_client_edited_at': statusClientEditedAt,
      if (favouriteClientEditedAt != null)
        'favourite_client_edited_at': favouriteClientEditedAt,
      if (ratingClientEditedAt != null)
        'rating_client_edited_at': ratingClientEditedAt,
      if (serverReceivedAt != null) 'server_received_at': serverReceivedAt,
      if (serverChangeSeq != null) 'server_change_seq': serverChangeSeq,
    });
  }

  UserMediaEntriesTableCompanion copyWith({
    Value<int>? localId,
    Value<String?>? accountUserId,
    Value<String>? workId,
    Value<String?>? status,
    Value<bool>? isStatusAutoFromLog,
    Value<String?>? statusPriorToAutoLog,
    Value<bool>? isFavourite,
    Value<int?>? ratingSteps,
    Value<int?>? deletedAt,
    Value<int>? addedAt,
    Value<int?>? completedAt,
    Value<int>? statusClientEditedAt,
    Value<int>? favouriteClientEditedAt,
    Value<int>? ratingClientEditedAt,
    Value<int?>? serverReceivedAt,
    Value<int?>? serverChangeSeq,
  }) {
    return UserMediaEntriesTableCompanion(
      localId: localId ?? this.localId,
      accountUserId: accountUserId ?? this.accountUserId,
      workId: workId ?? this.workId,
      status: status ?? this.status,
      isStatusAutoFromLog: isStatusAutoFromLog ?? this.isStatusAutoFromLog,
      statusPriorToAutoLog: statusPriorToAutoLog ?? this.statusPriorToAutoLog,
      isFavourite: isFavourite ?? this.isFavourite,
      ratingSteps: ratingSteps ?? this.ratingSteps,
      deletedAt: deletedAt ?? this.deletedAt,
      addedAt: addedAt ?? this.addedAt,
      completedAt: completedAt ?? this.completedAt,
      statusClientEditedAt: statusClientEditedAt ?? this.statusClientEditedAt,
      favouriteClientEditedAt:
          favouriteClientEditedAt ?? this.favouriteClientEditedAt,
      ratingClientEditedAt: ratingClientEditedAt ?? this.ratingClientEditedAt,
      serverReceivedAt: serverReceivedAt ?? this.serverReceivedAt,
      serverChangeSeq: serverChangeSeq ?? this.serverChangeSeq,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (accountUserId.present) {
      map['account_user_id'] = Variable<String>(accountUserId.value);
    }
    if (workId.present) {
      map['work_id'] = Variable<String>(workId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (isStatusAutoFromLog.present) {
      map['is_status_auto_from_log'] = Variable<bool>(
        isStatusAutoFromLog.value,
      );
    }
    if (statusPriorToAutoLog.present) {
      map['status_prior_to_auto_log'] = Variable<String>(
        statusPriorToAutoLog.value,
      );
    }
    if (isFavourite.present) {
      map['is_favourite'] = Variable<bool>(isFavourite.value);
    }
    if (ratingSteps.present) {
      map['rating_steps'] = Variable<int>(ratingSteps.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (addedAt.present) {
      map['added_at'] = Variable<int>(addedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<int>(completedAt.value);
    }
    if (statusClientEditedAt.present) {
      map['status_client_edited_at'] = Variable<int>(
        statusClientEditedAt.value,
      );
    }
    if (favouriteClientEditedAt.present) {
      map['favourite_client_edited_at'] = Variable<int>(
        favouriteClientEditedAt.value,
      );
    }
    if (ratingClientEditedAt.present) {
      map['rating_client_edited_at'] = Variable<int>(
        ratingClientEditedAt.value,
      );
    }
    if (serverReceivedAt.present) {
      map['server_received_at'] = Variable<int>(serverReceivedAt.value);
    }
    if (serverChangeSeq.present) {
      map['server_change_seq'] = Variable<int>(serverChangeSeq.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserMediaEntriesTableCompanion(')
          ..write('localId: $localId, ')
          ..write('accountUserId: $accountUserId, ')
          ..write('workId: $workId, ')
          ..write('status: $status, ')
          ..write('isStatusAutoFromLog: $isStatusAutoFromLog, ')
          ..write('statusPriorToAutoLog: $statusPriorToAutoLog, ')
          ..write('isFavourite: $isFavourite, ')
          ..write('ratingSteps: $ratingSteps, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('addedAt: $addedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('statusClientEditedAt: $statusClientEditedAt, ')
          ..write('favouriteClientEditedAt: $favouriteClientEditedAt, ')
          ..write('ratingClientEditedAt: $ratingClientEditedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('serverChangeSeq: $serverChangeSeq')
          ..write(')'))
        .toString();
  }
}

class $WatchLogsTableTable extends WatchLogsTable
    with TableInfo<$WatchLogsTableTable, WatchLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WatchLogsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountUserIdMeta = const VerificationMeta(
    'accountUserId',
  );
  @override
  late final GeneratedColumn<String> accountUserId = GeneratedColumn<String>(
    'account_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _workIdMeta = const VerificationMeta('workId');
  @override
  late final GeneratedColumn<String> workId = GeneratedColumn<String>(
    'work_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES media_works (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _episodeIdMeta = const VerificationMeta(
    'episodeId',
  );
  @override
  late final GeneratedColumn<String> episodeId = GeneratedColumn<String>(
    'episode_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datePrecisionMeta = const VerificationMeta(
    'datePrecision',
  );
  @override
  late final GeneratedColumn<String> datePrecision = GeneratedColumn<String>(
    'date_precision',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _watchedYearMeta = const VerificationMeta(
    'watchedYear',
  );
  @override
  late final GeneratedColumn<int> watchedYear = GeneratedColumn<int>(
    'watched_year',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _watchedMonthMeta = const VerificationMeta(
    'watchedMonth',
  );
  @override
  late final GeneratedColumn<int> watchedMonth = GeneratedColumn<int>(
    'watched_month',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _watchedDayMeta = const VerificationMeta(
    'watchedDay',
  );
  @override
  late final GeneratedColumn<int> watchedDay = GeneratedColumn<int>(
    'watched_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRewatchOverrideMeta = const VerificationMeta(
    'isRewatchOverride',
  );
  @override
  late final GeneratedColumn<bool> isRewatchOverride = GeneratedColumn<bool>(
    'is_rewatch_override',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_rewatch_override" IN (0, 1))',
    ),
  );
  static const VerificationMeta _ratingStepsAtLogMeta = const VerificationMeta(
    'ratingStepsAtLog',
  );
  @override
  late final GeneratedColumn<int> ratingStepsAtLog = GeneratedColumn<int>(
    'rating_steps_at_log',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _clientEditedAtMeta = const VerificationMeta(
    'clientEditedAt',
  );
  @override
  late final GeneratedColumn<int> clientEditedAt = GeneratedColumn<int>(
    'client_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverReceivedAtMeta = const VerificationMeta(
    'serverReceivedAt',
  );
  @override
  late final GeneratedColumn<int> serverReceivedAt = GeneratedColumn<int>(
    'server_received_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverChangeSeqMeta = const VerificationMeta(
    'serverChangeSeq',
  );
  @override
  late final GeneratedColumn<int> serverChangeSeq = GeneratedColumn<int>(
    'server_change_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountUserId,
    workId,
    episodeId,
    datePrecision,
    watchedYear,
    watchedMonth,
    watchedDay,
    isRewatchOverride,
    ratingStepsAtLog,
    deletedAt,
    createdAt,
    clientEditedAt,
    serverReceivedAt,
    serverChangeSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'watch_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<WatchLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_user_id')) {
      context.handle(
        _accountUserIdMeta,
        accountUserId.isAcceptableOrUnknown(
          data['account_user_id']!,
          _accountUserIdMeta,
        ),
      );
    }
    if (data.containsKey('work_id')) {
      context.handle(
        _workIdMeta,
        workId.isAcceptableOrUnknown(data['work_id']!, _workIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workIdMeta);
    }
    if (data.containsKey('episode_id')) {
      context.handle(
        _episodeIdMeta,
        episodeId.isAcceptableOrUnknown(data['episode_id']!, _episodeIdMeta),
      );
    }
    if (data.containsKey('date_precision')) {
      context.handle(
        _datePrecisionMeta,
        datePrecision.isAcceptableOrUnknown(
          data['date_precision']!,
          _datePrecisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_datePrecisionMeta);
    }
    if (data.containsKey('watched_year')) {
      context.handle(
        _watchedYearMeta,
        watchedYear.isAcceptableOrUnknown(
          data['watched_year']!,
          _watchedYearMeta,
        ),
      );
    }
    if (data.containsKey('watched_month')) {
      context.handle(
        _watchedMonthMeta,
        watchedMonth.isAcceptableOrUnknown(
          data['watched_month']!,
          _watchedMonthMeta,
        ),
      );
    }
    if (data.containsKey('watched_day')) {
      context.handle(
        _watchedDayMeta,
        watchedDay.isAcceptableOrUnknown(data['watched_day']!, _watchedDayMeta),
      );
    }
    if (data.containsKey('is_rewatch_override')) {
      context.handle(
        _isRewatchOverrideMeta,
        isRewatchOverride.isAcceptableOrUnknown(
          data['is_rewatch_override']!,
          _isRewatchOverrideMeta,
        ),
      );
    }
    if (data.containsKey('rating_steps_at_log')) {
      context.handle(
        _ratingStepsAtLogMeta,
        ratingStepsAtLog.isAcceptableOrUnknown(
          data['rating_steps_at_log']!,
          _ratingStepsAtLogMeta,
        ),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('client_edited_at')) {
      context.handle(
        _clientEditedAtMeta,
        clientEditedAt.isAcceptableOrUnknown(
          data['client_edited_at']!,
          _clientEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEditedAtMeta);
    }
    if (data.containsKey('server_received_at')) {
      context.handle(
        _serverReceivedAtMeta,
        serverReceivedAt.isAcceptableOrUnknown(
          data['server_received_at']!,
          _serverReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_change_seq')) {
      context.handle(
        _serverChangeSeqMeta,
        serverChangeSeq.isAcceptableOrUnknown(
          data['server_change_seq']!,
          _serverChangeSeqMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WatchLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WatchLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_user_id'],
      ),
      workId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}work_id'],
      )!,
      episodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}episode_id'],
      ),
      datePrecision: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_precision'],
      )!,
      watchedYear: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watched_year'],
      ),
      watchedMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watched_month'],
      ),
      watchedDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}watched_day'],
      ),
      isRewatchOverride: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_rewatch_override'],
      ),
      ratingStepsAtLog: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rating_steps_at_log'],
      ),
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      clientEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_edited_at'],
      )!,
      serverReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_received_at'],
      ),
      serverChangeSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_change_seq'],
      ),
    );
  }

  @override
  $WatchLogsTableTable createAlias(String alias) {
    return $WatchLogsTableTable(attachedDatabase, alias);
  }
}

class WatchLogRow extends DataClass implements Insertable<WatchLogRow> {
  final String id;
  final String? accountUserId;
  final String workId;
  final String? episodeId;
  final String datePrecision;
  final int? watchedYear;
  final int? watchedMonth;
  final int? watchedDay;
  final bool? isRewatchOverride;
  final int? ratingStepsAtLog;
  final int? deletedAt;
  final int createdAt;
  final int clientEditedAt;
  final int? serverReceivedAt;
  final int? serverChangeSeq;
  const WatchLogRow({
    required this.id,
    this.accountUserId,
    required this.workId,
    this.episodeId,
    required this.datePrecision,
    this.watchedYear,
    this.watchedMonth,
    this.watchedDay,
    this.isRewatchOverride,
    this.ratingStepsAtLog,
    this.deletedAt,
    required this.createdAt,
    required this.clientEditedAt,
    this.serverReceivedAt,
    this.serverChangeSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || accountUserId != null) {
      map['account_user_id'] = Variable<String>(accountUserId);
    }
    map['work_id'] = Variable<String>(workId);
    if (!nullToAbsent || episodeId != null) {
      map['episode_id'] = Variable<String>(episodeId);
    }
    map['date_precision'] = Variable<String>(datePrecision);
    if (!nullToAbsent || watchedYear != null) {
      map['watched_year'] = Variable<int>(watchedYear);
    }
    if (!nullToAbsent || watchedMonth != null) {
      map['watched_month'] = Variable<int>(watchedMonth);
    }
    if (!nullToAbsent || watchedDay != null) {
      map['watched_day'] = Variable<int>(watchedDay);
    }
    if (!nullToAbsent || isRewatchOverride != null) {
      map['is_rewatch_override'] = Variable<bool>(isRewatchOverride);
    }
    if (!nullToAbsent || ratingStepsAtLog != null) {
      map['rating_steps_at_log'] = Variable<int>(ratingStepsAtLog);
    }
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['client_edited_at'] = Variable<int>(clientEditedAt);
    if (!nullToAbsent || serverReceivedAt != null) {
      map['server_received_at'] = Variable<int>(serverReceivedAt);
    }
    if (!nullToAbsent || serverChangeSeq != null) {
      map['server_change_seq'] = Variable<int>(serverChangeSeq);
    }
    return map;
  }

  WatchLogsTableCompanion toCompanion(bool nullToAbsent) {
    return WatchLogsTableCompanion(
      id: Value(id),
      accountUserId: accountUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountUserId),
      workId: Value(workId),
      episodeId: episodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(episodeId),
      datePrecision: Value(datePrecision),
      watchedYear: watchedYear == null && nullToAbsent
          ? const Value.absent()
          : Value(watchedYear),
      watchedMonth: watchedMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(watchedMonth),
      watchedDay: watchedDay == null && nullToAbsent
          ? const Value.absent()
          : Value(watchedDay),
      isRewatchOverride: isRewatchOverride == null && nullToAbsent
          ? const Value.absent()
          : Value(isRewatchOverride),
      ratingStepsAtLog: ratingStepsAtLog == null && nullToAbsent
          ? const Value.absent()
          : Value(ratingStepsAtLog),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      createdAt: Value(createdAt),
      clientEditedAt: Value(clientEditedAt),
      serverReceivedAt: serverReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverReceivedAt),
      serverChangeSeq: serverChangeSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverChangeSeq),
    );
  }

  factory WatchLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WatchLogRow(
      id: serializer.fromJson<String>(json['id']),
      accountUserId: serializer.fromJson<String?>(json['accountUserId']),
      workId: serializer.fromJson<String>(json['workId']),
      episodeId: serializer.fromJson<String?>(json['episodeId']),
      datePrecision: serializer.fromJson<String>(json['datePrecision']),
      watchedYear: serializer.fromJson<int?>(json['watchedYear']),
      watchedMonth: serializer.fromJson<int?>(json['watchedMonth']),
      watchedDay: serializer.fromJson<int?>(json['watchedDay']),
      isRewatchOverride: serializer.fromJson<bool?>(json['isRewatchOverride']),
      ratingStepsAtLog: serializer.fromJson<int?>(json['ratingStepsAtLog']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      clientEditedAt: serializer.fromJson<int>(json['clientEditedAt']),
      serverReceivedAt: serializer.fromJson<int?>(json['serverReceivedAt']),
      serverChangeSeq: serializer.fromJson<int?>(json['serverChangeSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountUserId': serializer.toJson<String?>(accountUserId),
      'workId': serializer.toJson<String>(workId),
      'episodeId': serializer.toJson<String?>(episodeId),
      'datePrecision': serializer.toJson<String>(datePrecision),
      'watchedYear': serializer.toJson<int?>(watchedYear),
      'watchedMonth': serializer.toJson<int?>(watchedMonth),
      'watchedDay': serializer.toJson<int?>(watchedDay),
      'isRewatchOverride': serializer.toJson<bool?>(isRewatchOverride),
      'ratingStepsAtLog': serializer.toJson<int?>(ratingStepsAtLog),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'createdAt': serializer.toJson<int>(createdAt),
      'clientEditedAt': serializer.toJson<int>(clientEditedAt),
      'serverReceivedAt': serializer.toJson<int?>(serverReceivedAt),
      'serverChangeSeq': serializer.toJson<int?>(serverChangeSeq),
    };
  }

  WatchLogRow copyWith({
    String? id,
    Value<String?> accountUserId = const Value.absent(),
    String? workId,
    Value<String?> episodeId = const Value.absent(),
    String? datePrecision,
    Value<int?> watchedYear = const Value.absent(),
    Value<int?> watchedMonth = const Value.absent(),
    Value<int?> watchedDay = const Value.absent(),
    Value<bool?> isRewatchOverride = const Value.absent(),
    Value<int?> ratingStepsAtLog = const Value.absent(),
    Value<int?> deletedAt = const Value.absent(),
    int? createdAt,
    int? clientEditedAt,
    Value<int?> serverReceivedAt = const Value.absent(),
    Value<int?> serverChangeSeq = const Value.absent(),
  }) => WatchLogRow(
    id: id ?? this.id,
    accountUserId: accountUserId.present
        ? accountUserId.value
        : this.accountUserId,
    workId: workId ?? this.workId,
    episodeId: episodeId.present ? episodeId.value : this.episodeId,
    datePrecision: datePrecision ?? this.datePrecision,
    watchedYear: watchedYear.present ? watchedYear.value : this.watchedYear,
    watchedMonth: watchedMonth.present ? watchedMonth.value : this.watchedMonth,
    watchedDay: watchedDay.present ? watchedDay.value : this.watchedDay,
    isRewatchOverride: isRewatchOverride.present
        ? isRewatchOverride.value
        : this.isRewatchOverride,
    ratingStepsAtLog: ratingStepsAtLog.present
        ? ratingStepsAtLog.value
        : this.ratingStepsAtLog,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    createdAt: createdAt ?? this.createdAt,
    clientEditedAt: clientEditedAt ?? this.clientEditedAt,
    serverReceivedAt: serverReceivedAt.present
        ? serverReceivedAt.value
        : this.serverReceivedAt,
    serverChangeSeq: serverChangeSeq.present
        ? serverChangeSeq.value
        : this.serverChangeSeq,
  );
  WatchLogRow copyWithCompanion(WatchLogsTableCompanion data) {
    return WatchLogRow(
      id: data.id.present ? data.id.value : this.id,
      accountUserId: data.accountUserId.present
          ? data.accountUserId.value
          : this.accountUserId,
      workId: data.workId.present ? data.workId.value : this.workId,
      episodeId: data.episodeId.present ? data.episodeId.value : this.episodeId,
      datePrecision: data.datePrecision.present
          ? data.datePrecision.value
          : this.datePrecision,
      watchedYear: data.watchedYear.present
          ? data.watchedYear.value
          : this.watchedYear,
      watchedMonth: data.watchedMonth.present
          ? data.watchedMonth.value
          : this.watchedMonth,
      watchedDay: data.watchedDay.present
          ? data.watchedDay.value
          : this.watchedDay,
      isRewatchOverride: data.isRewatchOverride.present
          ? data.isRewatchOverride.value
          : this.isRewatchOverride,
      ratingStepsAtLog: data.ratingStepsAtLog.present
          ? data.ratingStepsAtLog.value
          : this.ratingStepsAtLog,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      clientEditedAt: data.clientEditedAt.present
          ? data.clientEditedAt.value
          : this.clientEditedAt,
      serverReceivedAt: data.serverReceivedAt.present
          ? data.serverReceivedAt.value
          : this.serverReceivedAt,
      serverChangeSeq: data.serverChangeSeq.present
          ? data.serverChangeSeq.value
          : this.serverChangeSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WatchLogRow(')
          ..write('id: $id, ')
          ..write('accountUserId: $accountUserId, ')
          ..write('workId: $workId, ')
          ..write('episodeId: $episodeId, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('watchedYear: $watchedYear, ')
          ..write('watchedMonth: $watchedMonth, ')
          ..write('watchedDay: $watchedDay, ')
          ..write('isRewatchOverride: $isRewatchOverride, ')
          ..write('ratingStepsAtLog: $ratingStepsAtLog, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('clientEditedAt: $clientEditedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('serverChangeSeq: $serverChangeSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountUserId,
    workId,
    episodeId,
    datePrecision,
    watchedYear,
    watchedMonth,
    watchedDay,
    isRewatchOverride,
    ratingStepsAtLog,
    deletedAt,
    createdAt,
    clientEditedAt,
    serverReceivedAt,
    serverChangeSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WatchLogRow &&
          other.id == this.id &&
          other.accountUserId == this.accountUserId &&
          other.workId == this.workId &&
          other.episodeId == this.episodeId &&
          other.datePrecision == this.datePrecision &&
          other.watchedYear == this.watchedYear &&
          other.watchedMonth == this.watchedMonth &&
          other.watchedDay == this.watchedDay &&
          other.isRewatchOverride == this.isRewatchOverride &&
          other.ratingStepsAtLog == this.ratingStepsAtLog &&
          other.deletedAt == this.deletedAt &&
          other.createdAt == this.createdAt &&
          other.clientEditedAt == this.clientEditedAt &&
          other.serverReceivedAt == this.serverReceivedAt &&
          other.serverChangeSeq == this.serverChangeSeq);
}

class WatchLogsTableCompanion extends UpdateCompanion<WatchLogRow> {
  final Value<String> id;
  final Value<String?> accountUserId;
  final Value<String> workId;
  final Value<String?> episodeId;
  final Value<String> datePrecision;
  final Value<int?> watchedYear;
  final Value<int?> watchedMonth;
  final Value<int?> watchedDay;
  final Value<bool?> isRewatchOverride;
  final Value<int?> ratingStepsAtLog;
  final Value<int?> deletedAt;
  final Value<int> createdAt;
  final Value<int> clientEditedAt;
  final Value<int?> serverReceivedAt;
  final Value<int?> serverChangeSeq;
  final Value<int> rowid;
  const WatchLogsTableCompanion({
    this.id = const Value.absent(),
    this.accountUserId = const Value.absent(),
    this.workId = const Value.absent(),
    this.episodeId = const Value.absent(),
    this.datePrecision = const Value.absent(),
    this.watchedYear = const Value.absent(),
    this.watchedMonth = const Value.absent(),
    this.watchedDay = const Value.absent(),
    this.isRewatchOverride = const Value.absent(),
    this.ratingStepsAtLog = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.clientEditedAt = const Value.absent(),
    this.serverReceivedAt = const Value.absent(),
    this.serverChangeSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WatchLogsTableCompanion.insert({
    required String id,
    this.accountUserId = const Value.absent(),
    required String workId,
    this.episodeId = const Value.absent(),
    required String datePrecision,
    this.watchedYear = const Value.absent(),
    this.watchedMonth = const Value.absent(),
    this.watchedDay = const Value.absent(),
    this.isRewatchOverride = const Value.absent(),
    this.ratingStepsAtLog = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required int createdAt,
    required int clientEditedAt,
    this.serverReceivedAt = const Value.absent(),
    this.serverChangeSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workId = Value(workId),
       datePrecision = Value(datePrecision),
       createdAt = Value(createdAt),
       clientEditedAt = Value(clientEditedAt);
  static Insertable<WatchLogRow> custom({
    Expression<String>? id,
    Expression<String>? accountUserId,
    Expression<String>? workId,
    Expression<String>? episodeId,
    Expression<String>? datePrecision,
    Expression<int>? watchedYear,
    Expression<int>? watchedMonth,
    Expression<int>? watchedDay,
    Expression<bool>? isRewatchOverride,
    Expression<int>? ratingStepsAtLog,
    Expression<int>? deletedAt,
    Expression<int>? createdAt,
    Expression<int>? clientEditedAt,
    Expression<int>? serverReceivedAt,
    Expression<int>? serverChangeSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountUserId != null) 'account_user_id': accountUserId,
      if (workId != null) 'work_id': workId,
      if (episodeId != null) 'episode_id': episodeId,
      if (datePrecision != null) 'date_precision': datePrecision,
      if (watchedYear != null) 'watched_year': watchedYear,
      if (watchedMonth != null) 'watched_month': watchedMonth,
      if (watchedDay != null) 'watched_day': watchedDay,
      if (isRewatchOverride != null) 'is_rewatch_override': isRewatchOverride,
      if (ratingStepsAtLog != null) 'rating_steps_at_log': ratingStepsAtLog,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (createdAt != null) 'created_at': createdAt,
      if (clientEditedAt != null) 'client_edited_at': clientEditedAt,
      if (serverReceivedAt != null) 'server_received_at': serverReceivedAt,
      if (serverChangeSeq != null) 'server_change_seq': serverChangeSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WatchLogsTableCompanion copyWith({
    Value<String>? id,
    Value<String?>? accountUserId,
    Value<String>? workId,
    Value<String?>? episodeId,
    Value<String>? datePrecision,
    Value<int?>? watchedYear,
    Value<int?>? watchedMonth,
    Value<int?>? watchedDay,
    Value<bool?>? isRewatchOverride,
    Value<int?>? ratingStepsAtLog,
    Value<int?>? deletedAt,
    Value<int>? createdAt,
    Value<int>? clientEditedAt,
    Value<int?>? serverReceivedAt,
    Value<int?>? serverChangeSeq,
    Value<int>? rowid,
  }) {
    return WatchLogsTableCompanion(
      id: id ?? this.id,
      accountUserId: accountUserId ?? this.accountUserId,
      workId: workId ?? this.workId,
      episodeId: episodeId ?? this.episodeId,
      datePrecision: datePrecision ?? this.datePrecision,
      watchedYear: watchedYear ?? this.watchedYear,
      watchedMonth: watchedMonth ?? this.watchedMonth,
      watchedDay: watchedDay ?? this.watchedDay,
      isRewatchOverride: isRewatchOverride ?? this.isRewatchOverride,
      ratingStepsAtLog: ratingStepsAtLog ?? this.ratingStepsAtLog,
      deletedAt: deletedAt ?? this.deletedAt,
      createdAt: createdAt ?? this.createdAt,
      clientEditedAt: clientEditedAt ?? this.clientEditedAt,
      serverReceivedAt: serverReceivedAt ?? this.serverReceivedAt,
      serverChangeSeq: serverChangeSeq ?? this.serverChangeSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountUserId.present) {
      map['account_user_id'] = Variable<String>(accountUserId.value);
    }
    if (workId.present) {
      map['work_id'] = Variable<String>(workId.value);
    }
    if (episodeId.present) {
      map['episode_id'] = Variable<String>(episodeId.value);
    }
    if (datePrecision.present) {
      map['date_precision'] = Variable<String>(datePrecision.value);
    }
    if (watchedYear.present) {
      map['watched_year'] = Variable<int>(watchedYear.value);
    }
    if (watchedMonth.present) {
      map['watched_month'] = Variable<int>(watchedMonth.value);
    }
    if (watchedDay.present) {
      map['watched_day'] = Variable<int>(watchedDay.value);
    }
    if (isRewatchOverride.present) {
      map['is_rewatch_override'] = Variable<bool>(isRewatchOverride.value);
    }
    if (ratingStepsAtLog.present) {
      map['rating_steps_at_log'] = Variable<int>(ratingStepsAtLog.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (clientEditedAt.present) {
      map['client_edited_at'] = Variable<int>(clientEditedAt.value);
    }
    if (serverReceivedAt.present) {
      map['server_received_at'] = Variable<int>(serverReceivedAt.value);
    }
    if (serverChangeSeq.present) {
      map['server_change_seq'] = Variable<int>(serverChangeSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WatchLogsTableCompanion(')
          ..write('id: $id, ')
          ..write('accountUserId: $accountUserId, ')
          ..write('workId: $workId, ')
          ..write('episodeId: $episodeId, ')
          ..write('datePrecision: $datePrecision, ')
          ..write('watchedYear: $watchedYear, ')
          ..write('watchedMonth: $watchedMonth, ')
          ..write('watchedDay: $watchedDay, ')
          ..write('isRewatchOverride: $isRewatchOverride, ')
          ..write('ratingStepsAtLog: $ratingStepsAtLog, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('clientEditedAt: $clientEditedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('serverChangeSeq: $serverChangeSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPreferencesTableTable extends UserPreferencesTable
    with TableInfo<$UserPreferencesTableTable, UserPreferencesRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _localIdMeta = const VerificationMeta(
    'localId',
  );
  @override
  late final GeneratedColumn<int> localId = GeneratedColumn<int>(
    'local_id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _accountUserIdMeta = const VerificationMeta(
    'accountUserId',
  );
  @override
  late final GeneratedColumn<String> accountUserId = GeneratedColumn<String>(
    'account_user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant<String>('dark'),
  );
  static const VerificationMeta _preferOriginalTitlesMeta =
      const VerificationMeta('preferOriginalTitles');
  @override
  late final GeneratedColumn<bool> preferOriginalTitles = GeneratedColumn<bool>(
    'prefer_original_titles',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("prefer_original_titles" IN (0, 1))',
    ),
    defaultValue: const Constant<bool>(false),
  );
  static const VerificationMeta _hideUnwatchedEpisodeSpoilersMeta =
      const VerificationMeta('hideUnwatchedEpisodeSpoilers');
  @override
  late final GeneratedColumn<bool> hideUnwatchedEpisodeSpoilers =
      GeneratedColumn<bool>(
        'hide_unwatched_episode_spoilers',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("hide_unwatched_episode_spoilers" IN (0, 1))',
        ),
        defaultValue: const Constant<bool>(true),
      );
  static const VerificationMeta _preferredMetadataLocaleMeta =
      const VerificationMeta('preferredMetadataLocale');
  @override
  late final GeneratedColumn<String> preferredMetadataLocale =
      GeneratedColumn<String>(
        'preferred_metadata_locale',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant<String>('en-US'),
      );
  static const VerificationMeta _clientEditedAtMeta = const VerificationMeta(
    'clientEditedAt',
  );
  @override
  late final GeneratedColumn<int> clientEditedAt = GeneratedColumn<int>(
    'client_edited_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serverReceivedAtMeta = const VerificationMeta(
    'serverReceivedAt',
  );
  @override
  late final GeneratedColumn<int> serverReceivedAt = GeneratedColumn<int>(
    'server_received_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverChangeSeqMeta = const VerificationMeta(
    'serverChangeSeq',
  );
  @override
  late final GeneratedColumn<int> serverChangeSeq = GeneratedColumn<int>(
    'server_change_seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    localId,
    accountUserId,
    themeMode,
    preferOriginalTitles,
    hideUnwatchedEpisodeSpoilers,
    preferredMetadataLocale,
    clientEditedAt,
    serverReceivedAt,
    serverChangeSeq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPreferencesRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('local_id')) {
      context.handle(
        _localIdMeta,
        localId.isAcceptableOrUnknown(data['local_id']!, _localIdMeta),
      );
    }
    if (data.containsKey('account_user_id')) {
      context.handle(
        _accountUserIdMeta,
        accountUserId.isAcceptableOrUnknown(
          data['account_user_id']!,
          _accountUserIdMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    }
    if (data.containsKey('prefer_original_titles')) {
      context.handle(
        _preferOriginalTitlesMeta,
        preferOriginalTitles.isAcceptableOrUnknown(
          data['prefer_original_titles']!,
          _preferOriginalTitlesMeta,
        ),
      );
    }
    if (data.containsKey('hide_unwatched_episode_spoilers')) {
      context.handle(
        _hideUnwatchedEpisodeSpoilersMeta,
        hideUnwatchedEpisodeSpoilers.isAcceptableOrUnknown(
          data['hide_unwatched_episode_spoilers']!,
          _hideUnwatchedEpisodeSpoilersMeta,
        ),
      );
    }
    if (data.containsKey('preferred_metadata_locale')) {
      context.handle(
        _preferredMetadataLocaleMeta,
        preferredMetadataLocale.isAcceptableOrUnknown(
          data['preferred_metadata_locale']!,
          _preferredMetadataLocaleMeta,
        ),
      );
    }
    if (data.containsKey('client_edited_at')) {
      context.handle(
        _clientEditedAtMeta,
        clientEditedAt.isAcceptableOrUnknown(
          data['client_edited_at']!,
          _clientEditedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientEditedAtMeta);
    }
    if (data.containsKey('server_received_at')) {
      context.handle(
        _serverReceivedAtMeta,
        serverReceivedAt.isAcceptableOrUnknown(
          data['server_received_at']!,
          _serverReceivedAtMeta,
        ),
      );
    }
    if (data.containsKey('server_change_seq')) {
      context.handle(
        _serverChangeSeqMeta,
        serverChangeSeq.isAcceptableOrUnknown(
          data['server_change_seq']!,
          _serverChangeSeqMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {localId};
  @override
  UserPreferencesRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPreferencesRow(
      localId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}local_id'],
      )!,
      accountUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_user_id'],
      ),
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      preferOriginalTitles: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}prefer_original_titles'],
      )!,
      hideUnwatchedEpisodeSpoilers: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hide_unwatched_episode_spoilers'],
      )!,
      preferredMetadataLocale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferred_metadata_locale'],
      )!,
      clientEditedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}client_edited_at'],
      )!,
      serverReceivedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_received_at'],
      ),
      serverChangeSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}server_change_seq'],
      ),
    );
  }

  @override
  $UserPreferencesTableTable createAlias(String alias) {
    return $UserPreferencesTableTable(attachedDatabase, alias);
  }
}

class UserPreferencesRow extends DataClass
    implements Insertable<UserPreferencesRow> {
  final int localId;
  final String? accountUserId;
  final String themeMode;
  final bool preferOriginalTitles;
  final bool hideUnwatchedEpisodeSpoilers;
  final String preferredMetadataLocale;
  final int clientEditedAt;
  final int? serverReceivedAt;
  final int? serverChangeSeq;
  const UserPreferencesRow({
    required this.localId,
    this.accountUserId,
    required this.themeMode,
    required this.preferOriginalTitles,
    required this.hideUnwatchedEpisodeSpoilers,
    required this.preferredMetadataLocale,
    required this.clientEditedAt,
    this.serverReceivedAt,
    this.serverChangeSeq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['local_id'] = Variable<int>(localId);
    if (!nullToAbsent || accountUserId != null) {
      map['account_user_id'] = Variable<String>(accountUserId);
    }
    map['theme_mode'] = Variable<String>(themeMode);
    map['prefer_original_titles'] = Variable<bool>(preferOriginalTitles);
    map['hide_unwatched_episode_spoilers'] = Variable<bool>(
      hideUnwatchedEpisodeSpoilers,
    );
    map['preferred_metadata_locale'] = Variable<String>(
      preferredMetadataLocale,
    );
    map['client_edited_at'] = Variable<int>(clientEditedAt);
    if (!nullToAbsent || serverReceivedAt != null) {
      map['server_received_at'] = Variable<int>(serverReceivedAt);
    }
    if (!nullToAbsent || serverChangeSeq != null) {
      map['server_change_seq'] = Variable<int>(serverChangeSeq);
    }
    return map;
  }

  UserPreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return UserPreferencesTableCompanion(
      localId: Value(localId),
      accountUserId: accountUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountUserId),
      themeMode: Value(themeMode),
      preferOriginalTitles: Value(preferOriginalTitles),
      hideUnwatchedEpisodeSpoilers: Value(hideUnwatchedEpisodeSpoilers),
      preferredMetadataLocale: Value(preferredMetadataLocale),
      clientEditedAt: Value(clientEditedAt),
      serverReceivedAt: serverReceivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(serverReceivedAt),
      serverChangeSeq: serverChangeSeq == null && nullToAbsent
          ? const Value.absent()
          : Value(serverChangeSeq),
    );
  }

  factory UserPreferencesRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPreferencesRow(
      localId: serializer.fromJson<int>(json['localId']),
      accountUserId: serializer.fromJson<String?>(json['accountUserId']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      preferOriginalTitles: serializer.fromJson<bool>(
        json['preferOriginalTitles'],
      ),
      hideUnwatchedEpisodeSpoilers: serializer.fromJson<bool>(
        json['hideUnwatchedEpisodeSpoilers'],
      ),
      preferredMetadataLocale: serializer.fromJson<String>(
        json['preferredMetadataLocale'],
      ),
      clientEditedAt: serializer.fromJson<int>(json['clientEditedAt']),
      serverReceivedAt: serializer.fromJson<int?>(json['serverReceivedAt']),
      serverChangeSeq: serializer.fromJson<int?>(json['serverChangeSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'localId': serializer.toJson<int>(localId),
      'accountUserId': serializer.toJson<String?>(accountUserId),
      'themeMode': serializer.toJson<String>(themeMode),
      'preferOriginalTitles': serializer.toJson<bool>(preferOriginalTitles),
      'hideUnwatchedEpisodeSpoilers': serializer.toJson<bool>(
        hideUnwatchedEpisodeSpoilers,
      ),
      'preferredMetadataLocale': serializer.toJson<String>(
        preferredMetadataLocale,
      ),
      'clientEditedAt': serializer.toJson<int>(clientEditedAt),
      'serverReceivedAt': serializer.toJson<int?>(serverReceivedAt),
      'serverChangeSeq': serializer.toJson<int?>(serverChangeSeq),
    };
  }

  UserPreferencesRow copyWith({
    int? localId,
    Value<String?> accountUserId = const Value.absent(),
    String? themeMode,
    bool? preferOriginalTitles,
    bool? hideUnwatchedEpisodeSpoilers,
    String? preferredMetadataLocale,
    int? clientEditedAt,
    Value<int?> serverReceivedAt = const Value.absent(),
    Value<int?> serverChangeSeq = const Value.absent(),
  }) => UserPreferencesRow(
    localId: localId ?? this.localId,
    accountUserId: accountUserId.present
        ? accountUserId.value
        : this.accountUserId,
    themeMode: themeMode ?? this.themeMode,
    preferOriginalTitles: preferOriginalTitles ?? this.preferOriginalTitles,
    hideUnwatchedEpisodeSpoilers:
        hideUnwatchedEpisodeSpoilers ?? this.hideUnwatchedEpisodeSpoilers,
    preferredMetadataLocale:
        preferredMetadataLocale ?? this.preferredMetadataLocale,
    clientEditedAt: clientEditedAt ?? this.clientEditedAt,
    serverReceivedAt: serverReceivedAt.present
        ? serverReceivedAt.value
        : this.serverReceivedAt,
    serverChangeSeq: serverChangeSeq.present
        ? serverChangeSeq.value
        : this.serverChangeSeq,
  );
  UserPreferencesRow copyWithCompanion(UserPreferencesTableCompanion data) {
    return UserPreferencesRow(
      localId: data.localId.present ? data.localId.value : this.localId,
      accountUserId: data.accountUserId.present
          ? data.accountUserId.value
          : this.accountUserId,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      preferOriginalTitles: data.preferOriginalTitles.present
          ? data.preferOriginalTitles.value
          : this.preferOriginalTitles,
      hideUnwatchedEpisodeSpoilers: data.hideUnwatchedEpisodeSpoilers.present
          ? data.hideUnwatchedEpisodeSpoilers.value
          : this.hideUnwatchedEpisodeSpoilers,
      preferredMetadataLocale: data.preferredMetadataLocale.present
          ? data.preferredMetadataLocale.value
          : this.preferredMetadataLocale,
      clientEditedAt: data.clientEditedAt.present
          ? data.clientEditedAt.value
          : this.clientEditedAt,
      serverReceivedAt: data.serverReceivedAt.present
          ? data.serverReceivedAt.value
          : this.serverReceivedAt,
      serverChangeSeq: data.serverChangeSeq.present
          ? data.serverChangeSeq.value
          : this.serverChangeSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesRow(')
          ..write('localId: $localId, ')
          ..write('accountUserId: $accountUserId, ')
          ..write('themeMode: $themeMode, ')
          ..write('preferOriginalTitles: $preferOriginalTitles, ')
          ..write(
            'hideUnwatchedEpisodeSpoilers: $hideUnwatchedEpisodeSpoilers, ',
          )
          ..write('preferredMetadataLocale: $preferredMetadataLocale, ')
          ..write('clientEditedAt: $clientEditedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('serverChangeSeq: $serverChangeSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    localId,
    accountUserId,
    themeMode,
    preferOriginalTitles,
    hideUnwatchedEpisodeSpoilers,
    preferredMetadataLocale,
    clientEditedAt,
    serverReceivedAt,
    serverChangeSeq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPreferencesRow &&
          other.localId == this.localId &&
          other.accountUserId == this.accountUserId &&
          other.themeMode == this.themeMode &&
          other.preferOriginalTitles == this.preferOriginalTitles &&
          other.hideUnwatchedEpisodeSpoilers ==
              this.hideUnwatchedEpisodeSpoilers &&
          other.preferredMetadataLocale == this.preferredMetadataLocale &&
          other.clientEditedAt == this.clientEditedAt &&
          other.serverReceivedAt == this.serverReceivedAt &&
          other.serverChangeSeq == this.serverChangeSeq);
}

class UserPreferencesTableCompanion
    extends UpdateCompanion<UserPreferencesRow> {
  final Value<int> localId;
  final Value<String?> accountUserId;
  final Value<String> themeMode;
  final Value<bool> preferOriginalTitles;
  final Value<bool> hideUnwatchedEpisodeSpoilers;
  final Value<String> preferredMetadataLocale;
  final Value<int> clientEditedAt;
  final Value<int?> serverReceivedAt;
  final Value<int?> serverChangeSeq;
  const UserPreferencesTableCompanion({
    this.localId = const Value.absent(),
    this.accountUserId = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.preferOriginalTitles = const Value.absent(),
    this.hideUnwatchedEpisodeSpoilers = const Value.absent(),
    this.preferredMetadataLocale = const Value.absent(),
    this.clientEditedAt = const Value.absent(),
    this.serverReceivedAt = const Value.absent(),
    this.serverChangeSeq = const Value.absent(),
  });
  UserPreferencesTableCompanion.insert({
    this.localId = const Value.absent(),
    this.accountUserId = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.preferOriginalTitles = const Value.absent(),
    this.hideUnwatchedEpisodeSpoilers = const Value.absent(),
    this.preferredMetadataLocale = const Value.absent(),
    required int clientEditedAt,
    this.serverReceivedAt = const Value.absent(),
    this.serverChangeSeq = const Value.absent(),
  }) : clientEditedAt = Value(clientEditedAt);
  static Insertable<UserPreferencesRow> custom({
    Expression<int>? localId,
    Expression<String>? accountUserId,
    Expression<String>? themeMode,
    Expression<bool>? preferOriginalTitles,
    Expression<bool>? hideUnwatchedEpisodeSpoilers,
    Expression<String>? preferredMetadataLocale,
    Expression<int>? clientEditedAt,
    Expression<int>? serverReceivedAt,
    Expression<int>? serverChangeSeq,
  }) {
    return RawValuesInsertable({
      if (localId != null) 'local_id': localId,
      if (accountUserId != null) 'account_user_id': accountUserId,
      if (themeMode != null) 'theme_mode': themeMode,
      if (preferOriginalTitles != null)
        'prefer_original_titles': preferOriginalTitles,
      if (hideUnwatchedEpisodeSpoilers != null)
        'hide_unwatched_episode_spoilers': hideUnwatchedEpisodeSpoilers,
      if (preferredMetadataLocale != null)
        'preferred_metadata_locale': preferredMetadataLocale,
      if (clientEditedAt != null) 'client_edited_at': clientEditedAt,
      if (serverReceivedAt != null) 'server_received_at': serverReceivedAt,
      if (serverChangeSeq != null) 'server_change_seq': serverChangeSeq,
    });
  }

  UserPreferencesTableCompanion copyWith({
    Value<int>? localId,
    Value<String?>? accountUserId,
    Value<String>? themeMode,
    Value<bool>? preferOriginalTitles,
    Value<bool>? hideUnwatchedEpisodeSpoilers,
    Value<String>? preferredMetadataLocale,
    Value<int>? clientEditedAt,
    Value<int?>? serverReceivedAt,
    Value<int?>? serverChangeSeq,
  }) {
    return UserPreferencesTableCompanion(
      localId: localId ?? this.localId,
      accountUserId: accountUserId ?? this.accountUserId,
      themeMode: themeMode ?? this.themeMode,
      preferOriginalTitles: preferOriginalTitles ?? this.preferOriginalTitles,
      hideUnwatchedEpisodeSpoilers:
          hideUnwatchedEpisodeSpoilers ?? this.hideUnwatchedEpisodeSpoilers,
      preferredMetadataLocale:
          preferredMetadataLocale ?? this.preferredMetadataLocale,
      clientEditedAt: clientEditedAt ?? this.clientEditedAt,
      serverReceivedAt: serverReceivedAt ?? this.serverReceivedAt,
      serverChangeSeq: serverChangeSeq ?? this.serverChangeSeq,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (localId.present) {
      map['local_id'] = Variable<int>(localId.value);
    }
    if (accountUserId.present) {
      map['account_user_id'] = Variable<String>(accountUserId.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (preferOriginalTitles.present) {
      map['prefer_original_titles'] = Variable<bool>(
        preferOriginalTitles.value,
      );
    }
    if (hideUnwatchedEpisodeSpoilers.present) {
      map['hide_unwatched_episode_spoilers'] = Variable<bool>(
        hideUnwatchedEpisodeSpoilers.value,
      );
    }
    if (preferredMetadataLocale.present) {
      map['preferred_metadata_locale'] = Variable<String>(
        preferredMetadataLocale.value,
      );
    }
    if (clientEditedAt.present) {
      map['client_edited_at'] = Variable<int>(clientEditedAt.value);
    }
    if (serverReceivedAt.present) {
      map['server_received_at'] = Variable<int>(serverReceivedAt.value);
    }
    if (serverChangeSeq.present) {
      map['server_change_seq'] = Variable<int>(serverChangeSeq.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPreferencesTableCompanion(')
          ..write('localId: $localId, ')
          ..write('accountUserId: $accountUserId, ')
          ..write('themeMode: $themeMode, ')
          ..write('preferOriginalTitles: $preferOriginalTitles, ')
          ..write(
            'hideUnwatchedEpisodeSpoilers: $hideUnwatchedEpisodeSpoilers, ',
          )
          ..write('preferredMetadataLocale: $preferredMetadataLocale, ')
          ..write('clientEditedAt: $clientEditedAt, ')
          ..write('serverReceivedAt: $serverReceivedAt, ')
          ..write('serverChangeSeq: $serverChangeSeq')
          ..write(')'))
        .toString();
  }
}

abstract class _$AfterglowDatabase extends GeneratedDatabase {
  _$AfterglowDatabase(QueryExecutor e) : super(e);
  $AfterglowDatabaseManager get managers => $AfterglowDatabaseManager(this);
  late final $MediaWorksTableTable mediaWorksTable = $MediaWorksTableTable(
    this,
  );
  late final $UserMediaEntriesTableTable userMediaEntriesTable =
      $UserMediaEntriesTableTable(this);
  late final $WatchLogsTableTable watchLogsTable = $WatchLogsTableTable(this);
  late final $UserPreferencesTableTable userPreferencesTable =
      $UserPreferencesTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    mediaWorksTable,
    userMediaEntriesTable,
    watchLogsTable,
    userPreferencesTable,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_works',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('user_media_entries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'media_works',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('watch_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$MediaWorksTableTableCreateCompanionBuilder =
    MediaWorksTableCompanion Function({
      required String id,
      required String mediaType,
      required int tmdbId,
      required String title,
      Value<String?> originalTitle,
      Value<String?> originalLanguage,
      Value<int?> releaseYear,
      Value<String?> firstAirDate,
      Value<String?> status,
      Value<int?> runtimeMinutes,
      Value<int?> seasonCount,
      Value<int?> episodeCount,
      Value<String?> posterPath,
      Value<String?> posterThumbhash,
      Value<String?> backdropPath,
      Value<String?> backdropThumbhash,
      Value<String> genresJson,
      Value<String> originCountriesJson,
      Value<String?> creatorName,
      Value<String?> synopsis,
      Value<double?> communityRating,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$MediaWorksTableTableUpdateCompanionBuilder =
    MediaWorksTableCompanion Function({
      Value<String> id,
      Value<String> mediaType,
      Value<int> tmdbId,
      Value<String> title,
      Value<String?> originalTitle,
      Value<String?> originalLanguage,
      Value<int?> releaseYear,
      Value<String?> firstAirDate,
      Value<String?> status,
      Value<int?> runtimeMinutes,
      Value<int?> seasonCount,
      Value<int?> episodeCount,
      Value<String?> posterPath,
      Value<String?> posterThumbhash,
      Value<String?> backdropPath,
      Value<String?> backdropThumbhash,
      Value<String> genresJson,
      Value<String> originCountriesJson,
      Value<String?> creatorName,
      Value<String?> synopsis,
      Value<double?> communityRating,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$MediaWorksTableTableReferences
    extends
        BaseReferences<
          _$AfterglowDatabase,
          $MediaWorksTableTable,
          MediaWorkRow
        > {
  $$MediaWorksTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $UserMediaEntriesTableTable,
    List<UserMediaEntryRow>
  >
  _userMediaEntriesTableRefsTable(_$AfterglowDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userMediaEntriesTable,
        aliasName: 'media_works__id__user_media_entries__work_id',
      );

  $$UserMediaEntriesTableTableProcessedTableManager
  get userMediaEntriesTableRefs {
    final manager = $$UserMediaEntriesTableTableTableManager(
      $_db,
      $_db.userMediaEntriesTable,
    ).filter((f) => f.workId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userMediaEntriesTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$WatchLogsTableTable, List<WatchLogRow>>
  _watchLogsTableRefsTable(_$AfterglowDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.watchLogsTable,
        aliasName: 'media_works__id__watch_logs__work_id',
      );

  $$WatchLogsTableTableProcessedTableManager get watchLogsTableRefs {
    final manager = $$WatchLogsTableTableTableManager(
      $_db,
      $_db.watchLogsTable,
    ).filter((f) => f.workId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_watchLogsTableRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MediaWorksTableTableFilterComposer
    extends Composer<_$AfterglowDatabase, $MediaWorksTableTable> {
  $$MediaWorksTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalLanguage => $composableBuilder(
    column: $table.originalLanguage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get firstAirDate => $composableBuilder(
    column: $table.firstAirDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seasonCount => $composableBuilder(
    column: $table.seasonCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterPath => $composableBuilder(
    column: $table.posterPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get posterThumbhash => $composableBuilder(
    column: $table.posterThumbhash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backdropPath => $composableBuilder(
    column: $table.backdropPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get backdropThumbhash => $composableBuilder(
    column: $table.backdropThumbhash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originCountriesJson => $composableBuilder(
    column: $table.originCountriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creatorName => $composableBuilder(
    column: $table.creatorName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get communityRating => $composableBuilder(
    column: $table.communityRating,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userMediaEntriesTableRefs(
    Expression<bool> Function($$UserMediaEntriesTableTableFilterComposer f) f,
  ) {
    final $$UserMediaEntriesTableTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userMediaEntriesTable,
          getReferencedColumn: (t) => t.workId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserMediaEntriesTableTableFilterComposer(
                $db: $db,
                $table: $db.userMediaEntriesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> watchLogsTableRefs(
    Expression<bool> Function($$WatchLogsTableTableFilterComposer f) f,
  ) {
    final $$WatchLogsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.watchLogsTable,
      getReferencedColumn: (t) => t.workId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchLogsTableTableFilterComposer(
            $db: $db,
            $table: $db.watchLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaWorksTableTableOrderingComposer
    extends Composer<_$AfterglowDatabase, $MediaWorksTableTable> {
  $$MediaWorksTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mediaType => $composableBuilder(
    column: $table.mediaType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tmdbId => $composableBuilder(
    column: $table.tmdbId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalLanguage => $composableBuilder(
    column: $table.originalLanguage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get firstAirDate => $composableBuilder(
    column: $table.firstAirDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seasonCount => $composableBuilder(
    column: $table.seasonCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterPath => $composableBuilder(
    column: $table.posterPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get posterThumbhash => $composableBuilder(
    column: $table.posterThumbhash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backdropPath => $composableBuilder(
    column: $table.backdropPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get backdropThumbhash => $composableBuilder(
    column: $table.backdropThumbhash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originCountriesJson => $composableBuilder(
    column: $table.originCountriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creatorName => $composableBuilder(
    column: $table.creatorName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get synopsis => $composableBuilder(
    column: $table.synopsis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get communityRating => $composableBuilder(
    column: $table.communityRating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MediaWorksTableTableAnnotationComposer
    extends Composer<_$AfterglowDatabase, $MediaWorksTableTable> {
  $$MediaWorksTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get mediaType =>
      $composableBuilder(column: $table.mediaType, builder: (column) => column);

  GeneratedColumn<int> get tmdbId =>
      $composableBuilder(column: $table.tmdbId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get originalTitle => $composableBuilder(
    column: $table.originalTitle,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalLanguage => $composableBuilder(
    column: $table.originalLanguage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get releaseYear => $composableBuilder(
    column: $table.releaseYear,
    builder: (column) => column,
  );

  GeneratedColumn<String> get firstAirDate => $composableBuilder(
    column: $table.firstAirDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get runtimeMinutes => $composableBuilder(
    column: $table.runtimeMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seasonCount => $composableBuilder(
    column: $table.seasonCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get episodeCount => $composableBuilder(
    column: $table.episodeCount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posterPath => $composableBuilder(
    column: $table.posterPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get posterThumbhash => $composableBuilder(
    column: $table.posterThumbhash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backdropPath => $composableBuilder(
    column: $table.backdropPath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get backdropThumbhash => $composableBuilder(
    column: $table.backdropThumbhash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get genresJson => $composableBuilder(
    column: $table.genresJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originCountriesJson => $composableBuilder(
    column: $table.originCountriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get creatorName => $composableBuilder(
    column: $table.creatorName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get synopsis =>
      $composableBuilder(column: $table.synopsis, builder: (column) => column);

  GeneratedColumn<double> get communityRating => $composableBuilder(
    column: $table.communityRating,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> userMediaEntriesTableRefs<T extends Object>(
    Expression<T> Function($$UserMediaEntriesTableTableAnnotationComposer a) f,
  ) {
    final $$UserMediaEntriesTableTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userMediaEntriesTable,
          getReferencedColumn: (t) => t.workId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserMediaEntriesTableTableAnnotationComposer(
                $db: $db,
                $table: $db.userMediaEntriesTable,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> watchLogsTableRefs<T extends Object>(
    Expression<T> Function($$WatchLogsTableTableAnnotationComposer a) f,
  ) {
    final $$WatchLogsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.watchLogsTable,
      getReferencedColumn: (t) => t.workId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$WatchLogsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.watchLogsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MediaWorksTableTableTableManager
    extends
        RootTableManager<
          _$AfterglowDatabase,
          $MediaWorksTableTable,
          MediaWorkRow,
          $$MediaWorksTableTableFilterComposer,
          $$MediaWorksTableTableOrderingComposer,
          $$MediaWorksTableTableAnnotationComposer,
          $$MediaWorksTableTableCreateCompanionBuilder,
          $$MediaWorksTableTableUpdateCompanionBuilder,
          (MediaWorkRow, $$MediaWorksTableTableReferences),
          MediaWorkRow,
          PrefetchHooks Function({
            bool userMediaEntriesTableRefs,
            bool watchLogsTableRefs,
          })
        > {
  $$MediaWorksTableTableTableManager(
    _$AfterglowDatabase db,
    $MediaWorksTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MediaWorksTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MediaWorksTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MediaWorksTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mediaType = const Value.absent(),
                Value<int> tmdbId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String?> originalTitle = const Value.absent(),
                Value<String?> originalLanguage = const Value.absent(),
                Value<int?> releaseYear = const Value.absent(),
                Value<String?> firstAirDate = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<int?> runtimeMinutes = const Value.absent(),
                Value<int?> seasonCount = const Value.absent(),
                Value<int?> episodeCount = const Value.absent(),
                Value<String?> posterPath = const Value.absent(),
                Value<String?> posterThumbhash = const Value.absent(),
                Value<String?> backdropPath = const Value.absent(),
                Value<String?> backdropThumbhash = const Value.absent(),
                Value<String> genresJson = const Value.absent(),
                Value<String> originCountriesJson = const Value.absent(),
                Value<String?> creatorName = const Value.absent(),
                Value<String?> synopsis = const Value.absent(),
                Value<double?> communityRating = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MediaWorksTableCompanion(
                id: id,
                mediaType: mediaType,
                tmdbId: tmdbId,
                title: title,
                originalTitle: originalTitle,
                originalLanguage: originalLanguage,
                releaseYear: releaseYear,
                firstAirDate: firstAirDate,
                status: status,
                runtimeMinutes: runtimeMinutes,
                seasonCount: seasonCount,
                episodeCount: episodeCount,
                posterPath: posterPath,
                posterThumbhash: posterThumbhash,
                backdropPath: backdropPath,
                backdropThumbhash: backdropThumbhash,
                genresJson: genresJson,
                originCountriesJson: originCountriesJson,
                creatorName: creatorName,
                synopsis: synopsis,
                communityRating: communityRating,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mediaType,
                required int tmdbId,
                required String title,
                Value<String?> originalTitle = const Value.absent(),
                Value<String?> originalLanguage = const Value.absent(),
                Value<int?> releaseYear = const Value.absent(),
                Value<String?> firstAirDate = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<int?> runtimeMinutes = const Value.absent(),
                Value<int?> seasonCount = const Value.absent(),
                Value<int?> episodeCount = const Value.absent(),
                Value<String?> posterPath = const Value.absent(),
                Value<String?> posterThumbhash = const Value.absent(),
                Value<String?> backdropPath = const Value.absent(),
                Value<String?> backdropThumbhash = const Value.absent(),
                Value<String> genresJson = const Value.absent(),
                Value<String> originCountriesJson = const Value.absent(),
                Value<String?> creatorName = const Value.absent(),
                Value<String?> synopsis = const Value.absent(),
                Value<double?> communityRating = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => MediaWorksTableCompanion.insert(
                id: id,
                mediaType: mediaType,
                tmdbId: tmdbId,
                title: title,
                originalTitle: originalTitle,
                originalLanguage: originalLanguage,
                releaseYear: releaseYear,
                firstAirDate: firstAirDate,
                status: status,
                runtimeMinutes: runtimeMinutes,
                seasonCount: seasonCount,
                episodeCount: episodeCount,
                posterPath: posterPath,
                posterThumbhash: posterThumbhash,
                backdropPath: backdropPath,
                backdropThumbhash: backdropThumbhash,
                genresJson: genresJson,
                originCountriesJson: originCountriesJson,
                creatorName: creatorName,
                synopsis: synopsis,
                communityRating: communityRating,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MediaWorksTableTable, MediaWorkRow>(table),
                  $$MediaWorksTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userMediaEntriesTableRefs = false,
                watchLogsTableRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userMediaEntriesTableRefs) db.userMediaEntriesTable,
                    if (watchLogsTableRefs) db.watchLogsTable,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userMediaEntriesTableRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaWorkRow,
                          $MediaWorksTableTable,
                          UserMediaEntryRow,
                          $UserMediaEntriesTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaWorksTableTableReferences
                              ._userMediaEntriesTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaWorksTableTableReferences(
                                db,
                                table,
                                p0,
                              ).userMediaEntriesTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'work_id',
                          typedResults: items,
                        ),
                      if (watchLogsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          MediaWorkRow,
                          $MediaWorksTableTable,
                          WatchLogRow,
                          $WatchLogsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$MediaWorksTableTableReferences
                              ._watchLogsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MediaWorksTableTableReferences(
                                db,
                                table,
                                p0,
                              ).watchLogsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'work_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MediaWorksTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AfterglowDatabase,
      $MediaWorksTableTable,
      MediaWorkRow,
      $$MediaWorksTableTableFilterComposer,
      $$MediaWorksTableTableOrderingComposer,
      $$MediaWorksTableTableAnnotationComposer,
      $$MediaWorksTableTableCreateCompanionBuilder,
      $$MediaWorksTableTableUpdateCompanionBuilder,
      (MediaWorkRow, $$MediaWorksTableTableReferences),
      MediaWorkRow,
      PrefetchHooks Function({
        bool userMediaEntriesTableRefs,
        bool watchLogsTableRefs,
      })
    >;
typedef $$UserMediaEntriesTableTableCreateCompanionBuilder =
    UserMediaEntriesTableCompanion Function({
      Value<int> localId,
      Value<String?> accountUserId,
      required String workId,
      Value<String?> status,
      Value<bool> isStatusAutoFromLog,
      Value<String?> statusPriorToAutoLog,
      Value<bool> isFavourite,
      Value<int?> ratingSteps,
      Value<int?> deletedAt,
      required int addedAt,
      Value<int?> completedAt,
      required int statusClientEditedAt,
      required int favouriteClientEditedAt,
      required int ratingClientEditedAt,
      Value<int?> serverReceivedAt,
      Value<int?> serverChangeSeq,
    });
typedef $$UserMediaEntriesTableTableUpdateCompanionBuilder =
    UserMediaEntriesTableCompanion Function({
      Value<int> localId,
      Value<String?> accountUserId,
      Value<String> workId,
      Value<String?> status,
      Value<bool> isStatusAutoFromLog,
      Value<String?> statusPriorToAutoLog,
      Value<bool> isFavourite,
      Value<int?> ratingSteps,
      Value<int?> deletedAt,
      Value<int> addedAt,
      Value<int?> completedAt,
      Value<int> statusClientEditedAt,
      Value<int> favouriteClientEditedAt,
      Value<int> ratingClientEditedAt,
      Value<int?> serverReceivedAt,
      Value<int?> serverChangeSeq,
    });

final class $$UserMediaEntriesTableTableReferences
    extends
        BaseReferences<
          _$AfterglowDatabase,
          $UserMediaEntriesTableTable,
          UserMediaEntryRow
        > {
  $$UserMediaEntriesTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaWorksTableTable _workIdTable(_$AfterglowDatabase db) => db
      .mediaWorksTable
      .createAlias('user_media_entries__work_id__media_works__id');

  $$MediaWorksTableTableProcessedTableManager get workId {
    final $_column = $_itemColumn<String>('work_id')!;

    final manager = $$MediaWorksTableTableTableManager(
      $_db,
      $_db.mediaWorksTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserMediaEntriesTableTableFilterComposer
    extends Composer<_$AfterglowDatabase, $UserMediaEntriesTableTable> {
  $$UserMediaEntriesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isStatusAutoFromLog => $composableBuilder(
    column: $table.isStatusAutoFromLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get statusPriorToAutoLog => $composableBuilder(
    column: $table.statusPriorToAutoLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratingSteps => $composableBuilder(
    column: $table.ratingSteps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statusClientEditedAt => $composableBuilder(
    column: $table.statusClientEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get favouriteClientEditedAt => $composableBuilder(
    column: $table.favouriteClientEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratingClientEditedAt => $composableBuilder(
    column: $table.ratingClientEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaWorksTableTableFilterComposer get workId {
    final $$MediaWorksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workId,
      referencedTable: $db.mediaWorksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaWorksTableTableFilterComposer(
            $db: $db,
            $table: $db.mediaWorksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserMediaEntriesTableTableOrderingComposer
    extends Composer<_$AfterglowDatabase, $UserMediaEntriesTableTable> {
  $$UserMediaEntriesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isStatusAutoFromLog => $composableBuilder(
    column: $table.isStatusAutoFromLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get statusPriorToAutoLog => $composableBuilder(
    column: $table.statusPriorToAutoLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratingSteps => $composableBuilder(
    column: $table.ratingSteps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get addedAt => $composableBuilder(
    column: $table.addedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statusClientEditedAt => $composableBuilder(
    column: $table.statusClientEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get favouriteClientEditedAt => $composableBuilder(
    column: $table.favouriteClientEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratingClientEditedAt => $composableBuilder(
    column: $table.ratingClientEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaWorksTableTableOrderingComposer get workId {
    final $$MediaWorksTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workId,
      referencedTable: $db.mediaWorksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaWorksTableTableOrderingComposer(
            $db: $db,
            $table: $db.mediaWorksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserMediaEntriesTableTableAnnotationComposer
    extends Composer<_$AfterglowDatabase, $UserMediaEntriesTableTable> {
  $$UserMediaEntriesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get isStatusAutoFromLog => $composableBuilder(
    column: $table.isStatusAutoFromLog,
    builder: (column) => column,
  );

  GeneratedColumn<String> get statusPriorToAutoLog => $composableBuilder(
    column: $table.statusPriorToAutoLog,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFavourite => $composableBuilder(
    column: $table.isFavourite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ratingSteps => $composableBuilder(
    column: $table.ratingSteps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get addedAt =>
      $composableBuilder(column: $table.addedAt, builder: (column) => column);

  GeneratedColumn<int> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get statusClientEditedAt => $composableBuilder(
    column: $table.statusClientEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get favouriteClientEditedAt => $composableBuilder(
    column: $table.favouriteClientEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ratingClientEditedAt => $composableBuilder(
    column: $table.ratingClientEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => column,
  );

  $$MediaWorksTableTableAnnotationComposer get workId {
    final $$MediaWorksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workId,
      referencedTable: $db.mediaWorksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaWorksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaWorksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserMediaEntriesTableTableTableManager
    extends
        RootTableManager<
          _$AfterglowDatabase,
          $UserMediaEntriesTableTable,
          UserMediaEntryRow,
          $$UserMediaEntriesTableTableFilterComposer,
          $$UserMediaEntriesTableTableOrderingComposer,
          $$UserMediaEntriesTableTableAnnotationComposer,
          $$UserMediaEntriesTableTableCreateCompanionBuilder,
          $$UserMediaEntriesTableTableUpdateCompanionBuilder,
          (UserMediaEntryRow, $$UserMediaEntriesTableTableReferences),
          UserMediaEntryRow,
          PrefetchHooks Function({bool workId})
        > {
  $$UserMediaEntriesTableTableTableManager(
    _$AfterglowDatabase db,
    $UserMediaEntriesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserMediaEntriesTableTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$UserMediaEntriesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserMediaEntriesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<String?> accountUserId = const Value.absent(),
                Value<String> workId = const Value.absent(),
                Value<String?> status = const Value.absent(),
                Value<bool> isStatusAutoFromLog = const Value.absent(),
                Value<String?> statusPriorToAutoLog = const Value.absent(),
                Value<bool> isFavourite = const Value.absent(),
                Value<int?> ratingSteps = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> addedAt = const Value.absent(),
                Value<int?> completedAt = const Value.absent(),
                Value<int> statusClientEditedAt = const Value.absent(),
                Value<int> favouriteClientEditedAt = const Value.absent(),
                Value<int> ratingClientEditedAt = const Value.absent(),
                Value<int?> serverReceivedAt = const Value.absent(),
                Value<int?> serverChangeSeq = const Value.absent(),
              }) => UserMediaEntriesTableCompanion(
                localId: localId,
                accountUserId: accountUserId,
                workId: workId,
                status: status,
                isStatusAutoFromLog: isStatusAutoFromLog,
                statusPriorToAutoLog: statusPriorToAutoLog,
                isFavourite: isFavourite,
                ratingSteps: ratingSteps,
                deletedAt: deletedAt,
                addedAt: addedAt,
                completedAt: completedAt,
                statusClientEditedAt: statusClientEditedAt,
                favouriteClientEditedAt: favouriteClientEditedAt,
                ratingClientEditedAt: ratingClientEditedAt,
                serverReceivedAt: serverReceivedAt,
                serverChangeSeq: serverChangeSeq,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<String?> accountUserId = const Value.absent(),
                required String workId,
                Value<String?> status = const Value.absent(),
                Value<bool> isStatusAutoFromLog = const Value.absent(),
                Value<String?> statusPriorToAutoLog = const Value.absent(),
                Value<bool> isFavourite = const Value.absent(),
                Value<int?> ratingSteps = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required int addedAt,
                Value<int?> completedAt = const Value.absent(),
                required int statusClientEditedAt,
                required int favouriteClientEditedAt,
                required int ratingClientEditedAt,
                Value<int?> serverReceivedAt = const Value.absent(),
                Value<int?> serverChangeSeq = const Value.absent(),
              }) => UserMediaEntriesTableCompanion.insert(
                localId: localId,
                accountUserId: accountUserId,
                workId: workId,
                status: status,
                isStatusAutoFromLog: isStatusAutoFromLog,
                statusPriorToAutoLog: statusPriorToAutoLog,
                isFavourite: isFavourite,
                ratingSteps: ratingSteps,
                deletedAt: deletedAt,
                addedAt: addedAt,
                completedAt: completedAt,
                statusClientEditedAt: statusClientEditedAt,
                favouriteClientEditedAt: favouriteClientEditedAt,
                ratingClientEditedAt: ratingClientEditedAt,
                serverReceivedAt: serverReceivedAt,
                serverChangeSeq: serverChangeSeq,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserMediaEntriesTableTable, UserMediaEntryRow>(
                    table,
                  ),
                  $$UserMediaEntriesTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workId,
                        referencedTable: $$UserMediaEntriesTableTableReferences
                            ._workIdTable(db),
                        referencedColumn: $$UserMediaEntriesTableTableReferences
                            ._workIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserMediaEntriesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AfterglowDatabase,
      $UserMediaEntriesTableTable,
      UserMediaEntryRow,
      $$UserMediaEntriesTableTableFilterComposer,
      $$UserMediaEntriesTableTableOrderingComposer,
      $$UserMediaEntriesTableTableAnnotationComposer,
      $$UserMediaEntriesTableTableCreateCompanionBuilder,
      $$UserMediaEntriesTableTableUpdateCompanionBuilder,
      (UserMediaEntryRow, $$UserMediaEntriesTableTableReferences),
      UserMediaEntryRow,
      PrefetchHooks Function({bool workId})
    >;
typedef $$WatchLogsTableTableCreateCompanionBuilder =
    WatchLogsTableCompanion Function({
      required String id,
      Value<String?> accountUserId,
      required String workId,
      Value<String?> episodeId,
      required String datePrecision,
      Value<int?> watchedYear,
      Value<int?> watchedMonth,
      Value<int?> watchedDay,
      Value<bool?> isRewatchOverride,
      Value<int?> ratingStepsAtLog,
      Value<int?> deletedAt,
      required int createdAt,
      required int clientEditedAt,
      Value<int?> serverReceivedAt,
      Value<int?> serverChangeSeq,
      Value<int> rowid,
    });
typedef $$WatchLogsTableTableUpdateCompanionBuilder =
    WatchLogsTableCompanion Function({
      Value<String> id,
      Value<String?> accountUserId,
      Value<String> workId,
      Value<String?> episodeId,
      Value<String> datePrecision,
      Value<int?> watchedYear,
      Value<int?> watchedMonth,
      Value<int?> watchedDay,
      Value<bool?> isRewatchOverride,
      Value<int?> ratingStepsAtLog,
      Value<int?> deletedAt,
      Value<int> createdAt,
      Value<int> clientEditedAt,
      Value<int?> serverReceivedAt,
      Value<int?> serverChangeSeq,
      Value<int> rowid,
    });

final class $$WatchLogsTableTableReferences
    extends
        BaseReferences<_$AfterglowDatabase, $WatchLogsTableTable, WatchLogRow> {
  $$WatchLogsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MediaWorksTableTable _workIdTable(_$AfterglowDatabase db) =>
      db.mediaWorksTable.createAlias('watch_logs__work_id__media_works__id');

  $$MediaWorksTableTableProcessedTableManager get workId {
    final $_column = $_itemColumn<String>('work_id')!;

    final manager = $$MediaWorksTableTableTableManager(
      $_db,
      $_db.mediaWorksTable,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_workIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$WatchLogsTableTableFilterComposer
    extends Composer<_$AfterglowDatabase, $WatchLogsTableTable> {
  $$WatchLogsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get watchedYear => $composableBuilder(
    column: $table.watchedYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get watchedMonth => $composableBuilder(
    column: $table.watchedMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get watchedDay => $composableBuilder(
    column: $table.watchedDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRewatchOverride => $composableBuilder(
    column: $table.isRewatchOverride,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratingStepsAtLog => $composableBuilder(
    column: $table.ratingStepsAtLog,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientEditedAt => $composableBuilder(
    column: $table.clientEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => ColumnFilters(column),
  );

  $$MediaWorksTableTableFilterComposer get workId {
    final $$MediaWorksTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workId,
      referencedTable: $db.mediaWorksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaWorksTableTableFilterComposer(
            $db: $db,
            $table: $db.mediaWorksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchLogsTableTableOrderingComposer
    extends Composer<_$AfterglowDatabase, $WatchLogsTableTable> {
  $$WatchLogsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get episodeId => $composableBuilder(
    column: $table.episodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get watchedYear => $composableBuilder(
    column: $table.watchedYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get watchedMonth => $composableBuilder(
    column: $table.watchedMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get watchedDay => $composableBuilder(
    column: $table.watchedDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRewatchOverride => $composableBuilder(
    column: $table.isRewatchOverride,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratingStepsAtLog => $composableBuilder(
    column: $table.ratingStepsAtLog,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientEditedAt => $composableBuilder(
    column: $table.clientEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => ColumnOrderings(column),
  );

  $$MediaWorksTableTableOrderingComposer get workId {
    final $$MediaWorksTableTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workId,
      referencedTable: $db.mediaWorksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaWorksTableTableOrderingComposer(
            $db: $db,
            $table: $db.mediaWorksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchLogsTableTableAnnotationComposer
    extends Composer<_$AfterglowDatabase, $WatchLogsTableTable> {
  $$WatchLogsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get episodeId =>
      $composableBuilder(column: $table.episodeId, builder: (column) => column);

  GeneratedColumn<String> get datePrecision => $composableBuilder(
    column: $table.datePrecision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get watchedYear => $composableBuilder(
    column: $table.watchedYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get watchedMonth => $composableBuilder(
    column: $table.watchedMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get watchedDay => $composableBuilder(
    column: $table.watchedDay,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isRewatchOverride => $composableBuilder(
    column: $table.isRewatchOverride,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ratingStepsAtLog => $composableBuilder(
    column: $table.ratingStepsAtLog,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get clientEditedAt => $composableBuilder(
    column: $table.clientEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => column,
  );

  $$MediaWorksTableTableAnnotationComposer get workId {
    final $$MediaWorksTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.workId,
      referencedTable: $db.mediaWorksTable,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MediaWorksTableTableAnnotationComposer(
            $db: $db,
            $table: $db.mediaWorksTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$WatchLogsTableTableTableManager
    extends
        RootTableManager<
          _$AfterglowDatabase,
          $WatchLogsTableTable,
          WatchLogRow,
          $$WatchLogsTableTableFilterComposer,
          $$WatchLogsTableTableOrderingComposer,
          $$WatchLogsTableTableAnnotationComposer,
          $$WatchLogsTableTableCreateCompanionBuilder,
          $$WatchLogsTableTableUpdateCompanionBuilder,
          (WatchLogRow, $$WatchLogsTableTableReferences),
          WatchLogRow,
          PrefetchHooks Function({bool workId})
        > {
  $$WatchLogsTableTableTableManager(
    _$AfterglowDatabase db,
    $WatchLogsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WatchLogsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WatchLogsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WatchLogsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> accountUserId = const Value.absent(),
                Value<String> workId = const Value.absent(),
                Value<String?> episodeId = const Value.absent(),
                Value<String> datePrecision = const Value.absent(),
                Value<int?> watchedYear = const Value.absent(),
                Value<int?> watchedMonth = const Value.absent(),
                Value<int?> watchedDay = const Value.absent(),
                Value<bool?> isRewatchOverride = const Value.absent(),
                Value<int?> ratingStepsAtLog = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> clientEditedAt = const Value.absent(),
                Value<int?> serverReceivedAt = const Value.absent(),
                Value<int?> serverChangeSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchLogsTableCompanion(
                id: id,
                accountUserId: accountUserId,
                workId: workId,
                episodeId: episodeId,
                datePrecision: datePrecision,
                watchedYear: watchedYear,
                watchedMonth: watchedMonth,
                watchedDay: watchedDay,
                isRewatchOverride: isRewatchOverride,
                ratingStepsAtLog: ratingStepsAtLog,
                deletedAt: deletedAt,
                createdAt: createdAt,
                clientEditedAt: clientEditedAt,
                serverReceivedAt: serverReceivedAt,
                serverChangeSeq: serverChangeSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> accountUserId = const Value.absent(),
                required String workId,
                Value<String?> episodeId = const Value.absent(),
                required String datePrecision,
                Value<int?> watchedYear = const Value.absent(),
                Value<int?> watchedMonth = const Value.absent(),
                Value<int?> watchedDay = const Value.absent(),
                Value<bool?> isRewatchOverride = const Value.absent(),
                Value<int?> ratingStepsAtLog = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                required int createdAt,
                required int clientEditedAt,
                Value<int?> serverReceivedAt = const Value.absent(),
                Value<int?> serverChangeSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WatchLogsTableCompanion.insert(
                id: id,
                accountUserId: accountUserId,
                workId: workId,
                episodeId: episodeId,
                datePrecision: datePrecision,
                watchedYear: watchedYear,
                watchedMonth: watchedMonth,
                watchedDay: watchedDay,
                isRewatchOverride: isRewatchOverride,
                ratingStepsAtLog: ratingStepsAtLog,
                deletedAt: deletedAt,
                createdAt: createdAt,
                clientEditedAt: clientEditedAt,
                serverReceivedAt: serverReceivedAt,
                serverChangeSeq: serverChangeSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WatchLogsTableTable, WatchLogRow>(table),
                  $$WatchLogsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({workId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (workId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.workId,
                        referencedTable: $$WatchLogsTableTableReferences
                            ._workIdTable(db),
                        referencedColumn: $$WatchLogsTableTableReferences
                            ._workIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$WatchLogsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AfterglowDatabase,
      $WatchLogsTableTable,
      WatchLogRow,
      $$WatchLogsTableTableFilterComposer,
      $$WatchLogsTableTableOrderingComposer,
      $$WatchLogsTableTableAnnotationComposer,
      $$WatchLogsTableTableCreateCompanionBuilder,
      $$WatchLogsTableTableUpdateCompanionBuilder,
      (WatchLogRow, $$WatchLogsTableTableReferences),
      WatchLogRow,
      PrefetchHooks Function({bool workId})
    >;
typedef $$UserPreferencesTableTableCreateCompanionBuilder =
    UserPreferencesTableCompanion Function({
      Value<int> localId,
      Value<String?> accountUserId,
      Value<String> themeMode,
      Value<bool> preferOriginalTitles,
      Value<bool> hideUnwatchedEpisodeSpoilers,
      Value<String> preferredMetadataLocale,
      required int clientEditedAt,
      Value<int?> serverReceivedAt,
      Value<int?> serverChangeSeq,
    });
typedef $$UserPreferencesTableTableUpdateCompanionBuilder =
    UserPreferencesTableCompanion Function({
      Value<int> localId,
      Value<String?> accountUserId,
      Value<String> themeMode,
      Value<bool> preferOriginalTitles,
      Value<bool> hideUnwatchedEpisodeSpoilers,
      Value<String> preferredMetadataLocale,
      Value<int> clientEditedAt,
      Value<int?> serverReceivedAt,
      Value<int?> serverChangeSeq,
    });

class $$UserPreferencesTableTableFilterComposer
    extends Composer<_$AfterglowDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get preferOriginalTitles => $composableBuilder(
    column: $table.preferOriginalTitles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hideUnwatchedEpisodeSpoilers => $composableBuilder(
    column: $table.hideUnwatchedEpisodeSpoilers,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferredMetadataLocale => $composableBuilder(
    column: $table.preferredMetadataLocale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clientEditedAt => $composableBuilder(
    column: $table.clientEditedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserPreferencesTableTableOrderingComposer
    extends Composer<_$AfterglowDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get localId => $composableBuilder(
    column: $table.localId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get preferOriginalTitles => $composableBuilder(
    column: $table.preferOriginalTitles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hideUnwatchedEpisodeSpoilers => $composableBuilder(
    column: $table.hideUnwatchedEpisodeSpoilers,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferredMetadataLocale => $composableBuilder(
    column: $table.preferredMetadataLocale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clientEditedAt => $composableBuilder(
    column: $table.clientEditedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserPreferencesTableTableAnnotationComposer
    extends Composer<_$AfterglowDatabase, $UserPreferencesTableTable> {
  $$UserPreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get localId =>
      $composableBuilder(column: $table.localId, builder: (column) => column);

  GeneratedColumn<String> get accountUserId => $composableBuilder(
    column: $table.accountUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<bool> get preferOriginalTitles => $composableBuilder(
    column: $table.preferOriginalTitles,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hideUnwatchedEpisodeSpoilers => $composableBuilder(
    column: $table.hideUnwatchedEpisodeSpoilers,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferredMetadataLocale => $composableBuilder(
    column: $table.preferredMetadataLocale,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clientEditedAt => $composableBuilder(
    column: $table.clientEditedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverReceivedAt => $composableBuilder(
    column: $table.serverReceivedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serverChangeSeq => $composableBuilder(
    column: $table.serverChangeSeq,
    builder: (column) => column,
  );
}

class $$UserPreferencesTableTableTableManager
    extends
        RootTableManager<
          _$AfterglowDatabase,
          $UserPreferencesTableTable,
          UserPreferencesRow,
          $$UserPreferencesTableTableFilterComposer,
          $$UserPreferencesTableTableOrderingComposer,
          $$UserPreferencesTableTableAnnotationComposer,
          $$UserPreferencesTableTableCreateCompanionBuilder,
          $$UserPreferencesTableTableUpdateCompanionBuilder,
          (
            UserPreferencesRow,
            BaseReferences<
              _$AfterglowDatabase,
              $UserPreferencesTableTable,
              UserPreferencesRow
            >,
          ),
          UserPreferencesRow,
          PrefetchHooks Function()
        > {
  $$UserPreferencesTableTableTableManager(
    _$AfterglowDatabase db,
    $UserPreferencesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPreferencesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPreferencesTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserPreferencesTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<String?> accountUserId = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> preferOriginalTitles = const Value.absent(),
                Value<bool> hideUnwatchedEpisodeSpoilers = const Value.absent(),
                Value<String> preferredMetadataLocale = const Value.absent(),
                Value<int> clientEditedAt = const Value.absent(),
                Value<int?> serverReceivedAt = const Value.absent(),
                Value<int?> serverChangeSeq = const Value.absent(),
              }) => UserPreferencesTableCompanion(
                localId: localId,
                accountUserId: accountUserId,
                themeMode: themeMode,
                preferOriginalTitles: preferOriginalTitles,
                hideUnwatchedEpisodeSpoilers: hideUnwatchedEpisodeSpoilers,
                preferredMetadataLocale: preferredMetadataLocale,
                clientEditedAt: clientEditedAt,
                serverReceivedAt: serverReceivedAt,
                serverChangeSeq: serverChangeSeq,
              ),
          createCompanionCallback:
              ({
                Value<int> localId = const Value.absent(),
                Value<String?> accountUserId = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<bool> preferOriginalTitles = const Value.absent(),
                Value<bool> hideUnwatchedEpisodeSpoilers = const Value.absent(),
                Value<String> preferredMetadataLocale = const Value.absent(),
                required int clientEditedAt,
                Value<int?> serverReceivedAt = const Value.absent(),
                Value<int?> serverChangeSeq = const Value.absent(),
              }) => UserPreferencesTableCompanion.insert(
                localId: localId,
                accountUserId: accountUserId,
                themeMode: themeMode,
                preferOriginalTitles: preferOriginalTitles,
                hideUnwatchedEpisodeSpoilers: hideUnwatchedEpisodeSpoilers,
                preferredMetadataLocale: preferredMetadataLocale,
                clientEditedAt: clientEditedAt,
                serverReceivedAt: serverReceivedAt,
                serverChangeSeq: serverChangeSeq,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserPreferencesTableTable, UserPreferencesRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AfterglowDatabase,
                    $UserPreferencesTableTable,
                    UserPreferencesRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserPreferencesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AfterglowDatabase,
      $UserPreferencesTableTable,
      UserPreferencesRow,
      $$UserPreferencesTableTableFilterComposer,
      $$UserPreferencesTableTableOrderingComposer,
      $$UserPreferencesTableTableAnnotationComposer,
      $$UserPreferencesTableTableCreateCompanionBuilder,
      $$UserPreferencesTableTableUpdateCompanionBuilder,
      (
        UserPreferencesRow,
        BaseReferences<
          _$AfterglowDatabase,
          $UserPreferencesTableTable,
          UserPreferencesRow
        >,
      ),
      UserPreferencesRow,
      PrefetchHooks Function()
    >;

class $AfterglowDatabaseManager {
  final _$AfterglowDatabase _db;
  $AfterglowDatabaseManager(this._db);
  $$MediaWorksTableTableTableManager get mediaWorksTable =>
      $$MediaWorksTableTableTableManager(_db, _db.mediaWorksTable);
  $$UserMediaEntriesTableTableTableManager get userMediaEntriesTable =>
      $$UserMediaEntriesTableTableTableManager(_db, _db.userMediaEntriesTable);
  $$WatchLogsTableTableTableManager get watchLogsTable =>
      $$WatchLogsTableTableTableManager(_db, _db.watchLogsTable);
  $$UserPreferencesTableTableTableManager get userPreferencesTable =>
      $$UserPreferencesTableTableTableManager(_db, _db.userPreferencesTable);
}
