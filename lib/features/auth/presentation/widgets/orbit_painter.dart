import 'dart:math';
import 'package:flutter/material.dart';

class OrbitPainter extends CustomPainter {
  final double rotation;
  final double radius;
  final double pulse;

  OrbitPainter({
    required this.rotation,
    required this.radius,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    _drawOrbitRing(canvas, center, radius, rotation, const Color(0xFF1A73E8));
    _drawOrbitRing(
        canvas, center, radius + 18, -rotation * 0.7, const Color(0xFF00BCD4));
    _drawOrbitRing(
        canvas, center, radius + 34, rotation * 0.4, const Color(0xFF1A73E8));

    _drawOrbitDots(canvas, center, radius, rotation, const Color(0xFF00BCD4));
    _drawOrbitDots(
        canvas, center, radius + 18, -rotation * 0.7, const Color(0xFF1A73E8));

    _drawScanLine(canvas, center, radius + 40, rotation);
  }

  void _drawOrbitRing(
      Canvas canvas, Offset center, double r, double rot, Color color) {
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    const sweepAngle = pi * 0.7;
    final startAngle = rot;

    final rect = Rect.fromCircle(center: center, radius: r);

    for (int i = 0; i < 3; i++) {
      final angle = startAngle + (i * pi * 2 / 3);
      final alpha = 0.3 + pulse * 0.4;
      arcPaint.shader = SweepGradient(
        startAngle: angle,
        endAngle: angle + sweepAngle,
        colors: [
          color.withValues(alpha: 0),
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(rect);

      canvas.drawArc(rect, angle, sweepAngle, false, arcPaint);
    }
  }

  void _drawOrbitDots(
      Canvas canvas, Offset center, double r, double rot, Color color) {
    final dotPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < 8; i++) {
      final angle = rot + (i * pi * 2 / 8);
      final x = center.dx + r * cos(angle);
      final y = center.dy + r * sin(angle);
      final alpha = 0.3 + 0.5 * ((sin(angle * 2 + rot) + 1) / 2);
      dotPaint.color = color.withValues(alpha: alpha * pulse);
      canvas.drawCircle(Offset(x, y), 2.0 + pulse, dotPaint);
    }
  }

  void _drawScanLine(Canvas canvas, Offset center, double r, double rot) {
    final scanPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final angle = rot * 1.5;
    final endX = center.dx + r * cos(angle);
    final endY = center.dy + r * sin(angle);

    scanPaint.shader = LinearGradient(
      colors: [
        const Color(0xFF00BCD4).withValues(alpha: 0),
        const Color(0xFF00BCD4).withValues(alpha: 0.6 * pulse),
        const Color(0xFF00BCD4).withValues(alpha: 0),
      ],
    ).createShader(Rect.fromPoints(center, Offset(endX, endY)));

    canvas.drawLine(center, Offset(endX, endY), scanPaint);

    final glowPaint = Paint()
      ..color = const Color(0xFF00BCD4).withValues(alpha: 0.8 * pulse)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawCircle(Offset(endX, endY), 3, glowPaint);
  }

  @override
  bool shouldRepaint(covariant OrbitPainter oldDelegate) =>
      rotation != oldDelegate.rotation || pulse != oldDelegate.pulse;
}
