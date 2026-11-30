import 'dart:math';

import 'package:afterglow/core/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HalfStarRating domain invariants', () {
    test('maps integer steps 1..10 <-> 0.5..5.0 stars without float drift', () {
      for (int step = 1; step <= 10; step++) {
        final HalfStarRating rating = HalfStarRating.fromSteps(step);
        expect(rating.steps, step);
        expect(rating.stars, step / 2.0);
        expect(HalfStarRating.fromStars(step / 2.0), equals(rating));
      }

      expect(HalfStarRating.fromSteps(1).displayLabel, '0.5');
      expect(HalfStarRating.fromSteps(1).accessibleLabel, '0.5 of 5 stars');
      expect(HalfStarRating.fromSteps(9).displayLabel, '4.5');
      expect(HalfStarRating.fromSteps(9).accessibleLabel, '4.5 of 5 stars');
      expect(HalfStarRating.fromSteps(10).displayLabel, '5.0');
      expect(HalfStarRating.fromSteps(10).accessibleLabel, '5 of 5 stars');
    });

    test('rejects out-of-range steps and non-half-star floats', () {
      expect(
        () => HalfStarRating.fromSteps(0),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => HalfStarRating.fromSteps(11),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => HalfStarRating.fromStars(0.0),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => HalfStarRating.fromStars(5.5),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => HalfStarRating.fromStars(3.3),
        throwsA(isA<DomainValidationException>()),
      );
      expect(HalfStarRating.tryFromSteps(null), isNull);
      expect(HalfStarRating.tryFromSteps(0), isNull);
    });

    test('increment and decrementOrClear step cleanly by 0.5 stars', () {
      final HalfStarRating min = HalfStarRating.fromSteps(1);
      expect(min.decrementOrClear(), isNull);
      expect(min.decrementClamped(), equals(min));
      expect(min.increment(), equals(HalfStarRating.fromSteps(2)));

      final HalfStarRating max = HalfStarRating.fromSteps(10);
      expect(max.increment(), equals(max));
      expect(max.decrementOrClear(), equals(HalfStarRating.fromSteps(9)));
    });
  });

  group('FlexibleWatchDate non-fabricated historical dates', () {
    test('constructs all 4 precisions without fabricating calendar fields', () {
      final FlexibleWatchDate exact = FlexibleWatchDate.exactDay(
        year: 2026,
        month: 11,
        day: 29,
      );
      expect(exact.precision, WatchDatePrecision.exactDay);
      expect(exact.year, 2026);
      expect(exact.month, 11);
      expect(exact.day, 29);
      expect(exact.formatHuman(), '29 Nov 2026');

      final FlexibleWatchDate ym = FlexibleWatchDate.yearMonth(
        year: 2024,
        month: 11,
      );
      expect(ym.precision, WatchDatePrecision.yearMonth);
      expect(ym.year, 2024);
      expect(ym.month, 11);
      expect(ym.day, isNull);
      expect(ym.formatHuman(), 'November 2024');

      final FlexibleWatchDate yOnly = FlexibleWatchDate.yearOnly(year: 2019);
      expect(yOnly.precision, WatchDatePrecision.yearOnly);
      expect(yOnly.year, 2019);
      expect(yOnly.month, isNull);
      expect(yOnly.day, isNull);
      expect(yOnly.formatHuman(), '2019');

      const FlexibleWatchDate past = FlexibleWatchDate.unknownPast();
      expect(past.precision, WatchDatePrecision.unknownPast);
      expect(past.year, isNull);
      expect(past.month, isNull);
      expect(past.day, isNull);
      expect(past.formatHuman(), 'Watched in the past');
    });

    test('validates leap years, days-per-month, and precision nullability', () {
      // Valid leap days
      expect(FlexibleWatchDate.exactDay(year: 2024, month: 2, day: 29).day, 29);
      expect(FlexibleWatchDate.exactDay(year: 2000, month: 2, day: 29).day, 29);

      // Invalid calendar dates
      expect(
        () => FlexibleWatchDate.exactDay(year: 2023, month: 2, day: 29),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => FlexibleWatchDate.exactDay(year: 1900, month: 2, day: 29),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => FlexibleWatchDate.exactDay(year: 2024, month: 4, day: 31),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => FlexibleWatchDate.yearOnly(year: 1887),
        throwsA(isA<DomainValidationException>()),
      );

      // Mismatched precision components
      expect(
        () => FlexibleWatchDate.validated(
          precision: WatchDatePrecision.yearOnly,
          year: 2020,
          month: 1,
        ),
        throwsA(isA<DomainValidationException>()),
      );
      expect(
        () => FlexibleWatchDate.validated(
          precision: WatchDatePrecision.unknownPast,
          year: 2020,
        ),
        throwsA(isA<DomainValidationException>()),
      );
    });

    test('orders mixed-precision dates chronologically without mutation', () {
      final List<FlexibleWatchDate> shuffled = <FlexibleWatchDate>[
        FlexibleWatchDate.exactDay(year: 2026, month: 11, day: 29),
        FlexibleWatchDate.yearOnly(year: 2024),
        const FlexibleWatchDate.unknownPast(),
        FlexibleWatchDate.exactDay(year: 2024, month: 3, day: 15),
        FlexibleWatchDate.yearOnly(year: 2019),
        FlexibleWatchDate.yearMonth(year: 2024, month: 3),
      ];

      shuffled.sort(
        (FlexibleWatchDate a, FlexibleWatchDate b) =>
            a.compareChronologicallyTo(b),
      );

      expect(
        shuffled.map((FlexibleWatchDate d) => d.formatHuman()).toList(),
        <String>[
          'Watched in the past',
          '2019',
          '2024',
          'March 2024',
          '15 Mar 2024',
          '29 Nov 2026',
        ],
      );
    });
  });

  group('UuidV7 & WatchHistoryPolicy rewatch derivation', () {
    test('UuidV7 generates RFC 9562 version-7 canonical 36-char UUIDs', () {
      final Random rng = Random(42);
      final String first = UuidV7.generate(
        now: DateTime.utc(2026, 11, 29, 10, 0, 0),
        random: rng,
      );
      final String second = UuidV7.generate(
        now: DateTime.utc(2026, 11, 29, 10, 0, 1),
        random: rng,
      );

      expect(UuidV7.isValidUuid(first), isTrue);
      expect(UuidV7.isValidUuid(second), isTrue);
      expect(first[14], '7');
      expect(<String>['8', '9', 'a', 'b'], contains(first[19]));
      expect(first.compareTo(second), lessThan(0));
    });

    test('WatchHistoryPolicy derives viewing numbers, rewatches, and ignores tombstones', () {
      final List<WatchLog> raw = <WatchLog>[
        WatchLog(
          id: '018f0000-0000-7000-8000-000000000103',
          workId: 'w1',
          watchDate: FlexibleWatchDate.exactDay(year: 2026, month: 11, day: 29),
          ratingAtLog: HalfStarRating.fromStars(5.0),
          createdAtMs: 3000,
          clientEditedAtMs: 3000,
        ),
        WatchLog(
          id: '018f0000-0000-7000-8000-000000000101',
          workId: 'w1',
          watchDate: FlexibleWatchDate.yearOnly(year: 2021),
          ratingAtLog: HalfStarRating.fromStars(4.5),
          createdAtMs: 1000,
          clientEditedAtMs: 1000,
        ),
        // Soft-deleted log must be excluded
        WatchLog(
          id: '018f0000-0000-7000-8000-000000000102',
          workId: 'w1',
          watchDate: FlexibleWatchDate.yearMonth(year: 2023, month: 6),
          deletedAtMs: 2500,
          createdAtMs: 2000,
          clientEditedAtMs: 2500,
        ),
      ];

      final List<ResolvedWatchLog> resolved = WatchHistoryPolicy.resolveForWork(
        raw,
      );
      expect(resolved, hasLength(2));
      // Newest-first for timeline display:
      expect(resolved.first.viewingNumber, 2);
      expect(resolved.first.isRewatch, isTrue);
      expect(resolved.first.log.watchDate.formatHuman(), '29 Nov 2026');

      expect(resolved.last.viewingNumber, 1);
      expect(resolved.last.isRewatch, isFalse);
      expect(resolved.last.log.watchDate.formatHuman(), '2021');
    });

    test('WatchHistoryPolicy honours manual rewatch override on first logged viewing', () {
      final List<ResolvedWatchLog> resolved = WatchHistoryPolicy.resolveForWork(
        <WatchLog>[
          const WatchLog(
            id: '018f0000-0000-7000-8000-000000000201',
            workId: 'w1',
            watchDate: FlexibleWatchDate.unknownPast(),
            isRewatchOverride: true,
            createdAtMs: 1000,
            clientEditedAtMs: 1000,
          ),
        ],
      );
      expect(resolved.single.viewingNumber, 1);
      expect(resolved.single.isRewatch, isTrue);
    });
  });

  group('MediaWork original-title and duration helpers', () {
    test(
      'resolves primary and secondary titles based on preferOriginalTitles',
      () {
        const MediaWork frieren = MediaWork(
          id: '018f0000-0000-7000-8000-000000000005',
          mediaType: MediaType.tv,
          tmdbId: 209867,
          title: "Frieren: Beyond Journey's End",
          originalTitle: '葬送のフリーレン',
          originalLanguage: 'ja',
          genres: <String>['Anime', 'Fantasy'],
          episodeCount: 28,
          updatedAtMs: 1,
        );

        expect(
          frieren.primaryTitle(preferOriginalTitles: false),
          "Frieren: Beyond Journey's End",
        );
        expect(frieren.secondaryTitle(preferOriginalTitles: false), '葬送のフリーレン');
        expect(frieren.primaryTitle(preferOriginalTitles: true), '葬送のフリーレン');
        expect(
          frieren.secondaryTitle(preferOriginalTitles: true),
          "Frieren: Beyond Journey's End",
        );
        expect(frieren.isAnime, isTrue);
        expect(frieren.formattedDuration, '28 Eps');
      },
    );

    test('MediaCategoryFilter matches movies, series, and anime consistently across films and TV (M-4)', () {
      const MediaWork liveMovie = MediaWork(
        id: '018f0000-0000-7000-8000-000000000001',
        mediaType: MediaType.movie,
        tmdbId: 693134,
        title: 'Dune: Part Two',
        genres: <String>['Sci-Fi'],
        updatedAtMs: 1,
      );
      const MediaWork animeFilm = MediaWork(
        id: '018f0000-0000-7000-8000-000000000012',
        mediaType: MediaType.movie,
        tmdbId: 129,
        title: 'Spirited Away',
        originalLanguage: 'ja',
        genres: <String>['Anime', 'Animation'],
        updatedAtMs: 1,
      );
      const MediaWork animeSeries = MediaWork(
        id: '018f0000-0000-7000-8000-000000000005',
        mediaType: MediaType.tv,
        tmdbId: 209867,
        title: 'Frieren',
        originalLanguage: 'ja',
        genres: <String>['Anime', 'Fantasy'],
        updatedAtMs: 1,
      );

      expect(MediaCategoryFilter.movies.matches(liveMovie), isTrue);
      expect(MediaCategoryFilter.movies.matches(animeFilm), isTrue);
      expect(MediaCategoryFilter.movies.matches(animeSeries), isFalse);

      expect(MediaCategoryFilter.series.matches(animeSeries), isTrue);
      expect(MediaCategoryFilter.series.matches(animeFilm), isFalse);

      expect(MediaCategoryFilter.anime.matches(animeFilm), isTrue);
      expect(MediaCategoryFilter.anime.matches(animeSeries), isTrue);
      expect(MediaCategoryFilter.anime.matches(liveMovie), isFalse);
    });
  });

  group('Milestone 2.1 Future-Date Validation & Collection Independence', () {
    test('ensureNotInFuture accepts today and past dates and rejects tomorrow, next month, and next year (M-5)', () {
      final DateTime ref = DateTime(2026, 4, 15);

      // Today, past month, current year, and unknown_past are valid
      FlexibleWatchDate.exactDay(
        year: 2026,
        month: 4,
        day: 15,
      ).ensureNotInFuture(ref);
      FlexibleWatchDate.yearMonth(year: 2026, month: 4).ensureNotInFuture(ref);
      FlexibleWatchDate.yearOnly(year: 2026).ensureNotInFuture(ref);
      const FlexibleWatchDate.unknownPast().ensureNotInFuture(ref);

      // Tomorrow rejected
      expect(
        () => FlexibleWatchDate.exactDay(
          year: 2026,
          month: 4,
          day: 16,
        ).ensureNotInFuture(ref),
        throwsA(isA<DomainValidationException>()),
      );
      // Next month rejected
      expect(
        () => FlexibleWatchDate.yearMonth(
          year: 2026,
          month: 5,
        ).ensureNotInFuture(ref),
        throwsA(isA<DomainValidationException>()),
      );
      // Next year rejected
      expect(
        () => FlexibleWatchDate.yearOnly(year: 2027).ensureNotInFuture(ref),
        throwsA(isA<DomainValidationException>()),
      );
    });

    test('TrackedMediaItem separates active Collection membership from Viewing History and avoids false TV completion (H-2 & H-3)', () {
      const MediaWork tvWork = MediaWork(
        id: '018f0000-0000-7000-8000-000000000004',
        mediaType: MediaType.tv,
        tmdbId: 95396,
        title: 'Severance',
        updatedAtMs: 1,
      );
      final ResolvedWatchLog log = ResolvedWatchLog(
        log: WatchLog(
          id: '018f0000-0000-7000-8000-000000000301',
          workId: tvWork.id,
          watchDate: FlexibleWatchDate.yearOnly(year: 2025),
          createdAtMs: 100,
          clientEditedAtMs: 100,
        ),
        viewingNumber: 1,
        isRewatch: false,
      );

      // Soft-deleted entry + active watch log -> NOT in active Collection, HAS viewing history, NOT completed TV!
      final TrackedMediaItem uncollectedWithHistory = TrackedMediaItem(
        work: tvWork,
        entry: UserMediaEntry(
          workId: tvWork.id,
          deletedAtMs: 200,
          addedAtMs: 100,
          statusClientEditedAtMs: 200,
          favouriteClientEditedAtMs: 200,
          ratingClientEditedAtMs: 200,
        ),
        watchLogs: <ResolvedWatchLog>[log],
      );

      expect(uncollectedWithHistory.isInCollection, isFalse);
      expect(uncollectedWithHistory.hasTrackingEntry, isFalse);
      expect(uncollectedWithHistory.hasViewingHistory, isTrue);
      expect(uncollectedWithHistory.hasAnyPersonalActivity, isTrue);
      expect(uncollectedWithHistory.hasBeenWatched, isFalse);
    });
  });
}
