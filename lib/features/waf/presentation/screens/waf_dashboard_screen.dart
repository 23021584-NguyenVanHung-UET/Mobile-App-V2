import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/v2_glass_card.dart';

// ── Chart colors ────────────────────────────────────────────────────

const _kColors = [
  Color(0xFF1E5EFF),
  Color(0xFF00D4FF),
  Color(0xFF7C4DFF),
  Color(0xFFFFA800),
  Color(0xFFFF6B35),
  Color(0xFF00C896),
  Color(0xFFFF334B),
  Color(0xFF8B95FF),
  Color(0xFFFFB020),
  Color(0xFFFF8A00),
];

// ── Data ─────────────────────────────────────────────────────────────

const _messages = <(String, double)>[
  ('Found User-Agent associated with security scanner', 60.3),
  ('Restricted File Access Attempt', 18.1),
  ('Directory Listing', 10.8),
  ('URL file extension is restricted by policy', 6.7),
  ('Attempt to access a backup or working file', 1.3),
  ('POST without Content-Length or Transfer-Encoding', 1.1),
  ('PHP Injection Attack: PHP Open Tag Found', 0.8),
  ('PHP Injection Attack: Variable Access Found', 0.7),
  ('HTTP Splitting (CR/LF in request filename)', 0.2),
  ('Remote Command Execution: Unix Command', 0.1),
];

const _srcIps = <(String, int)>[
  ('192.168.5.147', 5420),
  ('124.197.18.68', 1850),
  ('5.255.121.183', 380),
  ('20.226.17.32', 210),
  ('5.255.106.10', 120),
  ('172.202.42.127', 95),
  ('185.177.72.54', 60),
  ('20.9.81.163', 42),
  ('4.228.83.111', 35),
  ('185.177.72.68', 30),
];

const _classTypes = <(String, double)>[
  ('Security.Scanner.Attack', 60.3),
  ('Local.File.Inclusion.Attack', 18.1),
  ('Information.Leakage.Attack', 10.8),
  ('Protocol.Abuse', 9.4),
  ('PHP.Injection.Attack', 1.4),
];

const _domains = <(String, double)>[
  ('authentik-int.v2secure.vn', 61.6),
  ('v2secure.vn', 10.2),
  ('hmc-electric.com', 7.7),
  ('hmc-electric.vn', 7.2),
  ('hodo.app', 3.4),
  ('pharma.hodo.app', 3.0),
  ('portainer.hodo.app', 1.9),
  ('api.rtt.hodo.app', 1.7),
  ('conv.api.hodo.app', 1.7),
  ('internal.marketplace.hodo.app', 1.6),
];

const _dstIps = <(String, String, int)>[
  ('163.223.58.67', 'Vietnam', 5200),
  ('163.223.58.66', 'Vietnam', 2100),
];

// ── Screen ──────────────────────────────────────────────────────────

class WafDashboardScreen extends StatefulWidget {
  const WafDashboardScreen({super.key});

  @override
  State<WafDashboardScreen> createState() => _WafDashboardScreenState();
}

