import 'dart:ui' show Tristate;

import 'package:afterglow/app/afterglow_app.dart';
import 'package:afterglow/core/application/database_providers.dart';
import 'package:afterglow/core/data/database/afterglow_database.dart';
import 'package:afterglow/core/data/repositories/drift_library_repository.dart';
import 'package:afterglow/core/domain/domain.dart';
import 'package:afterglow/design_system/design_system.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show CustomSemanticsAction;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/load_test_fonts.dart';

Future<void> _disposeTestApp(WidgetTester tester, AfterglowDatabase db) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
  await db.close();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _pumpApp(
  WidgetTester tester,
  AfterglowDatabase db, {
  Size size = const Size(412, 920),
  DateTime? fixedToday,
}) async {
  tester.view.devicePixelRatio = 2.0;
  tester.view.physicalSize = Size(size.width * 2.0, size.height * 2.0);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        afterglowDatabaseProvider.overrideWithValue(db),
        if (fixedToday != null)
          currentLocalDateBuilderProvider.overrideWithValue(() => fixedToday),
      ],
      child: const AfterglowApp(),
    ),
  );
  await tester.pump(const Duration(milliseconds: 250));
  await tester.pumpAndSettle();
}

List<String> _extractCustomActionLabels(WidgetTester tester, Finder poster) {
  final Finder semFinder = find.descendant(
    of: poster,
    matching: find.byWidgetPredicate(
      (Widget w) =>
          w is Semantics &&
          w.properties.customSemanticsActions != null &&
          w.properties.customSemanticsActions!.isNotEmpty,
    ),
  );
  final Semantics semWidget = tester.widget<Semantics>(semFinder.first);
  return semWidget.properties.customSemanticsActions!.keys
      .map((CustomSemanticsAction a) => a.label ?? '')
      .toList();
}

Future<TrackedMediaItem> _readItemInWidgetTest(
  WidgetTester tester,
  DriftLibraryRepository repo,
  String workId,
) async {
  final TrackedMediaItem? item = await tester.runAsync<TrackedMediaItem?>(
    () => repo.watchTrackedItem(workId).first,
  );
  return item!;
}

