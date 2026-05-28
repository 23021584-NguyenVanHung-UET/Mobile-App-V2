import 'dart:math';
import 'package:flutter/material.dart';

class Star {
  final double x;
  final double y;
  final double size;
  final double speed;
  final double phase;

  const Star({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.phase,
  });
}

class StarfieldPainter extends CustomPainter {
  final double animationValue;
  final List<Star> stars;

  StarfieldPainter({required this.animationValue, required this.stars});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (final star in stars) {
      final twinkle =
          (sin(animationValue * pi * 2 * star.speed + star.phase) + 1) / 2;
      final alpha = 0.2 + twinkle * 0.8;
      final radius = star.size * (0.7 + twinkle * 0.3);

      final x = star.x * size.width;
      final y = star.y * size.height;

      paint.color = Colors.white.withValues(alpha: alpha);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant StarfieldPainter oldDelegate) =>
      animationValue != oldDelegate.animationValue;
}
