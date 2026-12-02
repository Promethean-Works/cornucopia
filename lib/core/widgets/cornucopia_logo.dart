import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/cornucopia_theme.dart';

/// Flat, single-colour horn-of-plenty mark on a forest-green rounded square,
/// matching the Athena and Aion marks.
///
/// All geometry is authored on a 1024 x 1024 grid and scaled to [size].
class CornucopiaLogo extends StatelessWidget {
  const CornucopiaLogo({
    super.key,
    this.size = 96,
    this.background = true,
    this.rounded = true,
    this.markScale = 1,
  });

  final double size;

  /// Paint the forest-green tile (false = transparent mark only).
  final bool background;

  /// Round the tile corners (false = full-bleed square, for iOS icons).
  final bool rounded;

  /// Scales the mark about the centre (adaptive-icon foregrounds use ~0.62).
  final double markScale;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: CornucopiaLogoPainter(
      background: background,
      rounded: rounded,
      markScale: markScale,
    ),
  );
}

class CornucopiaLogoPainter extends CustomPainter {
  const CornucopiaLogoPainter({
    this.background = true,
    this.rounded = true,
    this.markScale = 1,
  });

  final bool background;
  final bool rounded;
  final double markScale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1024, size.height / 1024);

    // Background: rounded square, corner radius 224/1024.
    if (background) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(0, 0, 1024, 1024),
          Radius.circular(rounded ? 224 : 0),
        ),
        Paint()..color = CornucopiaColors.primary,
      );
    }
    canvas
      ..translate(512, 512)
      ..scale(markScale)
      ..translate(-512, -512);

    // Flat, Athena-style glyph: a white horn with a harvest spilling from its mouth.
    // The whole mark is nudged so its bounding box sits centred on the tile.
    canvas.translate(-30, 25);

    // One white glyph, as in Athena and Aion; thin tile-coloured gaps keep the
    // leaf, fruit and horn readable where they overlap.
    final white = Paint()..color = CornucopiaColors.canvas;
    final gap = Paint()..color = CornucopiaColors.primary;
    canvas.drawPath(
      Path()
        ..moveTo(760, 380)
        ..relativeCubicTo(-30, -110, 30, -190, 130, -200)
        ..relativeCubicTo(20, 110, -30, 200, -130, 200)
        ..close(),
      white,
    );
    for (final (c, r) in [
      (const Offset(705, 300), 76.0),
      (const Offset(580, 352), 62.0),
    ]) {
      canvas
        ..drawCircle(c, r + 16, gap)
        ..drawCircle(c, r, white);
    }

    // Horn: a ribbon around a cubic centre-line that tapers from mouth to tip.
    const p0 = Offset(745, 360),
        p1 = Offset(770, 720),
        p2 = Offset(380, 880),
        p3 = Offset(235, 650);
    Offset bez(double t) {
      final u = 1 - t;
      return p0 * (u * u * u) +
          p1 * (3 * u * u * t) +
          p2 * (3 * u * t * t) +
          p3 * (t * t * t);
    }

    double width(double t) => 30 + 280 * math.pow(1 - t, 1.1).toDouble();
    const n = 80;
    final left = <Offset>[], right = <Offset>[];
    for (var i = 0; i <= n; i++) {
      final t = i / n;
      final d = bez(math.min(t + .003, 1)) - bez(math.max(t - .003, 0));
      final nrm = Offset(-d.dy, d.dx) / d.distance;
      left.add(bez(t) + nrm * (width(t) / 2));
      right.add(bez(t) - nrm * (width(t) / 2));
    }
    final horn = Path()..moveTo(left.first.dx, left.first.dy);
    for (final o in [...left.skip(1), ...right.reversed]) {
      horn.lineTo(o.dx, o.dy);
    }
    horn.close();
    canvas
      ..drawPath(
        horn,
        gap
          ..style = PaintingStyle.stroke
          ..strokeWidth = 32
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(horn, white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CornucopiaLogoPainter old) =>
      old.background != background ||
      old.rounded != rounded ||
      old.markScale != markScale;
}