void main() {
  const String duneId = '018f0000-0000-7000-8000-000000000001';
  const String severanceId = '018f0000-0000-7000-8000-000000000004';
  const String frierenId = '018f0000-0000-7000-8000-000000000005';
  const String spiritedAwayId = '018f0000-0000-7000-8000-000000000012';

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    await loadAfterglowTestFonts();
  });

  group('Milestone 2.1 UI, Interaction, Accessibility & Journey Regressions', () {
    testWidgets(
      'H-1: HalfStarScrubber continuous drag previews locally and commits final rating once on release, surviving back/reopen',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        final DriftLibraryRepository repo = DriftLibraryRepository(db);
        try {
          await _pumpApp(tester, db);

          // Open Dune: Part Two detail tracking screen
          await tester.tap(find.text('Dune: Part Two').first);
          await tester.pumpAndSettle();

          final Finder scrubberTrack = find
              .descendant(
                of: find.byType(HalfStarScrubber),
                matching: find.byType(GestureDetector),
              )
              .first;
          expect(scrubberTrack, findsOneWidget);

          final Rect rect = tester.getRect(scrubberTrack);
          // Start drag at ~1.0★ (18% width), scrub across 2.5★ -> 4.5★ (86% width) before lifting finger
          final TestGesture gesture = await tester.startGesture(
            Offset(rect.left + rect.width * 0.18, rect.center.dy),
          );
          await tester.pump(const Duration(milliseconds: 20));
          await gesture.moveTo(
            Offset(rect.left + rect.width * 0.50, rect.center.dy),
          );
          await tester.pump(const Duration(milliseconds: 20));

          // While finger is still down, SQLite should NOT have been spammed yet
          final TrackedMediaItem midDrag = await _readItemInWidgetTest(
            tester,
            repo,
            duneId,
          );
          expect(midDrag.personalRating, isNull);

          // Scrub to ~4.5★ (86% width -> step 9) and lift finger to commit
          await gesture.moveTo(
            Offset(rect.left + rect.width * 0.86, rect.center.dy),
          );
          await tester.pump(const Duration(milliseconds: 20));
          await gesture.up();
          await tester.pumpAndSettle();

          final TrackedMediaItem committed = await _readItemInWidgetTest(
            tester,
            repo,
            duneId,
          );
          expect(
            committed.personalRating,
            equals(HalfStarRating.fromStars(4.5)),
          );
          expect(find.text('Rated "Dune: Part Two" 4.5★'), findsOneWidget);

          // Navigate back to Home and reopen Dune: Part Two -> 4.5★ persists cleanly
          await tester.tap(find.bySemanticsLabel('Back'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Dune: Part Two').first);
          await tester.pumpAndSettle();
          expect(find.text('4.5'), findsWidgets);

          // Clear rating via explicit Clear pill
          await tester.tap(find.text('Clear'));
          await tester.pumpAndSettle();
          final TrackedMediaItem cleared = await _readItemInWidgetTest(
            tester,
            repo,
            duneId,
          );
          expect(cleared.personalRating, isNull);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'H-2 & M-6: Remove from Collection leaves Personal Library while preserving Viewing Logs & Undo, and Detail QuickActionSheet hides duplicate History & Details',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        final DriftLibraryRepository repo = DriftLibraryRepository(db);
        try {
          await tester.runAsync(() async {
            await repo.logViewing(
              workId: duneId,
              watchDate: FlexibleWatchDate.yearOnly(year: 2024),
              rating: HalfStarRating.fromStars(5.0),
            );
          });
          await _pumpApp(tester, db);

          // Navigate to Library where Dune: Part Two is visible at top of grid
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();

          // 1. Open QuickActionSheet from Library PosterCard -> 'History & Details' IS shown (M-6)
          await tester.longPress(find.text('Dune: Part Two'));
          await tester.pumpAndSettle();
          expect(find.text('History & Details'), findsOneWidget);
          await tester.tap(find.text('History & Details'));
          await tester.pumpAndSettle();

          // 2. Open QuickActionSheet from TitleTrackingScreen -> 'History & Details' is HIDDEN (M-6)
          await tester.tap(find.bySemanticsLabel('More tracking options'));
          await tester.pumpAndSettle();
          expect(find.text('History & Details'), findsNothing);
          expect(find.text('Remove from Collection'), findsOneWidget);

          // Remove from Collection -> preserves viewing log!
          await tester.tap(find.text('Remove from Collection'));
          await tester.pumpAndSettle();
          expect(
            find.text('Removed "Dune: Part Two" from Collection'),
            findsOneWidget,
          );

          // Navigate back to Library: Collection (0) with preserved Viewing Logs (1)!
          await tester.tap(find.bySemanticsLabel('Back'));
          await tester.pumpAndSettle();

          expect(find.text('Collection (0)'), findsOneWidget);
          expect(find.text('Viewing Logs (1)'), findsOneWidget);
          expect(
            find.text('No titles in your active Collection'),
            findsOneWidget,
          );

          // Tap Undo on the 5s floating banner -> restores Collection (1)
          await tester.tap(find.text('Undo'));
          await tester.pumpAndSettle();
          expect(find.text('Collection (1)'), findsOneWidget);

          // Viewing Logs tab still shows the 2024 viewing log intact
          await tester.tap(find.text('Viewing Logs (1)'));
          await tester.pumpAndSettle();
          expect(find.text('Dune: Part Two'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'H-3: Logging a viewing on a TV series sets Watching (never Completed), renders zero fake 50% progress bar on Home, and stays excluded from Completed filter',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        final DriftLibraryRepository repo = DriftLibraryRepository(db);
        try {
          await tester.runAsync(() => repo.toggleWatchlist(severanceId));
          await _pumpApp(tester, db);

          // Navigate to Watchlist and tap truthful TV check button on Severance
          await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
          await tester.pumpAndSettle();
          await tester.tap(find.bySemanticsLabel('Log viewing for Severance'));
          await tester.pumpAndSettle();

          // WatchLogSheet shows truthful TV transition chip, never 'Move Watchlist -> Completed'
          expect(find.text('Move Watchlist → Watching'), findsOneWidget);
          expect(find.text('Move Watchlist → Completed'), findsNothing);
          await tester.tap(find.text('Save Viewing'));
          await tester.pumpAndSettle();

          // Return to Home: 'Currently watching' rail shows Severance with 'Watching' badge and NO FractionallySizedBox fake progress bar!
          await tester.tap(find.bySemanticsLabel('Home, tab 1 of 4'));
          await tester.pumpAndSettle();
          expect(find.text('Currently watching'), findsOneWidget);
          final Finder landscapeCard = find.byType(LandscapeMediaCard);
          expect(landscapeCard, findsOneWidget);
          expect(
            find.descendant(
              of: landscapeCard,
              matching: find.byType(FractionallySizedBox),
            ),
            findsNothing,
          );

          // Check Library: Severance appears under Watching, NOT Completed
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Completed'));
          await tester.pumpAndSettle();
          expect(find.text('Severance'), findsNothing);

          await tester.tap(find.text('Watching'));
          await tester.pumpAndSettle();
          expect(find.text('Severance'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'M-1 & M-2: PosterCard corner hit target meets 48x48dp, exposes truthful semantics, and opens QuickActionSheet instead of overwriting Completed status',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        final DriftLibraryRepository repo = DriftLibraryRepository(db);
        try {
          await tester.runAsync(() async {
            await repo.logViewing(
              workId: duneId,
              watchDate: FlexibleWatchDate.yearOnly(year: 2024),
              rating: HalfStarRating.fromStars(4.5),
            );
            await repo.toggleWatchlist(severanceId);
          });

          await _pumpApp(tester, db);
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();

          // 1. Corner hit target on PosterCard is >= 48x48dp (M-1)
          final Finder duneCornerHit = find.byKey(
            const ValueKey<String>('poster_corner_hit_Dune: Part Two'),
          );
          expect(duneCornerHit, findsOneWidget);
          final Size hitSize = tester.getSize(duneCornerHit);
          expect(hitSize.width, greaterThanOrEqualTo(48.0));
          expect(hitSize.height, greaterThanOrEqualTo(48.0));

          // 2. CustomSemanticsAction labels reflect actual status (M-2)
          final Finder dunePoster = find
              .ancestor(of: duneCornerHit, matching: find.byType(PosterCard))
              .first;
          expect(
            _extractCustomActionLabels(tester, dunePoster),
            contains('Tracking options, currently Completed'),
          );

          final Finder sevCornerHit = find.byKey(
            const ValueKey<String>('poster_corner_hit_Severance'),
          );
          final Finder sevPoster = find
              .ancestor(of: sevCornerHit, matching: find.byType(PosterCard))
              .first;
          expect(
            _extractCustomActionLabels(tester, sevPoster),
            contains('Remove from Watchlist'),
          );

          // 3. Tapping the green ✓ badge on Completed Dune opens QuickActionSheet instead of overwriting status to Watchlist!
          await tester.tap(duneCornerHit);
          await tester.pumpAndSettle();
          expect(find.text('Collection status'), findsOneWidget);

          final TrackedMediaItem stillCompleted = await _readItemInWidgetTest(
            tester,
            repo,
            duneId,
          );
          expect(stillCompleted.isCompleted, isTrue);
          expect(stillCompleted.isOnWatchlist, isFalse);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'M-5 (Leap-Day Clamping): WatchLogSheet disables future steppers on 29 Feb 2024 and clamps Day 29 -> Day 28 on non-leap year',
      (WidgetTester tester) async {
        final SemanticsHandle semanticsHandle = tester.ensureSemantics();
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        try {
          await _pumpApp(tester, db, fixedToday: DateTime(2024, 2, 29));

          // Open Dune: Part Two -> Log Viewing
          await tester.tap(find.text('Dune: Part Two').first);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Log a Viewing').first);
          await tester.pumpAndSettle();

          expect(find.text('Day 29'), findsOneWidget);
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Next Watched day'))
                .flagsCollection
                .isEnabled,
            Tristate.isFalse,
          );
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Next Watched month'))
                .flagsCollection
                .isEnabled,
            Tristate.isFalse,
          );
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Next Watched year'))
                .flagsCollection
                .isEnabled,
            Tristate.isFalse,
          );

          // Decrement year from 2024 (leap) to 2023 (non-leap): Day 29 clamps to Day 28!
          await tester.tap(find.bySemanticsLabel('Previous Watched year'));
          await tester.pumpAndSettle();
          expect(find.text('Day 28'), findsOneWidget);
          expect(find.text('28 Feb 2023'), findsOneWidget);
        } finally {
          semanticsHandle.dispose();
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'M-5 (Month & Year / Year Only): WatchLogSheet blocks future months & years on 15 Apr 2026 and saves interactive Month & Year precision',
      (WidgetTester tester) async {
        final SemanticsHandle semanticsHandle = tester.ensureSemantics();
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        final DriftLibraryRepository repo = DriftLibraryRepository(
          db,
          localDateClock: () => DateTime(2026, 4, 15),
        );
        try {
          await _pumpApp(tester, db, fixedToday: DateTime(2026, 4, 15));

          await tester.tap(find.text('Dune: Part Two').first);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Log a Viewing').first);
          await tester.pumpAndSettle();

          // Switch to Month & Year: May..Dec 2026 must be disabled
          await tester.tap(find.text('Month & Year'));
          await tester.pumpAndSettle();
          expect(find.text('April 2026'), findsOneWidget);
          await tester.tap(find.text('Dec'), warnIfMissed: false);
          await tester.pumpAndSettle();
          expect(find.text('April 2026'), findsOneWidget);

          // Switch to Year Only: Next year (2027) must be disabled
          await tester.tap(find.text('Year Only'));
          await tester.pumpAndSettle();
          expect(
            tester
                .getSemantics(find.bySemanticsLabel('Next Watched year'))
                .flagsCollection
                .isEnabled,
            Tristate.isFalse,
          );

          // Switch back to Month & Year, step back to 2024, select March, and save!
          await tester.tap(find.text('Month & Year'));
          await tester.pumpAndSettle();
          await tester.tap(find.bySemanticsLabel('Previous Watched year'));
          await tester.pumpAndSettle();
          await tester.tap(find.bySemanticsLabel('Previous Watched year'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Mar'));
          await tester.pumpAndSettle();
          expect(find.text('March 2024'), findsOneWidget);

          await tester.tap(find.text('Save Viewing'));
          await tester.pumpAndSettle();

          final TrackedMediaItem savedDune = await _readItemInWidgetTest(
            tester,
            repo,
            duneId,
          );
          expect(savedDune.watchCount, 1);
          expect(
            savedDune.watchLogs.single.log.watchDate,
            equals(FlexibleWatchDate.yearMonth(year: 2024, month: 3)),
          );
        } finally {
          semanticsHandle.dispose();
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'M-4, L-1, L-2 & L-4: Anime filter parity, Watchlist/Library layout & sort switches, Theme switching, Original-language titles, and clean Profile',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        final DriftLibraryRepository repo = DriftLibraryRepository(db);
        try {
          await tester.runAsync(() async {
            await repo.toggleWatchlist(duneId);
            await repo.toggleWatchlist(frierenId);
            await repo.toggleWatchlist(spiritedAwayId);
            await repo.setPersonalRating(
              spiritedAwayId,
              HalfStarRating.fromStars(5.0),
            );
            await repo.setPersonalRating(duneId, HalfStarRating.fromStars(4.0));
          });

          await _pumpApp(tester, db);

          // 1. Watchlist: Anime filter + List <-> Poster Grid toggle (M-4 & L-4)
          await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Anime'));
          await tester.pumpAndSettle();
          expect(find.text('Spirited Away'), findsOneWidget);
          expect(find.text("Frieren: Beyond Journey's End"), findsOneWidget);
          expect(find.text('Dune: Part Two'), findsNothing);

          await tester.tap(
            find.bySemanticsLabel('Switch Watchlist to poster grid'),
          );
          await tester.pumpAndSettle();
          expect(find.byType(PosterCard), findsNWidgets(2));

          // 2. Library: Anime filter, Grid <-> List toggle, and Sort sheet (M-4 & L-4)
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Anime'));
          await tester.pumpAndSettle();
          expect(find.text('2 titles'), findsOneWidget);

          await tester.tap(find.text('All Media'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Sort: Recent'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Top Rated'));
          await tester.pumpAndSettle();
          expect(find.text('Sort: Top Rated'), findsOneWidget);

          await tester.tap(
            find.bySemanticsLabel('Switch Library to detailed list view'),
          );
          await tester.pumpAndSettle();
          expect(
            find.bySemanticsLabel('Switch Library to poster grid view'),
            findsOneWidget,
          );

          // 3. Profile: Dormant spoiler toggle absent (L-2), Theme toggle, & Original-language titles (L-4)
          await tester.tap(find.byType(AfterglowAvatarButton));
          await tester.pumpAndSettle();
          expect(find.text('Veil unwatched episode spoilers'), findsNothing);

          await tester.tap(find.text('Daylight Iris'));
          await tester.pumpAndSettle();
          final ThemeData lightTheme = Theme.of(
            tester.element(find.byType(Scaffold).last),
          );
          expect(lightTheme.brightness, Brightness.light);

          await tester.tap(find.text('Original-language titles'));
          await tester.pumpAndSettle();

          // Return to Library and verify Frieren renders its Japanese original title!
          await tester.tap(find.bySemanticsLabel('Back'));
          await tester.pumpAndSettle();
          expect(find.text('葬送のフリーレン'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );
  });
}
