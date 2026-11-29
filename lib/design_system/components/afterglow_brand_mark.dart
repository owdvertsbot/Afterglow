import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/afterglow_theme.dart';
import '../tokens/afterglow_colors.dart';

/// Minimalist geometric eclipse/aperture emblem for Afterglow.
///
/// Built from two pure offset circles—an obsidian lens disc eclipsing a
/// luminous iris-to-pearl corona crescent—so the mark remains distinctive and
/// legible down to `18×18dp` without generic sparkle icons.
class AfterglowEclipseMark extends StatelessWidget {
  const AfterglowEclipseMark({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final AfterglowColors colors = context.afterglowColors;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _EclipseMarkPainter(
          irisPrimary: colors.accentCue,
          irisHighlight: const Color(0xFFD6CBFF),
          pearlRim: const Color(0xFFF8F7FF),
        ),
      ),
    );
  }
}

class _EclipseMarkPainter extends CustomPainter {
  const _EclipseMarkPainter({
    required this.irisPrimary,
    required this.irisHighlight,
    required this.pearlRim,
  });

  final Color irisPrimary;
  final Color irisHighlight;
  final Color pearlRim;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = size.center(Offset.zero);
    final double radius = math.min(size.width, size.height) / 2.0;

    // 1. Deep obsidian circular badge housing (keeps contrast identical in
    //    both Night Premiere Dark and Daylight Iris Light themes).
    final Paint housingPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFF12121A);
    canvas.drawCircle(center, radius, housingPaint);

    // 2. Luminous corona disc (pearl -> lavender -> royal iris sweep).
    final Rect coronaRect = Rect.fromCircle(
      center: center,
      radius: radius * 0.78,
    );
    final Paint coronaPaint = Paint()
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: const Alignment(-0.85, -0.85),
        end: const Alignment(0.85, 0.85),
        colors: <Color>[pearlRim, irisHighlight, irisPrimary],
        stops: const <double>[0.0, 0.42, 1.0],
      ).createShader(coronaRect);
    canvas.drawCircle(center, radius * 0.78, coronaPaint);

    // 3. Offset inner eclipse disc carving a crisp upper-left crescent flare.
    final Offset eclipseCenter = Offset(
      center.dx + radius * 0.19,
      center.dy + radius * 0.17,
    );
    final Paint eclipsePaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFF0C0C12);
    canvas.drawCircle(eclipseCenter, radius * 0.62, eclipsePaint);

    // 4. Delicate outer specular rim.
    final Paint rimPaint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0x2EFFFFFF);
    canvas.drawCircle(center, radius - 0.5, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _EclipseMarkPainter oldDelegate) {
    return oldDelegate.irisPrimary != irisPrimary ||
        oldDelegate.irisHighlight != irisHighlight ||
        oldDelegate.pearlRim != pearlRim;
  }
}

/// Signature Afterglow lockup combining [AfterglowEclipseMark] with clean,
/// tight-tracked geometric sans-serif typography.
class AfterglowBrandLockup extends StatelessWidget {
  const AfterglowBrandLockup({super.key, this.markSize = 28});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AfterglowEclipseMark(size: markSize),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'Afterglow',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.afterglowType.headlineScreen.copyWith(
              fontSize: 21,
              height: 26 / 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
            ),
          ),
        ),
      ],
    );
  }
}