class _WafDashboardScreenState extends State<WafDashboardScreen>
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
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
    _blobB = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5800),
    )..repeat(reverse: true);
    _blobC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat(reverse: true);
    _contentCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _contentFade = Tween(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
    _contentSlide = Tween(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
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
                child: _blob(
                  w * 1.1,
                  h * 0.50,
                  const Color(0xFF0C3399),
                  0.55 + _blobA.value * 0.12,
                ),
              ),
              Positioned(
                bottom: -h * 0.05 + _blobB.value * 18,
                right: -w * 0.15,
                child: Transform.rotate(
                  angle: -0.4,
                  child: _blob(
                    w * 0.95,
                    h * 0.45,
                    const Color(0xFF180A66),
                    0.45 + _blobB.value * 0.10,
                  ),
                ),
              ),
              Positioned(
                top: h * 0.32 + _blobC.value * 14,
                right: -w * 0.05,
                child: _blob(
                  w * 0.55,
                  w * 0.55,
                  const Color(0xFF006688),
                  0.38 + _blobC.value * 0.08,
                ),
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
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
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
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white.withValues(alpha: 0.6),
                  size: 16,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WAF Dashboard',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Web Application Firewall',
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
                color: const Color(0xFF00C896).withValues(alpha: 0.30),
              ),
            ),
            child: const Text(
              '8,247',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFF00C896),
              ),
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
          _sectionLabel('ATTACK MESSAGES'),
          const SizedBox(height: 12),
          _buildMessagesSection(),
          const SizedBox(height: 24),
          _sectionLabel('TOP SOURCE IPs'),
          const SizedBox(height: 12),
          _buildBarList(_srcIps, _srcIps.first.$2),
          const SizedBox(height: 24),
          _sectionLabel('ATTACK CLASSIFICATION'),
          const SizedBox(height: 12),
          _buildClassTypeSection(),
          const SizedBox(height: 24),
          _sectionLabel('TARGET DOMAINS'),
          const SizedBox(height: 12),
          _buildDomainSection(),
          const SizedBox(height: 24),
          _sectionLabel('DESTINATION IPs'),
          const SizedBox(height: 12),
          _buildDstIpSection(),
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

  // ── Summary Cards (2×2) ────────────────────────────────────────────

  Widget _buildSummaryCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                '8,247',
                'Total Events',
                'Last 24h',
                Icons.shield_outlined,
                const Color(0xFF1E5EFF),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                '100%',
                'Blocked',
                'All mitigated',
                Icons.block_rounded,
                const Color(0xFF00C896),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _summaryCard(
                '10',
                'Attack Types',
                'Detected',
                Icons.category_rounded,
                const Color(0xFFFFA800),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _summaryCard(
                '10',
                'Source IPs',
                'Unique attackers',
                Icons.language_rounded,
                const Color(0xFFFF334B),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summaryCard(
    String value,
    String label,
    String sub,
    IconData icon,
    Color color,
  ) {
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

  // ── Attack Messages — Donut + List ─────────────────────────────────

  Widget _buildMessagesSection() {
    final donutData = _messages.take(5).toList().asMap().entries.map((e) {
      return (e.value.$2 / 100, _kColors[e.key]);
    }).toList();

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 110,
                height: 110,
                child: CustomPaint(painter: _DonutPainter(donutData)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < 5; i++) ...[
                      _compactLegend(
                        _kColors[i],
                        _messages[i].$1,
                        _messages[i].$2,
                      ),
                      if (i < 4) const SizedBox(height: 6),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: Colors.white.withValues(alpha: 0.06)),
          const SizedBox(height: 10),
          for (int i = 5; i < _messages.length; i++) ...[
            _compactLegend(_kColors[i], _messages[i].$1, _messages[i].$2),
            if (i < _messages.length - 1) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  Widget _compactLegend(Color color, String label, double pct) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.55),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '${pct.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // ── Horizontal Bar List (reused for SrcIp) ─────────────────────────

  Widget _buildBarList(List<(String, int)> items, int maxVal) {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _barRow(
              items[i].$1,
              items[i].$2,
              maxVal,
              _kColors[i % _kColors.length],
            ),
            if (i < items.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _barRow(String label, int value, int maxVal, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: Colors.white.withValues(alpha: 0.60),
                ),
              ),
            ),
            Text(
              _formatNum(value),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: SizedBox(
            height: 5,
            child: Stack(
              children: [
                Container(color: Colors.white.withValues(alpha: 0.06)),
                FractionallySizedBox(
                  widthFactor: (value / maxVal).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.4)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 4,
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

  // ── Attack Classification — Donut + Legend ─────────────────────────

  Widget _buildClassTypeSection() {
    final donutData = _classTypes.asMap().entries.map((e) {
      return (e.value.$2 / 100, _kColors[e.key]);
    }).toList();

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            height: 110,
            child: CustomPaint(painter: _DonutPainter(donutData)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < _classTypes.length; i++) ...[
                  _classLegendRow(
                    _kColors[i],
                    _classTypes[i].$1,
                    _classTypes[i].$2,
                  ),
                  if (i < _classTypes.length - 1) const SizedBox(height: 8),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _classLegendRow(Color color, String label, double pct) {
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
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.55),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Text(
          '${pct.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // ── Target Domains — List with bars ────────────────────────────────

  Widget _buildDomainSection() {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (int i = 0; i < _domains.length; i++) ...[
            _domainRow(i, _domains[i].$1, _domains[i].$2),
            if (i < _domains.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }

  Widget _domainRow(int index, String domain, double pct) {
    final color = _kColors[index % _kColors.length];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                domain,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.60),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${pct.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 14),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.06)),
                  FractionallySizedBox(
                    widthFactor: (pct / 100).clamp(0.0, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: color,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── Destination IPs ────────────────────────────────────────────────

  Widget _buildDstIpSection() {
    final maxVal = _dstIps.first.$3;
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (int i = 0; i < _dstIps.length; i++) ...[
            _dstIpRow(_dstIps[i], maxVal, _kColors[i]),
            if (i < _dstIps.length - 1) const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  Widget _dstIpRow((String, String, int) data, int maxVal, Color color) {
    final (ip, country, count) = data;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              ip,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
                color: Colors.white.withValues(alpha: 0.70),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: Colors.white.withValues(alpha: 0.06),
              ),
              child: Text(
                country,
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ),
            const Spacer(),
            Text(
              _formatNum(count),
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
            height: 8,
            child: Stack(
              children: [
                Container(color: Colors.white.withValues(alpha: 0.06)),
                FractionallySizedBox(
                  widthFactor: (count / maxVal).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      gradient: LinearGradient(
                        colors: [color, color.withValues(alpha: 0.4)],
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

  // ── Helpers ────────────────────────────────────────────────────────

  String _formatNum(int n) {
    if (n >= 1000) {
      return '${(n / 1000).toStringAsFixed(1)}k';
    }
    return '$n';
  }
}

// ── Donut Painter ───────────────────────────────────────────────────

class _DonutPainter extends CustomPainter {
  final List<(double, Color)> segments;
  _DonutPainter(this.segments);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    const strokeWidth = 14.0;
    const gap = 0.03;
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
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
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
