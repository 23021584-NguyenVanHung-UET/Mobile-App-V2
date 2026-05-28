import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

class SoarDashboardScreen extends StatefulWidget {
  const SoarDashboardScreen({super.key});

  @override
  State<SoarDashboardScreen> createState() => _SoarDashboardScreenState();
}

class _SoarDashboardScreenState extends State<SoarDashboardScreen>
    with TickerProviderStateMixin {
  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentCtrl;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _blobA = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4200))
      ..repeat(reverse: true);
    _blobB = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 5800))
      ..repeat(reverse: true);
    _blobC = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3600))
      ..repeat(reverse: true);
    _contentCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
    _contentFade = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
    _contentSlide = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: AnimatedBuilder(
              animation: _contentCtrl,
              builder: (ctx, child) => FadeTransition(
                opacity: _contentFade,
                child: SlideTransition(position: _contentSlide, child: child),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  _buildTopBar(),
                  const SizedBox(height: 16),
                  Expanded(child: _buildScrollContent()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Background ─────────────────────────────────────────────────────

  Widget _buildBackground() {
    return Container(
      color: const Color(0xFF020610),
      child: AnimatedBuilder(
        animation: Listenable.merge([_blobA, _blobB, _blobC]),
        builder: (context, _) {
          final w = MediaQuery.of(context).size.width;
          final h = MediaQuery.of(context).size.height;
          return Stack(
            children: [
              Positioned(
                top: h * 0.08 + _blobA.value * 22,
                left: -w * 0.10,
                child: _blob(w * 1.1, h * 0.50, const Color(0xFF0C3399),
                    0.55 + _blobA.value * 0.12),
              ),
              Positioned(
                bottom: -h * 0.05 + _blobB.value * 18,
                right: -w * 0.15,
                child: Transform.rotate(
                  angle: -0.4,
                  child: _blob(w * 0.95, h * 0.45, const Color(0xFF180A66),
                      0.45 + _blobB.value * 0.10),
                ),
              ),
              Positioned(
                top: h * 0.32 + _blobC.value * 14,
                right: -w * 0.05,
                child: _blob(w * 0.55, w * 0.55, const Color(0xFF006688),
                    0.38 + _blobC.value * 0.08),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _blob(double w, double h, Color color, double alpha) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: RadialGradient(
          colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
        ),
      ),
    );
  }

  // ── Top Bar ────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: V2GlassCard(
              borderRadius: 11,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    color: Colors.white.withValues(alpha: 0.6), size: 16),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SOAR',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Orchestration & Response',
                  style: TextStyle(fontSize: 11, color: Color(0xFF93C5FD)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF00C896).withValues(alpha: 0.15),
              border: Border.all(
                  color: const Color(0xFF00C896).withValues(alpha: 0.30)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF00C896),
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'ACTIVE',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF00C896),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Scroll Content ─────────────────────────────────────────────────

  Widget _buildScrollContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 24),
          _sectionLabel('SLA STATUS'),
          const SizedBox(height: 12),
          _buildSlaStatus(),
          const SizedBox(height: 24),
          _sectionLabel('SEVERITY DISTRIBUTION'),
          const SizedBox(height: 12),
          _buildSeverityDonut(),
          const SizedBox(height: 24),
          _sectionLabel('MODULES'),
          const SizedBox(height: 12),
          _buildModuleCards(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: const Color(0xFF00D4FF),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.45),
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  // ── Summary Cards (3×2) ────────────────────────────────────────────

  Widget _buildSummaryCards() {
    const cards = <(String, String, String, IconData, Color)>[
      ('4,466', 'IDR Tickets', 'Exec: 4,431 runs', Icons.shield_outlined,
          Color(0xFF1E5EFF)),
      ('3,793', 'Completed', '85% success rate',
          Icons.check_circle_outline_rounded, Color(0xFF00C896)),
      ('650', 'Partial', '15% of total', Icons.warning_amber_rounded,
          Color(0xFFFFA800)),
      ('0', 'Failed', 'Breached: 4,451', Icons.cancel_outlined,
          Color(0xFFFF2D55)),
      ('42,345', 'Actions Run', 'OK 32,150 / Fail 685',
          Icons.play_arrow_rounded, Color(0xFF7C4DFF)),
      ('38.6s', 'Avg Duration', 'Max: 4m 45s', Icons.timer_outlined,
          Color(0xFF00D4FF)),
    ];

    return Column(
      children: [
        for (int i = 0; i < cards.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: i < cards.length - 2 ? 10 : 0),
            child: Row(
              children: [
                Expanded(child: _summaryCard(cards[i])),
                const SizedBox(width: 10),
                if (i + 1 < cards.length)
                  Expanded(child: _summaryCard(cards[i + 1])),
              ],
            ),
          ),
      ],
    );
  }

  Widget _summaryCard((String, String, String, IconData, Color) data) {
    final (value, label, sub, icon, color) = data;
    return V2GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: color.withValues(alpha: 0.15),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.50),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sub,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }

  // ── SLA Status ─────────────────────────────────────────────────────

  Widget _buildSlaStatus() {
    const bars = <(String, int, Color)>[
      ('Breached', 5200, Color(0xFFFF2D55)),
      ('Warning', 800, Color(0xFFFFA800)),
      ('On Track', 120, Color(0xFF00C896)),
    ];
    const maxVal = 5200;

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (int i = 0; i < bars.length; i++) ...[
            _slaBar(bars[i].$1, bars[i].$2, maxVal, bars[i].$3),
            if (i < bars.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _slaBar(String label, int value, int maxVal, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.60),
              ),
            ),
            const Spacer(),
            Text(
              '$value',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Container(color: Colors.white.withValues(alpha: 0.06)),
                FractionallySizedBox(
                  widthFactor: (value / maxVal).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: color,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ── Severity Distribution Donut ────────────────────────────────────

  Widget _buildSeverityDonut() {
    const segments = <(String, double, int, Color)>[
      ('High', 0.7947, 3549, Color(0xFFFF334B)),
      ('Medium', 0.2044, 913, Color(0xFFFFA800)),
      ('Low', 0.0009, 4, Color(0xFF00D4FF)),
    ];

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: CustomPaint(
              painter: _DonutPainter(
                segments.map((s) => (s.$2, s.$4)).toList(),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < segments.length; i++) ...[
                  _legendRow(segments[i].$1, segments[i].$3,
                      segments[i].$2 * 100, segments[i].$4),
                  if (i < segments.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendRow(String label, int count, double pct, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.60),
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.30),
                ),
              ),
            ],
          ),
        ),
        Text(
          '${pct.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // ── Module Navigation ──────────────────────────────────────────────

  Widget _buildModuleCards() {
    final modules = <(String, String, IconData, Color, String)>[
      ('Engine Status', 'Uptime 44d 14h · 4 workers',
          Icons.settings_rounded, const Color(0xFF00C896), RoutePaths.soarEngine),
      ('IDR Tickets', '4,466 total · 8 recent',
          Icons.receipt_long_rounded, const Color(0xFF1E5EFF), RoutePaths.soarTickets),
      ('Analytics', 'Source IPs · Actions · Playbooks',
          Icons.analytics_rounded, const Color(0xFF7C4DFF), RoutePaths.soarAnalytics),
    ];

    return Column(
      children: [
        for (int i = 0; i < modules.length; i++) ...[
          _moduleCard(modules[i]),
          if (i < modules.length - 1) const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _moduleCard((String, String, IconData, Color, String) data) {
    final (title, subtitle, icon, color, route) = data;
    return GestureDetector(
      onTap: () => context.push(route),
      child: V2GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: color.withValues(alpha: 0.15),
                border: Border.all(color: color.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.20), size: 22),
          ],
        ),
      ),
    );
  }
}

// ── Donut Painter ───────────────────────────────────────────────────

class _DonutPainter extends CustomPainter {
  final List<(double, Color)> segments;
  _DonutPainter(this.segments);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 16.0;
    const gap = 0.04;
    final radius = size.width / 2 - strokeWidth / 2;
    double startAngle = -pi / 2;

    for (final (fraction, color) in segments) {
      final sweep = fraction * 2 * pi - gap;
      if (sweep <= 0) {
        startAngle += fraction * 2 * pi;
        continue;
      }

      final rect = Rect.fromCircle(center: center, radius: radius);

      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 4
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawArc(rect, startAngle, sweep, false, glowPaint);

      final paint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, sweep, false, paint);

      startAngle += fraction * 2 * pi;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
