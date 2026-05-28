import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/v2_glass_card.dart';

class SoarEngineScreen extends StatefulWidget {
  const SoarEngineScreen({super.key});

  @override
  State<SoarEngineScreen> createState() => _SoarEngineScreenState();
}

class _SoarEngineScreenState extends State<SoarEngineScreen>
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
            child: Text(
              'Engine Status',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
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
          _buildEngineCard(),
          const SizedBox(height: 20),
          _sectionLabel('EXECUTION STATS'),
          const SizedBox(height: 12),
          _buildStatsGrid(),
          const SizedBox(height: 20),
          _sectionLabel('QUEUE'),
          const SizedBox(height: 12),
          _buildQueueBars(),
          const SizedBox(height: 20),
          _sectionLabel('WORKERS'),
          const SizedBox(height: 12),
          _buildWorkerCards(),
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

  // ── Engine Card ────────────────────────────────────────────────────

  Widget _buildEngineCard() {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      glowColor: const Color(0xFF00C896),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: const Color(0xFF00C896).withValues(alpha: 0.15),
                ),
                child: const Text(
                  'SOAR · ENGINE',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF00C896),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'UPTIME',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.30),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'soar-engine',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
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
                        Text(
                          'ACTIVE · Tue 2026-04-14 05:05:36 +07',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Text(
                '44d 14h',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _miniInfo('DISPATCHER', 'RUNNING', const Color(0xFF00C896)),
              const SizedBox(width: 20),
              _miniInfo('WORKERS', '4', Colors.white),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniInfo(String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.30),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: valueColor.withValues(alpha: 0.10),
            border: Border.all(color: valueColor.withValues(alpha: 0.20)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }

  // ── Execution Stats Grid ───────────────────────────────────────────

  Widget _buildStatsGrid() {
    const stats = <(String, String, Color)>[
      ('EXECUTED', '48', Color(0xFF1E5EFF)),
      ('SUCCESS', '42', Color(0xFF00C896)),
      ('FAILED', '6', Color(0xFFFF2D55)),
      ('DEDUPED', '34', Color(0xFF7C4DFF)),
      ('AVG TIME', '40.0s', Color(0xFF00D4FF)),
      ('FAIL RATE', '13%', Color(0xFFFFA800)),
    ];

    return V2GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (int i = 0; i < stats.length; i += 3)
            Padding(
              padding: EdgeInsets.only(bottom: i < stats.length - 3 ? 12 : 0),
              child: Row(
                children: [
                  for (int j = i; j < i + 3 && j < stats.length; j++) ...[
                    if (j > i) const SizedBox(width: 12),
                    Expanded(child: _statCell(stats[j])),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _statCell((String, String, Color) data) {
    final (label, value, color) = data;
    final isHighlight = label == 'SUCCESS';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withValues(alpha: 0.03),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlight ? 22 : 18,
              fontWeight: FontWeight.w800,
              color: color,
              height: 1,
            ),
          ),
          if (isHighlight) ...[
            const SizedBox(height: 2),
            Text(
              '88%',
              style: TextStyle(
                fontSize: 10,
                color: color.withValues(alpha: 0.5),
              ),
            ),
          ],
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.30),
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Queue Bars ─────────────────────────────────────────────────────

  Widget _buildQueueBars() {
    const queues = <(String, int, Color)>[
      ('HIGH', 0, Color(0xFFFF2D55)),
      ('NORMAL', 0, Color(0xFFFFA800)),
      ('LOW', 0, Color(0xFF00D4FF)),
    ];

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (int i = 0; i < queues.length; i++) ...[
            Row(
              children: [
                SizedBox(
                  width: 60,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: queues[i].$3.withValues(alpha: 0.12),
                    ),
                    child: Text(
                      queues[i].$1,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: queues[i].$3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${queues[i].$2}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.50),
                  ),
                ),
              ],
            ),
            if (i < queues.length - 1) const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  // ── Worker Cards ───────────────────────────────────────────────────

  Widget _buildWorkerCards() {
    return Row(
      children: [
        for (int i = 1; i <= 4; i++) ...[
          if (i > 1) const SizedBox(width: 8),
          Expanded(child: _workerCard(i)),
        ],
      ],
    );
  }

  Widget _workerCard(int index) {
    return V2GlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF1E5EFF).withValues(alpha: 0.12),
              border: Border.all(
                  color: const Color(0xFF1E5EFF).withValues(alpha: 0.25)),
            ),
            child: const Icon(Icons.memory_rounded,
                size: 16, color: Color(0xFF93C5FD)),
          ),
          const SizedBox(height: 8),
          Text(
            'W$index',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '0j, 1MB',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.30),
            ),
          ),
        ],
      ),
    );
  }
}
