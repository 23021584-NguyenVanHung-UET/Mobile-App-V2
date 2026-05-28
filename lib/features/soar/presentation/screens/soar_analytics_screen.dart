import 'dart:math';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/v2_glass_card.dart';

// ── Data ─────────────────────────────────────────────────────────────

class _SourceIp {
  final String ip;
  final int jobs;
  final int actions;
  final double successRate;
  final int success;
  final int failed;

  const _SourceIp({
    required this.ip,
    required this.jobs,
    required this.actions,
    required this.successRate,
    required this.success,
    required this.failed,
  });
}

class _ActionItem {
  final String name;
  final int successful;
  final int failed;
  final int notExecuted;

  const _ActionItem({
    required this.name,
    required this.successful,
    required this.failed,
    required this.notExecuted,
  });
}

class _PlaybookItem {
  final String name;
  final int executions;
  final String avgDuration;
  final double successRate;

  const _PlaybookItem({
    required this.name,
    required this.executions,
    required this.avgDuration,
    required this.successRate,
  });
}

const _mockSourceIps = <_SourceIp>[
  _SourceIp(ip: '192.168.16.66', jobs: 951, actions: 8559, successRate: 0.98, success: 6542, failed: 114),
  _SourceIp(ip: '192.168.16.42', jobs: 644, actions: 5794, successRate: 1.00, success: 4498, failed: 3),
  _SourceIp(ip: '192.168.16.67', jobs: 421, actions: 3789, successRate: 0.97, success: 2859, failed: 85),
  _SourceIp(ip: '192.168.16.68', jobs: 227, actions: 2043, successRate: 0.89, success: 1414, failed: 175),
  _SourceIp(ip: '118.69.150.39', jobs: 216, actions: 2160, successRate: 0.98, success: 1698, failed: 29),
  _SourceIp(ip: '42.113.162.46', jobs: 140, actions: 1400, successRate: 0.96, success: 1078, failed: 42),
  _SourceIp(ip: '118.70.42.83', jobs: 112, actions: 1120, successRate: 0.98, success: 874, failed: 22),
  _SourceIp(ip: '10.101.101.226', jobs: 86, actions: 860, successRate: 1.00, success: 688, failed: 0),
  _SourceIp(ip: '163.223.58.152', jobs: 48, actions: 432, successRate: 0.90, success: 302, failed: 34),
];

const _mockActions = <_ActionItem>[
  _ActionItem(name: 'getInfoLocal', successful: 4500, failed: 50, notExecuted: 120),
  _ActionItem(name: 'blockSrcIp', successful: 3800, failed: 200, notExecuted: 80),
  _ActionItem(name: 'getInfoSgcm', successful: 3200, failed: 100, notExecuted: 150),
  _ActionItem(name: 'getInfoWebmin', successful: 2900, failed: 180, notExecuted: 90),
  _ActionItem(name: 'getInfoPublic', successful: 2100, failed: 300, notExecuted: 200),
  _ActionItem(name: 'ticket', successful: 1800, failed: 50, notExecuted: 30),
  _ActionItem(name: 'sendSms', successful: 1500, failed: 120, notExecuted: 60),
  _ActionItem(name: 'sendEmail', successful: 1200, failed: 80, notExecuted: 40),
];

const _mockPlaybooks = <_PlaybookItem>[
  _PlaybookItem(name: 'Web application attack from network', executions: 3200, avgDuration: '38.6s', successRate: 0.85),
  _PlaybookItem(name: 'Host queries a malicious domain', executions: 890, avgDuration: '12.4s', successRate: 0.92),
  _PlaybookItem(name: 'Brute force SSH detection', executions: 654, avgDuration: '22.1s', successRate: 0.88),
  _PlaybookItem(name: 'DNS tunnel exfiltration', executions: 342, avgDuration: '45.2s', successRate: 0.78),
  _PlaybookItem(name: 'Ransomware containment', executions: 128, avgDuration: '1m 12s', successRate: 0.95),
];

// ── Screen ──────────────────────────────────────────────────────────

class SoarAnalyticsScreen extends StatefulWidget {
  const SoarAnalyticsScreen({super.key});

  @override
  State<SoarAnalyticsScreen> createState() => _SoarAnalyticsScreenState();
}

