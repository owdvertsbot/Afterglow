import 'package:afterglow/app/afterglow_app.dart';
import 'package:afterglow/core/application/database_providers.dart';
import 'package:afterglow/core/data/database/afterglow_database.dart';
import 'package:afterglow/core/data/repositories/drift_catalogue_repository.dart';
import 'package:afterglow/core/data/repositories/drift_library_repository.dart';
import 'package:afterglow/core/domain/domain.dart';
import 'package:afterglow/design_system/design_system.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/load_test_fonts.dart';

class _FailingLibraryRepository implements LibraryRepository {
  static const StorageFailure _err = StorageFailure(
    userMessage: 'Local storage is temporarily unavailable on this device.',
    debugCause: 'simulated_sqlite_io_err',
  );

  @override
  Stream<List<TrackedMediaItem>> watchPersonalLibraryItems() =>
      Stream<List<TrackedMediaItem>>.error(_err);

  @override
  Stream<List<WatchDiaryItem>> watchViewingDiary() =>
      Stream<List<WatchDiaryItem>>.error(_err);

  @override
  Stream<Map<String, PersonalWorkOverlay>> watchTrackedOverlayMap() =>
      Stream<Map<String, PersonalWorkOverlay>>.error(_err);

  @override
  Stream<List<TrackedMediaItem>> watchTrackedCatalogue() =>
      Stream<List<TrackedMediaItem>>.error(_err);

  @override
  Stream<TrackedMediaItem?> watchTrackedItem(String workId) =>
      Stream<TrackedMediaItem?>.error(
        const StorageFailure(userMessage: 'Could not read this title locally.'),
      );

  @override
  Future<WatchLog?> deleteViewingLog(String logId) =>
      Future<WatchLog?>.error(const StorageFailure(userMessage: 'Failed'));

  @override
  Future<DeletedWatchLogUndo?> deleteViewingLogWithReconciliation(
    String logId,
  ) => Future<DeletedWatchLogUndo?>.error(
    const StorageFailure(userMessage: 'Failed'),
  );

  @override
  Future<WatchLog> logViewing({
    required String workId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? rating,
    bool updateOverallRating = true,
    bool? isRewatchOverride,
    bool markCompletedIfQueued = true,
  }) => Future<WatchLog>.error(const StorageFailure(userMessage: 'Failed'));

  @override
  Future<EntryUndoSnapshot> removeFromLibrary(String workId) =>
      Future<EntryUndoSnapshot>.error(
        const StorageFailure(userMessage: 'Failed'),
      );

  @override
  Future<EntryUndoSnapshot> removeFromWatchlist(String workId) =>
      Future<EntryUndoSnapshot>.error(
        const StorageFailure(userMessage: 'Failed'),
      );

  @override
  Future<void> restoreEntrySnapshot(EntryUndoSnapshot snapshot) async {}

  @override
  Future<void> restoreViewingLog(String logId) async {}

  @override
  Future<void> restoreDeletedWatchLog(DeletedWatchLogUndo undo) async {}

  @override
  Future<void> setPersonalRating(String workId, HalfStarRating? rating) async {}

  @override
  Future<void> setTrackingStatus(String workId, TrackingStatus? status) async {}

  @override
  Future<bool> toggleFavourite(String workId) async => false;

  @override
  Future<({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})>
  toggleWatchlist(String workId) =>
      Future<({bool addedToWatchlist, EntryUndoSnapshot undoSnapshot})>.error(
        const StorageFailure(userMessage: 'Failed'),
      );

  @override
  Future<WatchLog> updateViewingLog({
    required String logId,
    required FlexibleWatchDate watchDate,
    HalfStarRating? ratingAtLog,
    bool? isRewatchOverride,
    bool syncOverallRating = false,
  }) => Future<WatchLog>.error(const StorageFailure(userMessage: 'Failed'));
}

