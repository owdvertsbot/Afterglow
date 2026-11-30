import 'package:afterglow/app/afterglow_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/load_test_fonts.dart';

void main() {
  setUpAll(() async {
    await loadAfterglowTestFonts();
  });

  for (final (String label, Size size) in const <(String, Size)>[
    ('Compact narrow Android phone 360x640', Size(360, 640)),
    ('Standard Android phone 393x852', Size(393, 852)),
    ('Foldable / Tablet 800x1024', Size(800, 1024)),
  ]) {
    testWidgets(
      'Afterglow Showcase renders cleanly at 200% text scaling on $label across Home, Search, Watchlist, Library, Profile, and Studio',
      (WidgetTester tester) async {
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = size;
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        addTearDown(() {
          tester.platformDispatcher.clearTextScaleFactorTestValue();
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const ProviderScope(child: AfterglowShowcaseApp()),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Verify 200% text scaling is active inside the Home body.
        final BuildContext bodyContext = tester.element(
          find.text('Dune: Part Two').first,
        );
        expect(
          MediaQuery.textScalerOf(bodyContext).scale(10.0),
          closeTo(20.0, 0.01),
        );

        // Scroll through the entire Home composition at 200% text scale.
        final Finder scrollable = find.byKey(
          const PageStorageKey<String>('showcase_scroll'),
        );
        for (int step = 0; step < 6; step++) {
          await tester.drag(scrollable, const Offset(0, -480));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        // Switch through Search, Watchlist, Library, Profile, and Studio at 200% text scale.
        await tester.tap(find.text('Search'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Watchlist'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.text('Library'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Open profile'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await tester.tap(find.bySemanticsLabel('Open design system studio'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Switch to Daylight Iris (Light) at 200% text scale.
        await tester.tap(find.text('Daylight Iris'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  }
}
