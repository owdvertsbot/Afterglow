import 'package:afterglow/app/afterglow_app.dart';
import 'package:afterglow/core/application/database_providers.dart';
import 'package:afterglow/core/data/database/afterglow_database.dart';
import 'package:afterglow/core/data/repositories/drift_library_repository.dart';
import 'package:afterglow/core/data/repositories/drift_preferences_repository.dart';
import 'package:afterglow/core/domain/domain.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/load_test_fonts.dart';

Future<AfterglowDatabase> _buildPopulatedTestDb({
  AppThemePreference theme = AppThemePreference.dark,
  bool populate = true,
}) async {
  final AfterglowDatabase db = AfterglowDatabase(
    executor: NativeDatabase.memory(),
  );
  final DriftPreferencesRepository prefs = DriftPreferencesRepository(db);
  await prefs.setThemePreference(theme);

  if (populate) {
    final DriftLibraryRepository repo = DriftLibraryRepository(db);
    // Queue Watchlist items (including one rewatch queue item!)
    await repo.logViewing(
      workId: '018f0000-0000-7000-8000-000000000008', // Blade Runner 2049
      watchDate: FlexibleWatchDate.yearOnly(year: 2018),
      rating: HalfStarRating.fromStars(4.5),
    );
    await repo.toggleWatchlist('018f0000-0000-7000-8000-000000000008');
    await repo.toggleWatchlist(
      '018f0000-0000-7000-8000-000000000004',
    ); // Severance
    await repo.toggleWatchlist('018f0000-0000-7000-8000-000000000003'); // EEAAO

    // Completed + Rewatch + Favourite + Half-Star Ratings in Library
    await repo.logViewing(
      workId: '018f0000-0000-7000-8000-000000000001', // Dune: Part Two
      watchDate: FlexibleWatchDate.yearMonth(year: 2024, month: 3),
      rating: HalfStarRating.fromStars(4.5),
    );
    await repo.logViewing(
      workId: '018f0000-0000-7000-8000-000000000001',
      watchDate: FlexibleWatchDate.exactDay(year: 2026, month: 11, day: 28),
      rating: HalfStarRating.fromStars(5.0),
    );
    await repo.toggleFavourite('018f0000-0000-7000-8000-000000000001');

    await repo.logViewing(
      workId: '018f0000-0000-7000-8000-000000000012', // Spirited Away
      watchDate: const FlexibleWatchDate.unknownPast(),
      rating: HalfStarRating.fromStars(5.0),
      isRewatchOverride: true,
    );
    await repo.toggleFavourite('018f0000-0000-7000-8000-000000000012');

    await repo.setTrackingStatus(
      '018f0000-0000-7000-8000-000000000005', // Frieren
      TrackingStatus.watching,
    );
    await repo.setPersonalRating(
      '018f0000-0000-7000-8000-000000000005',
      HalfStarRating.fromStars(4.5),
    );
  }
  return db;
}

Future<void> _pumpM2GoldenApp(
  WidgetTester tester,
  AfterglowDatabase db, {
  Size logicalSize = const Size(412, 920),
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(
    logicalSize.width * 2.0,
    logicalSize.height * 2.0,
  );
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        afterglowDatabaseProvider.overrideWithValue(db),
        currentLocalDateBuilderProvider.overrideWithValue(
          () => DateTime(2026, 11, 30),
        ),
      ],
      child: const AfterglowApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 250));
  final BuildContext context = tester.element(find.byType(Scaffold).first);
  await precacheShowcaseArtwork(tester, context);
  await tester.pumpAndSettle();
}

