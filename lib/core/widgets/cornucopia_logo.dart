import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/cornucopia_theme.dart';

/// Geometric horn-of-plenty mark on a forest-green rounded square.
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

  static const _phi = 1.618033988749895;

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

    // Golden-ratio (logarithmic) spiral: radius shrinks by phi every quarter turn.
    const center = Offset(465, 575);
    const startRadius = 380.0;
    const startAngle = -math.pi / 3;
    const sweep = 1.75 * math.pi;
    final b = math.log(_phi) / (math.pi / 2);
    Offset at(double f) {
      final t = sweep * f;
      final r = startRadius * math.exp(-b * t);
      final a = startAngle + t;
      return center + Offset(r * math.cos(a), r * math.sin(a));
    }

    // The horn body is a filled ribbon around the spiral that tapers from a wide
    // mouth to a point; the last stretch is the terracotta tail accent.
    double width(double f) => 20 + 190 * math.pow(1 - f, 1.1).toDouble();
    Path ribbon(double from, double to) {
      const n = 60;
      final left = <Offset>[], right = <Offset>[];
      for (var i = 0; i <= n; i++) {
        final f = from + (to - from) * i / n;
        final p = at(f);
        final d = at(math.min(f + 0.002, 1)) - at(math.max(f - 0.002, 0));
        final nrm = Offset(-d.dy, d.dx) / d.distance;
        left.add(p + nrm * (width(f) / 2));
        right.add(p - nrm * (width(f) / 2));
      }
      final path = Path()..moveTo(left.first.dx, left.first.dy);
      for (final o in left.skip(1)) {
        path.lineTo(o.dx, o.dy);
      }
      for (final o in right.reversed) {
        path.lineTo(o.dx, o.dy);
      }
      return path..close();
    }

    const tailStart = 0.82;
    canvas.drawPath(ribbon(0, tailStart), Paint()..color = CornucopiaColors.gold);
    canvas.drawPath(ribbon(tailStart - 0.002, 1), Paint()..color = CornucopiaColors.terracotta);

    // Harvest spills out of the mouth: two leaves and a berry.
    final mouth = at(0);
    final out = Offset(-math.sin(startAngle), math.cos(startAngle)) * -1; // faces away from the body
    Offset rot(Offset v, double deg) {
      final r = deg * math.pi / 180;
      return Offset(v.dx * math.cos(r) - v.dy * math.sin(r), v.dx * math.sin(r) + v.dy * math.cos(r));
    }

    Path leaf(double deg, double length, double bulge) {
      final dir = rot(out, deg);
      final tip = mouth + dir * length;
      final side = Offset(-dir.dy, dir.dx) * bulge;
      final mid = mouth + dir * (length * 0.5);
      return Path()
        ..moveTo(mouth.dx, mouth.dy)
        ..quadraticBezierTo(mid.dx + side.dx, mid.dy + side.dy, tip.dx, tip.dy)
        ..quadraticBezierTo(mid.dx - side.dx, mid.dy - side.dy, mouth.dx, mouth.dy)
        ..close();
    }

    canvas.drawPath(leaf(-28, 300, 105), Paint()..color = CornucopiaColors.sage);
    canvas.drawPath(leaf(24, 270, 95), Paint()..color = CornucopiaColors.canvas);
    canvas.drawCircle(
      mouth + rot(out, -2) * 190,
      40,
      Paint()..color = CornucopiaColors.terracotta,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CornucopiaLogoPainter old) =>
      old.background != background || old.rounded != rounded || old.markScale != markScale;
}
