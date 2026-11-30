import 'package:afterglow/app/afterglow_app.dart';
import 'package:afterglow/app/theme_mode_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/load_test_fonts.dart';

class _FixedThemeModeNotifier extends ThemeModeNotifier {
  _FixedThemeModeNotifier(this._initialMode);

  final ThemeMode _initialMode;

  @override
  ThemeMode build() => _initialMode;
}

Future<void> _pumpShowcaseForGolden(
  WidgetTester tester, {
  required Size logicalSize,
  required ThemeMode themeMode,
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
        themeModeProvider.overrideWith(
          () => _FixedThemeModeNotifier(themeMode),
        ),
      ],
      child: const AfterglowShowcaseApp(),
    ),
  );

  final BuildContext context = tester.element(find.byType(Scaffold).first);
  await precacheShowcaseArtwork(tester, context);
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadAfterglowTestFonts();
  });

  group('Afterglow v2.0 Ultraviolet Cinema Showcase Goldens (2x Retina)', () {
    testWidgets('1. Home Composition — Night Premiere (Dark) Phone 412x980', (
      WidgetTester tester,
    ) async {
      await _pumpShowcaseForGolden(
        tester,
        logicalSize: const Size(412, 980),
        themeMode: ThemeMode.dark,
      );

      await expectLater(
        find.byType(AfterglowShowcaseApp),
        matchesGoldenFile('goldens/01_home_night_premiere_phone.png'),
      );
    });

    testWidgets('2. Home Composition — Daylight Iris (Light) Phone 412x980', (
      WidgetTester tester,
    ) async {
      await _pumpShowcaseForGolden(
        tester,
        logicalSize: const Size(412, 980),
        themeMode: ThemeMode.light,
      );

      await expectLater(
        find.byType(AfterglowShowcaseApp),
        matchesGoldenFile('goldens/02_home_daylight_iris_phone.png'),
      );
    });

    testWidgets(
      '3. Home Rails & Moods — Night Premiere (Dark) Scrolled 412x980',
      (WidgetTester tester) async {
        await _pumpShowcaseForGolden(
          tester,
          logicalSize: const Size(412, 980),
          themeMode: ThemeMode.dark,
        );

        await tester.drag(
          find.byKey(const PageStorageKey<String>('showcase_scroll')),
          const Offset(0, -640),
        );
        final BuildContext context = tester.element(
          find.byType(Scaffold).first,
        );
        await precacheShowcaseArtwork(tester, context);
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(AfterglowShowcaseApp),
          matchesGoldenFile('goldens/03_rails_and_moods_dark_phone.png'),
        );
      },
    );

    testWidgets('4. Instant Search Interface — Night Premiere (Dark) 412x920', (
      WidgetTester tester,
    ) async {
      await _pumpShowcaseForGolden(
        tester,
        logicalSize: const Size(412, 920),
        themeMode: ThemeMode.dark,
      );

      await tester.tap(find.text('Search'));
      await tester.pump();
      final BuildContext context = tester.element(find.byType(Scaffold).first);
      await precacheShowcaseArtwork(tester, context);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(AfterglowShowcaseApp),
        matchesGoldenFile('goldens/04_search_dark_phone.png'),
      );
    });

    testWidgets('5. Watchlist Empty & Shimmer Loading States — 412x920', (
      WidgetTester tester,
    ) async {
      await _pumpShowcaseForGolden(
        tester,
        logicalSize: const Size(412, 920),
        themeMode: ThemeMode.dark,
      );

      await tester.tap(find.bySemanticsLabel('Watchlist, tab 3 of 4'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Empty State'));
      await tester.pump();
      final BuildContext context = tester.element(find.byType(Scaffold).first);
      await precacheShowcaseArtwork(tester, context);
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(AfterglowShowcaseApp),
        matchesGoldenFile('goldens/05_empty_state_dark_phone.png'),
      );

      await tester.tap(find.text('Shimmer Loading State'));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(AfterglowShowcaseApp),
        matchesGoldenFile('goldens/06_loading_shimmer_dark_phone.png'),
      );
    });

    testWidgets(
      '6. Design System Studio (Palette, Typography, Controls & Cards) — 430x1920',
      (WidgetTester tester) async {
        await _pumpShowcaseForGolden(
          tester,
          logicalSize: const Size(430, 1920),
          themeMode: ThemeMode.dark,
        );

        await tester.tap(find.bySemanticsLabel('Open design system studio'));
        await tester.pump();
        final BuildContext context = tester.element(
          find.byType(Scaffold).first,
        );
        await precacheShowcaseArtwork(tester, context);
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(AfterglowShowcaseApp),
          matchesGoldenFile('goldens/07_design_studio_dark.png'),
        );
      },
    );

    testWidgets('7. Adaptive Desktop / Wide Layout — Night Premiere 1280x880', (
      WidgetTester tester,
    ) async {
      await _pumpShowcaseForGolden(
        tester,
        logicalSize: const Size(1280, 880),
        themeMode: ThemeMode.dark,
      );

      await expectLater(
        find.byType(AfterglowShowcaseApp),
        matchesGoldenFile('goldens/08_home_adaptive_desktop_dark.png'),
      );
    });

    testWidgets(
      '8. Personal Library & Top-Right Profile — Night Premiere 412x920',
      (WidgetTester tester) async {
        await _pumpShowcaseForGolden(
          tester,
          logicalSize: const Size(412, 920),
          themeMode: ThemeMode.dark,
        );

        await tester.tap(find.bySemanticsLabel('Library, tab 4 of 4'));
        await tester.pump();
        final BuildContext context = tester.element(
          find.byType(Scaffold).first,
        );
        await precacheShowcaseArtwork(tester, context);
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(AfterglowShowcaseApp),
          matchesGoldenFile('goldens/09_library_dark_phone.png'),
        );

        await tester.tap(find.bySemanticsLabel('Open profile'));
        await tester.pumpAndSettle();

        await expectLater(
          find.byType(AfterglowShowcaseApp),
          matchesGoldenFile('goldens/10_profile_dark_phone.png'),
        );
      },
    );
  });
}
