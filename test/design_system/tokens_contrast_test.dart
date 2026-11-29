import 'dart:math' as math;

import 'package:afterglow/design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _wcagContrastRatio(Color foreground, Color background) {
  final Color compositedFg = foreground.a < 1.0
      ? Color.alphaBlend(foreground, background)
      : foreground;
  final double l1 = compositedFg.computeLuminance();
  final double l2 = background.computeLuminance();
  final double lighter = math.max(l1, l2);
  final double darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

void main() {
  group('Ultraviolet Cinema AfterglowColors WCAG 2.2 invariants', () {
    for (final (String themeName, AfterglowColors palette)
        in const <(String, AfterglowColors)>[
          ('Night Premiere (Dark)', AfterglowColors.dark),
          ('Daylight Iris (Light)', AfterglowColors.light),
        ]) {
      group(themeName, () {
        test('text hierarchy meets WCAG AAA (primary & secondary) and AA+ (tertiary) across all surfaces', () {
          final List<(String, Color)> surfaces = <(String, Color)>[
            ('surfaceCanvas', palette.surfaceCanvas),
            ('surfaceSubtle', palette.surfaceSubtle),
            ('surfaceCard', palette.surfaceCard),
            ('surfaceSheet', palette.surfaceSheet),
          ];

          for (final (String surfaceName, Color surface) in surfaces) {
            expect(
              _wcagContrastRatio(palette.textPrimary, surface),
              greaterThanOrEqualTo(7.0),
              reason:
                  '$themeName textPrimary on $surfaceName must meet AAA (7:1)',
            );
            expect(
              _wcagContrastRatio(palette.textSecondary, surface),
              greaterThanOrEqualTo(7.0),
              reason:
                  '$themeName textSecondary on $surfaceName must meet AAA (7:1)',
            );
            expect(
              _wcagContrastRatio(palette.textTertiary, surface),
              greaterThanOrEqualTo(4.5),
              reason:
                  '$themeName textTertiary on $surfaceName must meet AA (4.5:1)',
            );
          }
        });

        test('Electric Iris CTA, Spotlight Pearl pill, and status accents meet WCAG AA+', () {
          expect(
            _wcagContrastRatio(palette.accentOnCue, palette.accentCue),
            greaterThanOrEqualTo(4.5),
            reason: '$themeName accentOnCue on accentCue pill must >= 4.5:1',
          );
          expect(
            _wcagContrastRatio(palette.spotlightOnPill, palette.spotlightPill),
            greaterThanOrEqualTo(7.0),
            reason: '$themeName spotlightOnPill on spotlightPill must >= 7.0:1',
          );
          expect(
            _wcagContrastRatio(palette.accentHighlight, palette.surfaceCard),
            greaterThanOrEqualTo(4.5),
            reason: '$themeName accentHighlight on surfaceCard must >= 4.5:1',
          );
          expect(
            _wcagContrastRatio(palette.ratingStar, palette.surfaceCard),
            greaterThanOrEqualTo(4.5),
            reason: '$themeName ratingStar on surfaceCard must >= 4.5:1',
          );
          expect(
            _wcagContrastRatio(palette.statusCompleted, palette.surfaceCard),
            greaterThanOrEqualTo(4.5),
            reason: '$themeName statusCompleted on surfaceCard must >= 4.5:1',
          );
          expect(
            _wcagContrastRatio(palette.statusWarning, palette.surfaceCard),
            greaterThanOrEqualTo(4.5),
            reason: '$themeName statusWarning on surfaceCard must >= 4.5:1',
          );
          expect(
            _wcagContrastRatio(palette.statusDanger, palette.surfaceCard),
            greaterThanOrEqualTo(4.5),
            reason: '$themeName statusDanger on surfaceCard must >= 4.5:1',
          );
          expect(
            _wcagContrastRatio(palette.focusRing, palette.surfaceCanvas),
            greaterThanOrEqualTo(3.0),
            reason: '$themeName focusRing non-text contrast must >= 3.0:1',
          );
        });
      });
    }

    test(
      'AfterglowColors copyWith, lerp, and equality behave deterministically',
      () {
        expect(AfterglowColors.dark, equals(AfterglowColors.dark.copyWith()));
        expect(
          AfterglowColors.dark.hashCode,
          equals(AfterglowColors.dark.copyWith().hashCode),
        );
        expect(AfterglowColors.dark, isNot(equals(AfterglowColors.light)));
        expect(
          AfterglowColors.dark.lerp(null, 0.5),
          same(AfterglowColors.dark),
        );
        expect(
          AfterglowColors.dark.lerp(AfterglowColors.light, 0.0).brightness,
          Brightness.dark,
        );
        expect(
          AfterglowColors.dark.lerp(AfterglowColors.light, 1.0).brightness,
          Brightness.light,
        );
      },
    );
  });

  group(
    'Contemporary Sans-Serif Typography, Spacing & Image bucket tokens',
    () {
      test('AfterglowTypography uses PlusJakartaSans across display/UI and tabular figures on metadata', () {
        final AfterglowTypography darkType = AfterglowTypography.fromColors(
          AfterglowColors.dark,
        );
        expect(darkType.displayTitle.fontFamily, 'PlusJakartaSans');
        expect(darkType.headlineScreen.fontFamily, 'PlusJakartaSans');
        expect(darkType.sectionTitle.fontFamily, 'PlusJakartaSans');
        expect(darkType.cardTitle.fontFamily, 'PlusJakartaSans');
        expect(darkType.bodyProse.fontFamily, 'PlusJakartaSans');
        expect(darkType.metaTabular.fontFamily, 'JetBrainsMono');
        expect(
          darkType.metaTabular.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
      });

      test(
        'AfterglowSpacing resolves adaptive layout breakpoints and gutters',
        () {
          expect(
            AfterglowSpacing.layoutSizeForWidth(360),
            AfterglowLayoutSize.compact,
          );
          expect(
            AfterglowSpacing.layoutSizeForWidth(599.9),
            AfterglowLayoutSize.compact,
          );
          expect(
            AfterglowSpacing.layoutSizeForWidth(600),
            AfterglowLayoutSize.medium,
          );
          expect(
            AfterglowSpacing.layoutSizeForWidth(1024),
            AfterglowLayoutSize.medium,
          );
          expect(
            AfterglowSpacing.layoutSizeForWidth(1024.1),
            AfterglowLayoutSize.expanded,
          );

          expect(AfterglowSpacing.screenGutterForWidth(393), 16.0);
          expect(AfterglowSpacing.screenGutterForWidth(800), 24.0);
          expect(AfterglowSpacing.screenGutterForWidth(1280), 32.0);
        },
      );

      test('AfterglowImage selects smallest sufficient TMDB width bucket', () {
        expect(
          AfterglowImage.selectTmdbSizeBucket(
            160,
            aspectRatio: AfterglowAspectRatio.poster2x3,
          ),
          'w185',
        );
        expect(
          AfterglowImage.selectTmdbSizeBucket(
            300,
            aspectRatio: AfterglowAspectRatio.poster2x3,
          ),
          'w342',
        );
        expect(
          AfterglowImage.selectTmdbSizeBucket(
            480,
            aspectRatio: AfterglowAspectRatio.poster2x3,
          ),
          'w500',
        );
        expect(
          AfterglowImage.selectTmdbSizeBucket(
            920,
            aspectRatio: AfterglowAspectRatio.poster2x3,
          ),
          'w780',
        );
        expect(
          AfterglowImage.selectTmdbSizeBucket(
            640,
            aspectRatio: AfterglowAspectRatio.widescreen16x9,
          ),
          'w780',
        );
        expect(
          AfterglowImage.selectTmdbSizeBucket(
            1400,
            aspectRatio: AfterglowAspectRatio.widescreen16x9,
          ),
          'w1280',
        );
      });
    },
  );
}
