import 'dart:math';
import 'package:flutter/material.dart';

/// Custom-painted Google "G" logo (latest multicolor design).
/// No network request or extra package required.
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  // Google brand colors
  static const Color _blue = Color(0xFF4285F4);
  static const Color _red = Color(0xFFEA4335);
  static const Color _yellow = Color(0xFFFBBC05);
  static const Color _green = Color(0xFF34A853);

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final double cx = s / 2;
    final double cy = s / 2;
    final double r = s * 0.45; // outer radius
    final double strokeW = s * 0.18; // arc thickness

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r);

    // Blue arc (right side, ~90°)  — from -45° to +45°
    paint.color = _blue;
    canvas.drawArc(rect, _deg(-45), _deg(90), false, paint);

    // Green arc (bottom-right, ~90°) — from 45° to 135°
    paint.color = _green;
    canvas.drawArc(rect, _deg(45), _deg(90), false, paint);

    // Yellow arc (bottom-left, ~90°) — from 135° to 225°
    paint.color = _yellow;
    canvas.drawArc(rect, _deg(135), _deg(90), false, paint);

    // Red arc (top-left, ~90°) — from 225° to 315° (= -45°)
    paint.color = _red;
    canvas.drawArc(rect, _deg(225), _deg(90), false, paint);

    // Horizontal bar (the dash in the "G") — blue rectangle
    final barPaint = Paint()..color = _blue;
    final double barLeft = cx - s * 0.02;
    final double barTop = cy - strokeW / 2;
    final double barRight = cx + r + strokeW / 2;
    final double barBottom = cy + strokeW / 2;
    canvas.drawRect(
      Rect.fromLTRB(barLeft, barTop, barRight, barBottom),
      barPaint,
    );
  }

  double _deg(double degrees) => degrees * pi / 180;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