class _SoarAnalyticsScreenState extends State<SoarAnalyticsScreen>
    with TickerProviderStateMixin {
  final _tabs = ['Source IPs', 'Actions', 'Playbooks'];
  int _activeTab = 0;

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
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildTabPills(),
                  ),
                  const SizedBox(height: 14),
                  Expanded(child: _buildContent()),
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
          const Text(
            'SOAR Analytics',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.20),
            ),
            child: const Text(
              'Top 10',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB794FF),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab Pills ──────────────────────────────────────────────────────

  Widget _buildTabPills() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _tabs.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final selected = _activeTab == i;
          return GestureDetector(
            onTap: () => setState(() => _activeTab = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                color: selected
                    ? const Color(0xFF7C4DFF).withValues(alpha: 0.20)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF7C4DFF).withValues(alpha: 0.40)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Center(
                child: Text(
                  _tabs[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? const Color(0xFFB794FF)
                        : Colors.white.withValues(alpha: 0.45),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Content ────────────────────────────────────────────────────────

  Widget _buildContent() {
    return switch (_activeTab) {
      0 => _buildSourceIpList(),
      1 => _buildActionList(),
      2 => _buildPlaybookList(),
      _ => const SizedBox(),
    };
  }

  // ── Source IP Cards ────────────────────────────────────────────────

  Widget _buildSourceIpList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: _mockSourceIps.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _sourceIpCard(_mockSourceIps[i]),
      ),
    );
  }

  Widget _sourceIpCard(_SourceIp ip) {
    final color = ip.successRate >= 0.95
        ? const Color(0xFF00C896)
        : ip.successRate >= 0.90
            ? const Color(0xFFFFA800)
            : const Color(0xFFFF2D55);

    return V2GlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(48, 48),
                  painter: _CircleProgressPainter(
                    progress: ip.successRate,
                    color: color,
                  ),
                ),
                Text(
                  '${(ip.successRate * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ip.ip,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${ip.jobs} jobs · ${ip.actions} actions',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.check_rounded,
                        size: 12, color: const Color(0xFF00C896)),
                    const SizedBox(width: 3),
                    Text(
                      '${ip.success}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF00C896),
                      ),
                    ),
                    if (ip.failed > 0) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.close_rounded,
                          size: 12, color: const Color(0xFFFF2D55)),
                      const SizedBox(width: 3),
                      Text(
                        '${ip.failed}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFFF2D55),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Action List ────────────────────────────────────────────────────

  Widget _buildActionList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: _mockActions.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _actionCard(_mockActions[i]),
      ),
    );
  }

  Widget _actionCard(_ActionItem a) {
    final total = a.successful + a.failed + a.notExecuted;

    return V2GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: const Color(0xFF1E5EFF).withValues(alpha: 0.12),
                ),
                child: const Icon(Icons.bolt_rounded,
                    size: 16, color: Color(0xFF93C5FD)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  a.name,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              Text(
                '$total',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 6,
              child: Row(
                children: [
                  Expanded(
                    flex: a.successful,
                    child: Container(color: const Color(0xFF00C896)),
                  ),
                  if (a.failed > 0)
                    Expanded(
                      flex: a.failed,
                      child: Container(color: const Color(0xFFFF2D55)),
                    ),
                  if (a.notExecuted > 0)
                    Expanded(
                      flex: a.notExecuted,
                      child: Container(
                          color: Colors.white.withValues(alpha: 0.10)),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _actionStat(Icons.check_rounded, '${a.successful}',
                  const Color(0xFF00C896)),
              const SizedBox(width: 14),
              _actionStat(Icons.close_rounded, '${a.failed}',
                  const Color(0xFFFF2D55)),
              const SizedBox(width: 14),
              _actionStat(Icons.remove_circle_outline_rounded,
                  '${a.notExecuted}', Colors.white.withValues(alpha: 0.30)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _actionStat(IconData icon, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 11, color: color),
        const SizedBox(width: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  // ── Playbook List ──────────────────────────────────────────────────

  Widget _buildPlaybookList() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: _mockPlaybooks.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _playbookCard(_mockPlaybooks[i]),
      ),
    );
  }

  Widget _playbookCard(_PlaybookItem p) {
    final color = p.successRate >= 0.90
        ? const Color(0xFF00C896)
        : p.successRate >= 0.80
            ? const Color(0xFFFFA800)
            : const Color(0xFFFF2D55);

    return V2GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            p.name,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _playbookStat('Executions', '${p.executions}'),
              const SizedBox(width: 16),
              _playbookStat('Avg Duration', p.avgDuration),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: color.withValues(alpha: 0.15),
                ),
                child: Text(
                  '${(p.successRate * 100).toInt()}% success',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: SizedBox(
              height: 4,
              child: Stack(
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.06)),
                  FractionallySizedBox(
                    widthFactor: p.successRate,
                    child: Container(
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
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _playbookStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: Colors.white.withValues(alpha: 0.30),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

// ── Circle Progress Painter ─────────────────────────────────────────

class _CircleProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  _CircleProgressPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 3;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.06)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      progress * 2 * pi,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CircleProgressPainter old) =>
      old.progress != progress || old.color != color;
}
