import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';

class ConnectionPainter extends CustomPainter {
  /// Each edge: (fromCenter, fromRadius, toCenter, toRadius)
  /// "from" = satellite node (circle port), "to" = SIEM (arrow port)
  final List<(Offset, double, Offset, double)> edges;
  final double flow;

  static final _cyan = AppColors.cyan;

  ConnectionPainter({required this.edges, required this.flow});

  @override
  void paint(Canvas canvas, Size size) {
    for (final edge in edges) {
      _drawConnection(canvas, edge.$1, edge.$2, edge.$3, edge.$4);
    }
  }

  void _drawConnection(
    Canvas canvas,
    Offset from,
    double fromR,
    Offset to,
    double toR,
  ) {
    final dx = to.dx - from.dx;
    final dy = to.dy - from.dy;

    Offset start, end, cp1, cp2;

    if (dx.abs() >= dy.abs()) {
      final goRight = dx >= 0;
      start = Offset(from.dx + (goRight ? fromR : -fromR), from.dy);
      end = Offset(to.dx + (goRight ? -toR : toR), to.dy);

      final aDx = (end.dx - start.dx).abs();
      final aDy = (end.dy - start.dy).abs();
      final curve = max(aDx * 0.45, max(aDy * 0.25, 40.0));
      cp1 = Offset(start.dx + (goRight ? curve : -curve), start.dy);
      cp2 = Offset(end.dx + (goRight ? -curve : curve), end.dy);
    } else {
      final goDown = dy >= 0;
      start = Offset(from.dx, from.dy + (goDown ? fromR : -fromR));
      end = Offset(to.dx, to.dy + (goDown ? -toR : toR));

      final aDx = (end.dx - start.dx).abs();
      final aDy = (end.dy - start.dy).abs();
      final curve = max(aDy * 0.45, max(aDx * 0.25, 40.0));
      cp1 = Offset(start.dx, start.dy + (goDown ? curve : -curve));
      cp2 = Offset(end.dx, end.dy + (goDown ? -curve : curve));
    }

    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, end.dx, end.dy);

    // ── Ambient glow ──
    canvas.drawPath(
      path,
      Paint()
        ..color = _cyan.withValues(alpha: 0.04)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 14
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
    );

    // ── Base line ──
    canvas.drawPath(
      path,
      Paint()
        ..color = _cyan.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeCap = StrokeCap.round,
    );

    // ── Port: small circle at satellite (start) ──
    _drawCirclePort(canvas, start);

    // ── Port: arrowhead at SIEM (end) ──
    _drawArrow(canvas, end, cp2);

    // ── Light beams (2 per edge, staggered) ──
    final metric = path.computeMetrics().first;
    _drawBeam(canvas, metric, flow);
    _drawBeam(canvas, metric, (flow + 0.5) % 1.0);
  }

  void _drawCirclePort(Canvas canvas, Offset center) {
    canvas.drawCircle(
      center,
      5,
      Paint()
        ..color = _cyan.withValues(alpha: 0.10)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      center,
      3.0,
      Paint()
        ..color = _cyan.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8,
    );
    canvas.drawCircle(
      center,
      1.2,
      Paint()..color = _cyan.withValues(alpha: 0.60),
    );
  }

  void _drawArrow(Canvas canvas, Offset tip, Offset cpBefore) {
    final dir = tip - cpBefore;
    final len = dir.distance;
    if (len < 0.01) return;

    final norm = dir / len;
    final perp = Offset(-norm.dy, norm.dx);

    const arrowLen = 8.0;
    const arrowHalfW = 3.5;

    final base = tip - norm * arrowLen;
    final left = base + perp * arrowHalfW;
    final right = base - perp * arrowHalfW;

    final arrowPath = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..lineTo(right.dx, right.dy)
      ..close();

    canvas.drawPath(
      arrowPath,
      Paint()
        ..color = _cyan.withValues(alpha: 0.12)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      arrowPath,
      Paint()..color = _cyan.withValues(alpha: 0.55),
    );
  }

  void _drawBeam(Canvas canvas, ui.PathMetric metric, double t) {
    final totalLen = metric.length;
    final beamLen = totalLen * 0.14;

    final fade = t < 0.06
        ? t / 0.06
        : t > 0.94
            ? (1 - t) / 0.06
            : 1.0;
    if (fade <= 0) return;

    final headDist = t * totalLen;
    final tailDist = (headDist - beamLen).clamp(0.0, totalLen);

    final tailTangent = metric.getTangentForOffset(tailDist);
    final headTangent = metric.getTangentForOffset(headDist);
    if (tailTangent == null || headTangent == null) return;

    final tailPos = tailTangent.position;
    final headPos = headTangent.position;
    final beamPath = metric.extractPath(tailDist, headDist);

    canvas.drawPath(
      beamPath,
      Paint()
        ..shader = ui.Gradient.linear(
          tailPos,
          headPos,
          [
            _cyan.withValues(alpha: 0),
            _cyan.withValues(alpha: 0.14 * fade),
          ],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    canvas.drawPath(
      beamPath,
      Paint()
        ..shader = ui.Gradient.linear(
          tailPos,
          headPos,
          [
            _cyan.withValues(alpha: 0),
            _cyan.withValues(alpha: 0.70 * fade),
          ],
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      headPos,
      4,
      Paint()
        ..color = _cyan.withValues(alpha: 0.22 * fade)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      headPos,
      1.5,
      Paint()..color = _cyan.withValues(alpha: 0.85 * fade),
    );
  }

  @override
  bool shouldRepaint(covariant ConnectionPainter old) => true;
}