Future<void> _disposeGoldenApp(
  WidgetTester tester,
  AfterglowDatabase db,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await db.close();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

void main() {
  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await loadAfterglowTestFonts();
  });

  group('Milestone 2 Retina Phone Golden & Visual Verification Suite', () {
    testWidgets('1. Watchlist Tonight Queue — Night Premiere (Dark) 412x920', (
      WidgetTester tester,
    ) async {
      final AfterglowDatabase db = await _buildPopulatedTestDb();
      try {
        await _pumpM2GoldenApp(tester, db);
        await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
        await tester.pump();
        final BuildContext context = tester.element(
          find.byType(Scaffold).first,
        );
        await precacheShowcaseArtwork(tester, context);
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(AfterglowApp),
          matchesGoldenFile('goldens/m2_01_watchlist_queue_dark.png'),
        );
      } finally {
        await _disposeGoldenApp(tester, db);
      }
    });

    testWidgets(
      '2. Watchlist Empty + Popular Starters — Daylight Iris (Light) 412x920',
      (WidgetTester tester) async {
        final AfterglowDatabase db = await _buildPopulatedTestDb(
          theme: AppThemePreference.light,
          populate: false,
        );
        try {
          await _pumpM2GoldenApp(tester, db);
          await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
          await tester.pump();
          final BuildContext context = tester.element(
            find.byType(Scaffold).first,
          );
          await precacheShowcaseArtwork(tester, context);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(AfterglowApp),
            matchesGoldenFile('goldens/m2_02_watchlist_empty_light.png'),
          );
        } finally {
          await _disposeGoldenApp(tester, db);
        }
      },
    );

    testWidgets(
      '3. Personal Library Collection & Viewing Logs — Night Premiere 412x920',
      (WidgetTester tester) async {
        final AfterglowDatabase db = await _buildPopulatedTestDb();
        try {
          await _pumpM2GoldenApp(tester, db);
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pump();
          final BuildContext context = tester.element(
            find.byType(Scaffold).first,
          );
          await precacheShowcaseArtwork(tester, context);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(AfterglowApp),
            matchesGoldenFile('goldens/m2_03_library_collection_dark.png'),
          );

          await tester.tap(find.textContaining('Viewing Logs'));
          await tester.pump();
          await precacheShowcaseArtwork(tester, context);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(AfterglowApp),
            matchesGoldenFile('goldens/m2_04_library_viewing_logs_dark.png'),
          );
        } finally {
          await _disposeGoldenApp(tester, db);
        }
      },
    );

    testWidgets(
      '4. Title Tracking Detail & WatchLogSheet — Night Premiere 412x980',
      (WidgetTester tester) async {
        final AfterglowDatabase db = await _buildPopulatedTestDb();
        try {
          await _pumpM2GoldenApp(tester, db, logicalSize: const Size(412, 980));
          await tester.tap(find.text('Dune: Part Two').first);
          await tester.pumpAndSettle();
          final BuildContext context = tester.element(
            find.byType(Scaffold).first,
          );
          await precacheShowcaseArtwork(tester, context);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(AfterglowApp),
            matchesGoldenFile('goldens/m2_05_title_tracking_detail_dark.png'),
          );

          await tester.tap(find.text('Log Rewatch'));
          await tester.pumpAndSettle();
          await precacheShowcaseArtwork(tester, context);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(AfterglowApp),
            matchesGoldenFile('goldens/m2_06_watch_log_sheet_dark.png'),
          );
        } finally {
          await _disposeGoldenApp(tester, db);
        }
      },
    );

    testWidgets(
      '5. Personal Library Collection — Daylight Iris (Light) 412x920',
      (WidgetTester tester) async {
        final AfterglowDatabase db = await _buildPopulatedTestDb(
          theme: AppThemePreference.light,
        );
        try {
          await _pumpM2GoldenApp(tester, db);
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pump();
          final BuildContext context = tester.element(
            find.byType(Scaffold).first,
          );
          await precacheShowcaseArtwork(tester, context);
          await tester.pumpAndSettle();

          await expectLater(
            find.byType(AfterglowApp),
            matchesGoldenFile('goldens/m2_07_library_collection_light.png'),
          );
        } finally {
          await _disposeGoldenApp(tester, db);
        }
      },
    );
  });
}
