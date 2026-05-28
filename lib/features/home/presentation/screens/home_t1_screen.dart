import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_animated_background.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

/// T1 (Viewer / Executive) Dashboard.
///
/// Design requirement from v2platform_design.md §7.2:
/// > T1 (Chủ/Quản lý): Tổng quan bằng màu sắc (xanh/vàng/đỏ),
/// > health score từng giải pháp, không có chi tiết kỹ thuật.
///
/// This screen shows:
/// - Overall security health score (0–100 with color ring)
/// - Solution health grid (SIEM/WAF/EDR/TI/NIPS/DLP — color-coded)
/// - SSL / Domain expiry warnings
/// - Monthly summary stats
/// - No raw IPs, no severity filters, no technical jargon
class HomeT1Screen extends StatefulWidget {
  const HomeT1Screen({super.key});

  @override
  State<HomeT1Screen> createState() => _HomeT1ScreenState();
}

class _HomeT1ScreenState extends State<HomeT1Screen>
    with TickerProviderStateMixin {
  // ── Design tokens ─────────────────────────────────────────────────
  static const _cyan = Color(0xFF00D4FF);
  static const _blue = Color(0xFF1E5EFF);
  static const _green = Color(0xFF00C896);
  static const _yellow = Color(0xFFFFA800);
  static const _red = Color(0xFFFF334B);

  // ── Animations ────────────────────────────────────────────────────
  late final AnimationController _contentCtrl;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  late final AnimationController _ringCtrl;
  late final Animation<double> _ringProgress;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  // Mock overall health score
  static const _healthScore = 87;

  @override
  void initState() {
    super.initState();

    // Content entrance animation
    _contentCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
    _contentFade = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
    _contentSlide = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));

    // Animated ring for health score
    _ringCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..forward();
    _ringProgress = Tween(begin: 0.0, end: _healthScore / 100)
        .animate(CurvedAnimation(parent: _ringCtrl, curve: Curves.easeOutCubic));

    // Subtle pulse for status dots
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _pulse = Tween(begin: 0.4, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _contentCtrl.dispose();
    _ringCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const V2AnimatedBackground(),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildTopBar(),
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _buildScrollContent()),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: V2BottomNavbar(
                onIconChanged: (i) {
                  if (i == 1) context.go(RoutePaths.alerts);
                  if (i == 2) context.go(RoutePaths.tasks);
                  if (i == 3) context.go(RoutePaths.aiSessions);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Top Bar ────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(
              begin: const Alignment(-0.8, -0.8),
              end: const Alignment(0.8, 0.8),
              colors: [
                _blue.withValues(alpha: 0.25),
                _cyan.withValues(alpha: 0.08),
              ],
            ),
            border: Border.all(color: _blue.withValues(alpha: 0.3)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset('assets/images/logo.png', width: 20, height: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Security Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              Text(
                _currentDateTime(),
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
        ),
        Stack(
          clipBehavior: Clip.none,
          children: [
            _glassIconButton(Icons.notifications_none_rounded),
            Positioned(
              top: 4,
              right: 4,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _red,
                  border:
                      Border.all(color: const Color(0xFF060E26), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: _red.withValues(alpha: 0.4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '3',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _blue.withValues(alpha: 0.4),
                const Color(0xFF7C4DFF).withValues(alpha: 0.3),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: const Center(
            child: Text(
              'AD',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _currentDateTime() {
    final now = DateTime.now();
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final day = days[now.weekday - 1];
    final date =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    return '$day, $date · $time';
  }

  Widget _glassIconButton(IconData icon) {
    return V2GlassCard(
      borderRadius: 11,
      child: SizedBox(
        width: 38,
        height: 38,
        child: Icon(icon, color: Colors.white.withValues(alpha: 0.6), size: 18),
      ),
    );
  }

  // ── Scroll Content ────────────────────────────────────────────────

  Widget _buildScrollContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHealthScoreCard(),
          const SizedBox(height: 20),
          _buildSectionLabel('PROTECTION STATUS'),
          const SizedBox(height: 12),
          _buildSolutionHealthGrid(),
          const SizedBox(height: 24),
          _buildSectionLabel('ATTENTION REQUIRED'),
          const SizedBox(height: 12),
          _buildAttentionCards(),
          const SizedBox(height: 24),
          _buildSectionLabel('THIS MONTH'),
          const SizedBox(height: 12),
          _buildMonthlySummary(),
          const SizedBox(height: 24),
          _buildSectionLabel('SERVICE STATUS'),
          const SizedBox(height: 12),
          _buildServiceStatusList(),
          const SizedBox(height: 100),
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

  // ── 1. Health Score Ring ───────────────────────────────────────────

  Widget _buildHealthScoreCard() {
    final scoreColor = _healthScore >= 80
        ? _green
        : _healthScore >= 60
            ? _yellow
            : _red;
    final statusText = _healthScore >= 80
        ? 'Good'
        : _healthScore >= 60
            ? 'Fair'
            : 'Critical';
    final statusDesc = _healthScore >= 80
        ? 'Your security posture is strong'
        : _healthScore >= 60
            ? 'Some issues need attention'
            : 'Immediate action required';

    return V2GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Row(
        children: [
          // Animated ring
          SizedBox(
            width: 110,
            height: 110,
            child: AnimatedBuilder(
              animation: _ringCtrl,
              builder: (_, _) => CustomPaint(
                painter: _HealthRingPainter(
                  progress: _ringProgress.value,
                  color: scoreColor,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(_ringProgress.value * 100).round()}',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'SCORE',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withValues(alpha: 0.35),
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 24),
          // Status text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: scoreColor.withValues(alpha: 0.15),
                    border: Border.all(color: scoreColor.withValues(alpha: 0.3)),
                  ),
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: scoreColor,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  statusDesc,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.55),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '3 incidents unresolved',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _red.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. Solution Health Grid (color-coded, no details) ─────────────

  Widget _buildSolutionHealthGrid() {
    // (name, status: 'ok'|'warning'|'error', healthPct)
    const solutions = <(String, IconData, String, int)>[
      ('SIEM', Icons.shield_outlined, 'ok', 96),
      ('WAF', Icons.language_rounded, 'ok', 100),
      ('EDR', Icons.devices_rounded, 'warning', 78),
      ('TI', Icons.travel_explore_rounded, 'ok', 92),
      ('NIPS', Icons.router_rounded, 'ok', 100),
      ('DLP', Icons.lock_outline_rounded, 'ok', 100),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemCount: solutions.length,
      itemBuilder: (_, i) {
        final (name, icon, status, pct) = solutions[i];
        return _solutionTile(name, icon, status, pct);
      },
    );
  }

  Widget _solutionTile(String name, IconData icon, String status, int pct) {
    final color = status == 'ok'
        ? _green
        : status == 'warning'
            ? _yellow
            : _red;

    return V2GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Status dot with pulse
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, _) => Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: color.withValues(alpha: 0.15),
                border: Border.all(
                    color: color.withValues(
                        alpha: status == 'ok' ? 0.25 : 0.4 * _pulse.value)),
                boxShadow: status != 'ok'
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.15 * _pulse.value),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            name,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$pct%',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. Attention Required (simple, no tech jargon) ────────────────

  Widget _buildAttentionCards() {
    final items = <(Color, IconData, String, String)>[
      (_red, Icons.warning_amber_rounded, '3 security incidents',
          'Require immediate attention'),
      (_yellow, Icons.schedule_rounded, 'SSL certificate expiring',
          'portal.company.com · 12 days left'),
      (_yellow, Icons.domain_rounded, 'Domain renewal needed',
          'company.com · 28 days left'),
    ];

    return Column(
      children: items.map((item) {
        final (color, icon, title, subtitle) = item;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _attentionCard(color, icon, title, subtitle),
        );
      }).toList(),
    );
  }

  Widget _attentionCard(
      Color color, IconData icon, String title, String subtitle) {
    return V2GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, _) => Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: color.withValues(alpha: 0.15),
                border: Border.all(
                    color: color.withValues(alpha: 0.25 * _pulse.value)),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.12 * _pulse.value),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 18),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.40),
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded,
              color: color.withValues(alpha: 0.4), size: 20),
        ],
      ),
    );
  }

  // ── 4. Monthly Summary (executive stats) ──────────────────────────

  Widget _buildMonthlySummary() {
    return V2GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _miniStat(
                  label: 'Incidents Resolved',
                  value: '24',
                  icon: Icons.check_circle_outline_rounded,
                  color: _green,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: Colors.white.withValues(alpha: 0.06),
              ),
              Expanded(
                child: _miniStat(
                  label: 'Avg Response',
                  value: '18m',
                  icon: Icons.timer_outlined,
                  color: _cyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.06),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _miniStat(
                  label: 'SLA Achieved',
                  value: '97%',
                  icon: Icons.verified_outlined,
                  color: _green,
                ),
              ),
              Container(
                width: 1,
                height: 48,
                color: Colors.white.withValues(alpha: 0.06),
              ),
              Expanded(
                child: _miniStat(
                  label: 'Threats Blocked',
                  value: '1,248',
                  icon: Icons.shield_outlined,
                  color: _blue,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStat({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.40),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ── 5. Service Status List ────────────────────────────────────────

  Widget _buildServiceStatusList() {
    const services = <(String, String, String)>[
      ('API Gateway', 'ok', 'Operational'),
      ('SIEM Connector', 'ok', 'Operational'),
      ('WAF Connector', 'ok', 'Operational'),
      ('EDR Agent', 'warning', '4 endpoints to review'),
      ('TI Feed', 'ok', 'Updated 15m ago'),
      ('Push Notification', 'ok', 'Operational'),
    ];

    return V2GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: services.asMap().entries.map((entry) {
          final i = entry.key;
          final (name, status, desc) = entry.value;
          final color = status == 'ok' ? _green : _yellow;
          return Column(
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, _) => Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                          boxShadow: status != 'ok'
                              ? [
                                  BoxShadow(
                                    color: color.withValues(
                                        alpha: 0.5 * _pulse.value),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      desc,
                      style: TextStyle(
                        fontSize: 11,
                        color: status == 'ok'
                            ? Colors.white.withValues(alpha: 0.30)
                            : _yellow.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < services.length - 1)
                Divider(
                  height: 1,
                  indent: 36,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ── Health Ring Painter ──────────────────────────────────────────────

class _HealthRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _HealthRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 10.0;

    // Background track
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius - strokeWidth / 2, bgPaint);

    // Foreground arc
    final fgPaint = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -pi / 2,
      progress * 2 * pi,
      false,
      fgPaint,
    );

    // Glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      -pi / 2,
      progress * 2 * pi,
      false,
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(_HealthRingPainter old) =>
      old.progress != progress || old.color != color;
}
