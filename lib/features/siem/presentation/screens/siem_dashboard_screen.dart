import 'dart:math';

import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/v2_glass_card.dart';

class SiemDashboardScreen extends StatefulWidget {
  const SiemDashboardScreen({super.key});

  @override
  State<SiemDashboardScreen> createState() => _SiemDashboardScreenState();
}

class _SiemDashboardScreenState extends State<SiemDashboardScreen>
    with TickerProviderStateMixin {
  static const _cyan = AppColors.cyan;
  static const _blue = AppColors.primary;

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
      color: AppColors.canvas,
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SIEM Dashboard',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.3,
                  ),
                ),
                Text(
                  'Real-time threat monitoring',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ),
          V2GlassCard(
            borderRadius: 11,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(Icons.refresh_rounded,
                  color: Colors.white.withValues(alpha: 0.6), size: 18),
            ),
          ),
          const SizedBox(width: 8),
          V2GlassCard(
            borderRadius: 11,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(Icons.filter_list_rounded,
                  color: Colors.white.withValues(alpha: 0.6), size: 18),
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
          _buildSectionLabel('RECENT ALERTS'),
          const SizedBox(height: 12),
          _buildAlertCards(),
          const SizedBox(height: 24),
          _buildSectionLabel('TOP 5 SOURCE IP'),
          const SizedBox(height: 12),
          _buildSrcIpChart(),
          const SizedBox(height: 24),
          _buildSectionLabel('TOP 5 SOURCE COUNTRY'),
          const SizedBox(height: 12),
          _buildSrcCountryChart(),
          const SizedBox(height: 24),
          _buildSectionLabel('ATTACK CLASSIFICATION'),
          const SizedBox(height: 12),
          _buildDonutSection(),
          const SizedBox(height: 24),
          _buildViewMapButton(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: _cyan,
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

  // ── 1. Summary Cards (2×2) ─────────────────────────────────────────

  Widget _buildSummaryCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                value: '191',
                label: 'Total Alerts',
                icon: Icons.shield_outlined,
                color: _blue,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                value: '22',
                label: 'High Severity',
                icon: Icons.error_outline_rounded,
                color: AppColors.critical,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                value: '169',
                label: 'Medium',
                icon: Icons.warning_amber_rounded,
                color: AppColors.high,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                value: '0%',
                label: 'False Positive',
                icon: Icons.check_circle_outline_rounded,
                color: const Color(0xFF8E8E93),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String value,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: color.withValues(alpha: 0.15),
              border: Border.all(color: color.withValues(alpha: 0.25)),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. Recent Alerts (card list) ───────────────────────────────────

  Widget _buildAlertCards() {
    const alerts = <(String, String, String, String, String)>[
      (
        'HIGH',
        'Ransomware C2 callback detected',
        '10.0.5.22',
        '185.220.101.34',
        '2m ago',
      ),
      (
        'HIGH',
        'Brute force SSH — 1,200 attempts',
        '10.0.1.44',
        '192.168.1.50',
        '5m ago',
      ),
      (
        'MEDIUM',
        'Suspicious DNS tunnel activity',
        '10.0.3.18',
        '8.8.8.8',
        '12m ago',
      ),
      (
        'MEDIUM',
        'SQL injection attempt on /api/auth',
        '172.16.0.5',
        '10.0.2.100',
        '18m ago',
      ),
      (
        'MEDIUM',
        'Port scan detected — 500 ports',
        '10.0.4.10',
        '192.168.10.1',
        '25m ago',
      ),
    ];

    return Column(
      children: alerts.map((a) {
        final (severity, msg, src, dst, time) = a;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _alertCard(severity, msg, src, dst, time),
        );
      }).toList(),
    );
  }

  Widget _alertCard(
      String severity, String msg, String src, String dst, String time) {
    final isHigh = severity == 'HIGH';
    final color = isHigh ? AppColors.critical : AppColors.high;

    return GestureDetector(
      onTap: () {},
      child: V2GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: color.withValues(alpha: 0.18),
                  ),
                  child: Text(
                    severity,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.30),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              msg,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.arrow_forward_rounded,
                    size: 12,
                    color: Colors.white.withValues(alpha: 0.25)),
                const SizedBox(width: 6),
                Text(
                  '$src  →  $dst',
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ── 3. Top 5 SrcIp (horizontal bar chart) ─────────────────────────

  Widget _buildSrcIpChart() {
    const data = <(String, int)>[
      ('10.0.5.22', 48),
      ('10.0.1.44', 35),
      ('172.16.0.5', 28),
      ('10.0.3.18', 22),
      ('10.0.4.10', 14),
    ];
    final maxVal = data.first.$2;

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: data.map((d) {
          final (ip, count) = d;
          final ratio = count / maxVal;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _barRow(
              label: ip,
              value: count.toString(),
              ratio: ratio,
              color: _blue,
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── 4. Top 5 SrcCountry (horizontal bar chart) ────────────────────

  Widget _buildSrcCountryChart() {
    const data = <(String, String, int)>[
      ('🇨🇳', 'China', 62),
      ('🇷🇺', 'Russia', 41),
      ('🇺🇸', 'United States', 33),
      ('🇰🇵', 'North Korea', 19),
      ('🇮🇷', 'Iran', 12),
    ];
    final maxVal = data.first.$3;

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: data.map((d) {
          final (flag, name, count) = d;
          final ratio = count / maxVal;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _barRow(
              label: '$flag  $name',
              value: count.toString(),
              ratio: ratio,
              color: _cyan,
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _barRow({
    required String label,
    required String value,
    required double ratio,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.65),
                  fontFamily: label.contains('.') ? 'monospace' : null,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: SizedBox(
            height: 6,
            child: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.7),
                          color.withValues(alpha: 0.35),
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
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

  // ── 5. Donut Chart + Legend ─────────────────────────────────────────

  Widget _buildDonutSection() {
    const segments = <(String, double, Color)>[
      ('Attempted Recon', 0.32, AppColors.primary),
      ('Trojan Activity', 0.24, AppColors.critical),
      ('Web App Attack', 0.18, AppColors.high),
      ('Misc Attack', 0.14, AppColors.primary),
      ('Policy Violation', 0.12, AppColors.healthy),
    ];

    return V2GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          SizedBox(
            width: 160,
            height: 160,
            child: CustomPaint(
              painter: _DonutPainter(segments),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '191',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.40),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...segments.map((s) {
            final (label, pct, color) = s;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: color,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.4),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.60),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${(pct * 100).toInt()}%',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ── 6. View Full Map Button ────────────────────────────────────────

  Widget _buildViewMapButton() {
    return GestureDetector(
      onTap: () {},
      child: V2GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.public_rounded,
                color: _cyan.withValues(alpha: 0.7), size: 20),
            const SizedBox(width: 10),
            Text(
              'View Full Map',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _cyan.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.open_in_new_rounded,
                color: _cyan.withValues(alpha: 0.4), size: 14),
          ],
        ),
      ),
    );
  }
}

// ── Donut Painter ──────────────────────────────────────────────────

class _DonutPainter extends CustomPainter {
  final List<(String, double, Color)> segments;
  _DonutPainter(this.segments);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 14.0;
    const gapAngle = 0.04;

    var startAngle = -pi / 2;

    for (final (_, pct, color) in segments) {
      final sweepAngle = pct * 2 * pi - gapAngle;
      final paint = Paint()
        ..color = color.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      final glowPaint = Paint()
        ..color = color.withValues(alpha: 0.15)
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 8
        ..strokeCap = StrokeCap.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle,
        false,
        glowPaint,
      );

      startAngle += sweepAngle + gapAngle;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
