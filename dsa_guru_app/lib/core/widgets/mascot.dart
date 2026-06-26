import 'package:flutter/material.dart';

/// Flat-color hand-drawn hedgehog mascot — the brand's signature decoration
/// (DESIGN.md). Drawn with a CustomPainter so it scales crisply at any size and
/// needs no asset. Faces left, sitting.
class Mascot extends StatelessWidget {
  const Mascot({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _HedgehogPainter()),
    );
  }
}

class _HedgehogPainter extends CustomPainter {
  // Warm, earthy palette consistent with the cream/olive system.
  static const _spike = Color(0xFF7A6A4F);
  static const _spikeDark = Color(0xFF5F5340);
  static const _face = Color(0xFFE8D9BE);
  static const _faceShade = Color(0xFFD8C3A0);
  static const _ink = Color(0xFF23251D);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    Offset p(double x, double y) => Offset(x * w, y * h);

    // Feet.
    final footPaint = Paint()..color = _faceShade;
    canvas.drawOval(
      Rect.fromCenter(center: p(0.40, 0.92), width: w * 0.16, height: h * 0.09),
      footPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: p(0.66, 0.92), width: w * 0.16, height: h * 0.09),
      footPaint,
    );

    // Spiky body: a dome with a zig-zag (spiked) upper-right edge.
    final body = Path()..moveTo(w * 0.18, h * 0.70);
    // Smooth belly underside (left -> right).
    body.cubicTo(
        w * 0.10, h * 0.55, w * 0.18, h * 0.30, w * 0.42, h * 0.26);
    // Spiked back arcing over the top to the lower right.
    const spikes = 7;
    const startX = 0.42, startY = 0.20;
    const endX = 0.88, endY = 0.74;
    for (var i = 0; i < spikes; i++) {
      final t1 = i / spikes;
      final t2 = (i + 0.5) / spikes;
      final t3 = (i + 1) / spikes;
      // Outer spike tip (pushed out from the arc).
      final tipX = startX + (endX - startX) * t2;
      final tipY = startY + (endY - startY) * t2 - 0.06 + 0.12 * t2;
      final baseX = startX + (endX - startX) * t3;
      final baseY = startY + (endY - startY) * t3;
      body.lineTo(tipX * w, tipY * h);
      body.lineTo(baseX * w, baseY * h);
      // silence unused warning for t1 by referencing
      assert(t1 >= 0);
    }
    // Close along the bottom back to start.
    body.lineTo(w * 0.78, h * 0.84);
    body.lineTo(w * 0.30, h * 0.84);
    body.close();
    canvas.drawPath(body, Paint()..color = _spike);

    // A few darker spike accents for depth.
    final accent = Paint()
      ..color = _spikeDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.012
      ..strokeCap = StrokeCap.round;
    for (var i = 1; i < spikes; i++) {
      final t = i / spikes;
      final x = startX + (endX - startX) * t;
      final y = startY + (endY - startY) * t;
      canvas.drawLine(
        p(0.50 + 0.18 * t, 0.55 + 0.12 * t),
        Offset(x * w, y * h),
        accent,
      );
    }

    // Face: a cream teardrop snout at the front-left.
    final facePath = Path()
      ..moveTo(w * 0.14, h * 0.66)
      ..cubicTo(w * 0.10, h * 0.50, w * 0.30, h * 0.44, w * 0.44, h * 0.52)
      ..cubicTo(w * 0.50, h * 0.62, w * 0.42, h * 0.78, w * 0.30, h * 0.80)
      ..cubicTo(w * 0.22, h * 0.80, w * 0.16, h * 0.74, w * 0.14, h * 0.66)
      ..close();
    canvas.drawPath(facePath, Paint()..color = _face);

    // Nose.
    canvas.drawCircle(p(0.13, 0.62), w * 0.035, Paint()..color = _ink);
    // Eye.
    canvas.drawCircle(p(0.30, 0.58), w * 0.030, Paint()..color = _ink);
    // Eye sparkle.
    canvas.drawCircle(
        p(0.31, 0.565), w * 0.010, Paint()..color = Colors.white);
    // Cheek.
    canvas.drawCircle(
      p(0.26, 0.70),
      w * 0.035,
      Paint()..color = const Color(0xFFE6A6A0).withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(_HedgehogPainter old) => false;
}
