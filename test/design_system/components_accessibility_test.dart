import 'package:afterglow/app/afterglow_app.dart';
import 'package:afterglow/design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/load_test_fonts.dart';

void main() {
  setUpAll(() async {
    await loadAfterglowTestFonts();
  });

  group('Foundational Component Accessibility & Semantics', () {
    testWidgets(
      'pill buttons, filter chips, icon buttons, and PosterCard meet >=48x48dp tap target & label guidelines',
      (WidgetTester tester) async {
        final SemanticsHandle semantics = tester.ensureSemantics();
        try {
          await tester.pumpWidget(
            MaterialApp(
              theme: AfterglowTheme.dark(),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(AfterglowSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      AfterglowButton(
                        label: 'Watchlist',
                        icon: Icons.add_rounded,
                        onPressed: () {},
                      ),
                      const SizedBox(height: AfterglowSpacing.sm),
                      AfterglowFilterChip(
                        label: 'Movies',
                        selected: true,
                        onSelected: (_) {},
                      ),
                      const SizedBox(height: AfterglowSpacing.sm),
                      AfterglowIconButton(
                        icon: Icons.bookmark_border_rounded,
                        semanticLabel: 'Add to Watchlist',
                        onPressed: () {},
                      ),
                      const SizedBox(height: AfterglowSpacing.sm),
                      AfterglowAvatarButton(
                        semanticLabel: 'Open profile',
                        onPressed: () {},
                      ),
                      const SizedBox(height: AfterglowSpacing.sm),
                      SizedBox(
                        width: 152,
                        child: PosterCard(
                          title: 'Dune: Part Two',
                          year: 2024,
                          mediumLabel: 'Movie',
                          rating: 4.7,
                          assetPath: 'assets/showcase/dune2_poster.jpg',
                          statusMarker: PosterStatusMarker.watchlisted,
                          onTap: () {},
                          onLongPress: () {},
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
          await tester.pump();

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

          expect(find.byIcon(Icons.check_rounded), findsOneWidget);

          expect(
            find.bySemanticsLabel(
              'Dune: Part Two, 2024, Movie, Rated 4.7 stars, On watchlist',
            ),
            findsOneWidget,
          );
        } finally {
          semantics.dispose();
        }
      },
    );

    testWidgets(
      'Reduced Motion (MediaQuery.disableAnimations) suppresses scale deformation and Hero flight',
      (WidgetTester tester) async {
        Widget buildSubject({required bool disableAnimations}) {
          return MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: MaterialApp(
              theme: AfterglowTheme.dark(),
              home: Scaffold(
                body: Builder(
                  builder: (BuildContext context) {
                    expect(
                      AfterglowMotion.resolvePressScale(context, pressed: true),
                      disableAnimations ? 1.0 : AfterglowMotion.pressScale,
                    );
                    return SizedBox(
                      width: 140,
                      child: PosterCard(
                        title: 'Severance',
                        year: 2022,
                        heroTag: 'poster_severance',
                        assetPath: 'assets/showcase/severance_poster.jpg',
                        onTap: () {},
                      ),
                    );
                  },
                ),
              ),
            ),
          );
        }

        await tester.pumpWidget(buildSubject(disableAnimations: false));
        expect(find.byType(Hero), findsOneWidget);

        await tester.pumpWidget(buildSubject(disableAnimations: true));
        expect(find.byType(Hero), findsNothing);
      },
    );
  });

  group('AdaptiveScaffold Live Resizing & Showcase Navigation', () {
    testWidgets(
      'dynamically adapts across compact Floating Stadium Dock, tablet Capsule Rail, and desktop Sidebar across Home, Search, Watchlist, Library, and Profile',
      (WidgetTester tester) async {
        void setLogicalViewport(Size logicalSize) {
          tester.view.devicePixelRatio = 1.0;
          tester.view.physicalSize = logicalSize;
        }

        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        // 1. Compact Android phone (393x852 -> Floating Stadium Pill Dock)
        setLogicalViewport(const Size(393, 852));
        await tester.pumpWidget(
          const ProviderScope(child: AfterglowShowcaseApp()),
        );
        await tester.pump();

        Scaffold outerScaffold = tester.widget<Scaffold>(
          find.byType(Scaffold).first,
        );
        expect(outerScaffold.bottomNavigationBar, isNotNull);
        expect(outerScaffold.extendBody, isTrue);

        // Verify exact 4 primary destinations (no Explore tab)
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Search'), findsOneWidget);
        expect(find.text('Watchlist').last, findsOneWidget);
        expect(find.text('Library'), findsOneWidget);
        expect(find.text('Explore'), findsNothing);

        // Open Design System Studio via top-bar button to verify COMPACT readout
        await tester.tap(find.bySemanticsLabel('Open design system studio'));
        await tester.pumpAndSettle();
        expect(find.text('COMPACT · FLOATING DOCK'), findsOneWidget);

        // 2. Foldable / Tablet (840x900 -> Left Capsule Rail)
        setLogicalViewport(const Size(840, 900));
        await tester.pump();
        expect(find.text('MEDIUM · CAPSULE RAIL'), findsOneWidget);
        outerScaffold = tester.widget<Scaffold>(find.byType(Scaffold).first);
        expect(outerScaffold.bottomNavigationBar, isNull);

        // 3. Desktop / Wide window (1366x900 -> Persistent Sidebar)
        setLogicalViewport(const Size(1366, 900));
        await tester.pump();
        expect(find.text('EXPANDED · SIDEBAR'), findsOneWidget);
        expect(find.text('NIGHT PREMIERE • #0A0A0E'), findsOneWidget);

        // Switch live to Daylight Iris (Light)
        await tester.tap(find.text('Daylight Iris'));
        await tester.pumpAndSettle();
        expect(find.text('DAYLIGHT IRIS • #F6F6FA'), findsOneWidget);

        // Open Personal Profile via the top-right avatar
        await tester.tap(find.bySemanticsLabel('Open profile'));
        await tester.pumpAndSettle();
        expect(find.text('Personal Cinema Profile'), findsOneWidget);
        expect(find.text('STORED ON THIS DEVICE ONLY'), findsOneWidget);

        // Navigate to Instant Search tab and filter live
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Severance');
        await tester.pumpAndSettle();
        expect(find.text('1 Instant Matches'), findsOneWidget);

        // Navigate to Watchlist tab and verify Saved, Empty, and Shimmer states
        await tester.tap(find.text('Watchlist'));
        await tester.pumpAndSettle();
        expect(find.text('Saved to watch next'), findsOneWidget);
        await tester.tap(find.text('Empty State'));
        await tester.pumpAndSettle();
        expect(find.text('Your tonight queue is wide open'), findsOneWidget);
        await tester.tap(find.text('Shimmer Loading State'));
        await tester.pumpAndSettle();
        expect(find.text('FETCHING CATALOGUE'), findsOneWidget);

        // Navigate to Personal Library tab
        await tester.tap(find.text('Library'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Tracked collection'), findsOneWidget);
      },
    );
  });
}