Future<void> _disposeTestApp(WidgetTester tester, AfterglowDatabase db) async {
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

  group('HalfStarScrubber Touch, Keyboard & Accessibility Semantics', () {
    testWidgets(
      'supports drag scrubbing, half-star tap, re-tap clear, explicit Clear pill, keyboard arrows, and slider semantics (>= 48x48dp)',
      (WidgetTester tester) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        final FocusNode focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        try {
          HalfStarRating? current;
          await tester.pumpWidget(
            StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
                return MaterialApp(
                  theme: AfterglowTheme.dark(),
                  home: Scaffold(
                    body: Align(
                      alignment: Alignment.topLeft,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: HalfStarScrubber(
                          focusNode: focusNode,
                          rating: current,
                          semanticLabel: 'Personal rating for Dune',
                          onChanged: (HalfStarRating? next) {
                            setModalState(() => current = next);
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          );
          await tester.pump();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          expect(
            find.bySemanticsLabel('Personal rating for Dune'),
            findsOneWidget,
          );

          // 1. Horizontal drag across scrubber sets 4.5★ / 5.0★ smoothly
          final Finder scrubberFinder = find.byType(HalfStarScrubber);
          final Offset leftEdge =
              tester.getTopLeft(scrubberFinder) + const Offset(20, 24);
          await tester.dragFrom(leftEdge, const Offset(155, 0));
          await tester.pumpAndSettle();
          expect(current, isNotNull);
          expect(current!.steps, greaterThanOrEqualTo(7));

          // 2. Explicit Clear button resets rating to null
          await tester.tap(find.text('Clear'));
          await tester.pumpAndSettle();
          expect(current, isNull);

          // 3. Tap left half of star 1 (0.5★), then re-tap exact same half-star to clear
          await tester.tapAt(leftEdge);
          await tester.pump();
          expect(current, equals(HalfStarRating.fromSteps(1)));

          await tester.tapAt(leftEdge);
          await tester.pump();
          expect(current, isNull);

          // 4. Keyboard navigation (ArrowRight -> 0.5★ -> 1.0★, Backspace -> null)
          focusNode.requestFocus();
          await tester.pump();
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
          expect(current, equals(HalfStarRating.fromSteps(1)));
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
          await tester.pump();
          expect(current, equals(HalfStarRating.fromSteps(2)));
          await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
          await tester.pump();
          expect(current, isNull);
        } finally {
          semantics.dispose();
        }
      },
    );
  });

  group('Milestone 2 End-to-End User Journeys, Rapid Taps & UX States', () {
    testWidgets(
      'Watchlist empty -> add -> runtime sort -> swipe-left remove -> 5s Undo -> Log Viewing -> Rewatch -> Edit -> Delete flow',
      (WidgetTester tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(412, 920);
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [afterglowDatabaseProvider.overrideWithValue(db)],
              child: const AfterglowApp(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pumpAndSettle();

          // 1. Navigate to Watchlist -> welcoming empty state is shown
          await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
          await tester.pumpAndSettle();
          expect(find.text('Your tonight queue is wide open'), findsOneWidget);
          expect(find.text('Popular starters'), findsOneWidget);

          // 2. Navigate to Home and save Dune: Part Two to Watchlist from Spotlight
          await tester.tap(find.bySemanticsLabel('Home, tab 1 of 4'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Watchlist').first);
          await tester.pump(const Duration(milliseconds: 250));
          expect(find.text('In Watchlist'), findsOneWidget);

          // Also bookmark Severance via Search
          await tester.tap(find.bySemanticsLabel('Search, tab 2 of 4'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.bySemanticsLabel('Save Severance to Watchlist'),
          );
          await tester.pump(const Duration(milliseconds: 250));

          // 3. Return to Watchlist -> both items queued, test Shortest Runtime sort
          await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
          await tester.pumpAndSettle();
          expect(find.text('Queued to watch (2)'), findsOneWidget);

          await tester.tap(find.text('Shortest'));
          await tester.pumpAndSettle();
          // Severance (50m eps) appears above Dune: Part Two (2h 46m)
          final double severanceY = tester
              .getTopLeft(find.text('Severance'))
              .dy;
          final double duneY = tester
              .getTopLeft(find.text('Dune: Part Two'))
              .dy;
          expect(severanceY, lessThan(duneY));

          // 4. Swipe-left on Severance to remove + tap 5s Undo to restore!
          await tester.drag(
            find.byKey(
              const ValueKey<String>(
                'watchlist_swipe_018f0000-0000-7000-8000-000000000004',
              ),
            ),
            const Offset(-420, 0),
          );
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 350));
          expect(find.text('Queued to watch (1)'), findsOneWidget);
          expect(find.text('Undo'), findsOneWidget);

          await tester.tap(find.text('Undo'));
          await tester.pump(const Duration(milliseconds: 300));
          await tester.pumpAndSettle();
          expect(find.text('Queued to watch (2)'), findsOneWidget);

          // 5. Tap Dune: Part Two to open TitleTrackingScreen (/work/:id)
          await tester.tap(find.text('Dune: Part Two'));
          await tester.pumpAndSettle();
          expect(find.text('Tracking & History'), findsOneWidget);
          expect(find.text('Your status & rating'), findsOneWidget);
          expect(find.text('No viewings logged yet'), findsOneWidget);

          // 6. Log 1st Viewing as 'Year Only' (2024) using above-the-fold CTA
          await tester.tap(find.text('Log a Viewing').first);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Year Only'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('2024 (Release)'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Save Viewing'));
          await tester.pumpAndSettle();

          // Dune moved automatically from Watchlist -> Completed and shows Viewing #1!
          expect(find.text('Viewing history (1)'), findsOneWidget);
          expect(find.text('VIEWING #1'), findsOneWidget);

          // 7. Log 2nd Viewing -> Rewatch!
          await tester.tap(find.text('Log Rewatch'));
          await tester.pumpAndSettle();
          expect(find.text('REWATCH · VIEWING #2'), findsOneWidget);
          await tester.tap(find.text('Save Viewing'));
          await tester.pumpAndSettle();

          expect(find.text('Viewing history (2)'), findsOneWidget);
          expect(find.text('REWATCH · #2'), findsOneWidget);

          // 8. Edit the 2024 viewing log to 'Watched in Past' + Delete & Undo!
          final Finder edit2024 = find.bySemanticsLabel(
            'Edit viewing log 2024 for Dune: Part Two',
          );
          await Scrollable.ensureVisible(
            tester.element(edit2024),
            alignment: 0.4,
          );
          await tester.pumpAndSettle();
          await tester.tap(edit2024);
          await tester.pumpAndSettle();
          await tester.tap(find.text('Watched in Past'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Save Changes'));
          await tester.pumpAndSettle();
          expect(find.text('Watched in the past'), findsOneWidget);

          final Finder deletePast = find.bySemanticsLabel(
            'Delete viewing log Watched in the past for Dune: Part Two',
          );
          await Scrollable.ensureVisible(
            tester.element(deletePast),
            alignment: 0.4,
          );
          await tester.pumpAndSettle();
          await tester.tap(deletePast);
          await tester.pumpAndSettle();
          expect(find.text('Viewing history (1)'), findsOneWidget);
          expect(find.text('Undo'), findsOneWidget);

          await tester.tap(find.text('Undo'));
          await tester.pumpAndSettle();
          expect(find.text('Viewing history (2)'), findsOneWidget);

          // 9. Navigate back to Watchlist -> Dune moved to Completed so only 1 left in Watchlist!
          await tester.tap(find.bySemanticsLabel('Back'));
          await tester.pumpAndSettle();
          expect(find.text('Queued to watch (1)'), findsOneWidget);

          // 10. Navigate to Library -> verify both Collection and Viewing Logs tabs!
          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();
          expect(find.text('Collection (2)'), findsOneWidget);
          expect(find.text('Viewing Logs (2)'), findsOneWidget);

          await tester.tap(find.text('Viewing Logs (2)'));
          await tester.pumpAndSettle();
          expect(find.text('Viewing diary (2)'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'handles rapid repeated taps, long titles, missing artwork, calm error recovery, and 200% text scaling on compact 360x640 screens without overflow or SQL jargon',
      (WidgetTester tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(() {
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const String longWorkId = '018f0000-0000-7000-8000-000000000999';
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        try {
          final DriftCatalogueRepository catRepo = DriftCatalogueRepository(db);
          await catRepo.upsertWork(
            const MediaWork(
              id: longWorkId,
              mediaType: MediaType.movie,
              tmdbId: 999999,
              title: 'Dr. Strangelove or: How I Learned to Stop Worrying and Love the Bomb — Restored Archival Premiere Edition',
              originalTitle: '博士の異常な愛情 または私は如何にして心配するのを止めて水爆を愛するようになったか',
              releaseYear: 1964,
              runtimeMinutes: 95,
              posterPath: null,
              backdropPath: null,
              genres: <String>['Satire', 'Comedy'],
              updatedAtMs: 999999,
            ),
          );
          final DriftLibraryRepository libRepo = DriftLibraryRepository(db);
          await libRepo.toggleWatchlist(longWorkId);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [afterglowDatabaseProvider.overrideWithValue(db)],
              child: const AfterglowApp(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          // Rapid repeated taps on Home Spotlight Watchlist CTA
          final Finder watchlistCta = find.text('Watchlist').first;
          for (int i = 0; i < 5; i++) {
            await tester.tap(watchlistCta, warnIfMissed: false);
          }
          await tester.pump(const Duration(milliseconds: 300));
          expect(tester.takeException(), isNull);

          // Walk Search, Watchlist (with missing-art long title!), Library, and Profile at 200% text scale on 360x640!
          await tester.tap(find.bySemanticsLabel('Search, tab 2 of 4'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.textContaining('Dr. Strangelove'), findsWidgets);

          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);

          await tester.tap(find.bySemanticsLabel('Open profile'));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Personal Cinema Profile'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'displays calm, non-technical recovery UI when local storage throws an error',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                afterglowDatabaseProvider.overrideWithValue(db),
                libraryRepositoryProvider.overrideWithValue(
                  _FailingLibraryRepository(),
                ),
              ],
              child: const AfterglowApp(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 50));
          await tester.pumpAndSettle();

          expect(find.text('Could not load your cinema stage'), findsOneWidget);
          expect(
            find.text(
              'Local storage is temporarily unavailable on this device.',
            ),
            findsOneWidget,
          );
          // Zero raw exception or SQL terminology exposed to users
          expect(find.textContaining('simulated_sqlite_io_err'), findsNothing);
          expect(find.textContaining('SQL'), findsNothing);
          expect(find.text('Retry'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );

    testWidgets(
      'Predictive Back / Android system back returns from secondary tabs to Home',
      (WidgetTester tester) async {
        final AfterglowDatabase db = AfterglowDatabase(
          executor: NativeDatabase.memory(),
        );
        try {
          await tester.pumpWidget(
            ProviderScope(
              overrides: [afterglowDatabaseProvider.overrideWithValue(db)],
              child: const AfterglowApp(),
            ),
          );
          await tester.pump(const Duration(milliseconds: 250));
          await tester.pumpAndSettle();

          await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
          await tester.pumpAndSettle();
          expect(
            find.text('Your personal library starts here'),
            findsOneWidget,
          );

          // Simulate Android system back navigation
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text('IN THE SPOTLIGHT'), findsOneWidget);
        } finally {
          await _disposeTestApp(tester, db);
        }
      },
    );
  });
}
