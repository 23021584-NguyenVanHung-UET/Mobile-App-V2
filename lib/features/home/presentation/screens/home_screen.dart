import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  static const _cyan = Color(0xFF00D4FF);
  static const _blue = Color(0xFF1E5EFF);

  final List<Map<String, String>> _incidents = [
    {
      'id': '1',
      'level': 'CRITICAL',
      'title': 'Brute Force Detected',
      'source': '192.168.1.50',
      'time': '2m',
    },
    {
      'id': '2',
      'level': 'WARNING',
      'title': 'Suspicious PowerShell',
      'source': 'Host-04',
      'time': '5m',
    },
    {
      'id': '3',
      'level': 'WARNING',
      'title': 'SQL Injection Attempt',
      'source': 'WAF-01',
      'time': '12m',
    },
  ];

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentCtrl;
  late final AnimationController _glowCtrl;

  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _glow;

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

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
    _glow = Tween(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _contentCtrl.dispose();
    _glowCtrl.dispose();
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _buildHeader(),
                  ),
                  const SizedBox(height: 20),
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
                  if (i == 2) context.go(RoutePaths.tasks);
                },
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

  // ── Header ─────────────────────────────────────────────────────────

  Widget _buildHeader() {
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
            child:
                Image.asset('assets/images/logo.png', width: 20, height: 20),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'V2 Security',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.3,
              ),
            ),
            Text(
              'Operations Center',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
          ],
        ),
        const Spacer(),
        _glassIconButton(Icons.search_rounded),
        const SizedBox(width: 8),
        Stack(
          clipBehavior: Clip.none,
          children: [
            _glassIconButton(Icons.notifications_none_rounded),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFFFF2D55),
                  border:
                      Border.all(color: const Color(0xFF060E26), width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ],
    );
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

  // ── Scrollable Content ─────────────────────────────────────────────

  Widget _buildScrollContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCriticalBanner(),
          const SizedBox(height: 20),
          _buildMetrics(),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Solutions',
            trailing: '8',
            onTap: () => context.push(RoutePaths.topology),
          ),
          const SizedBox(height: 12),
          _buildSolutionsCard(),
          const SizedBox(height: 24),
          _buildSectionHeader(
            'Alerts',
            trailing: '${_incidents.length}',
            accentColor: const Color(0xFFFF8A00),
          ),
          const SizedBox(height: 12),
          _buildAlertList(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── Critical Banner ────────────────────────────────────────────────

  Widget _buildCriticalBanner() {
    const alertRed = Color(0xFFFF2D55);

    return GestureDetector(
      onTap: () {},
      child: V2GlassCard(
        glowColor: alertRed,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: alertRed.withValues(alpha: 0.20),
                border: Border.all(color: alertRed.withValues(alpha: 0.30)),
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  color: alertRed, size: 22),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '2 Critical',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Immediate action',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFFFF8A9A),
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: alertRed.withValues(alpha: 0.5), size: 22),
          ],
        ),
      ),
    );
  }

  // ── Metrics Row ────────────────────────────────────────────────────

  Widget _buildMetrics() {
    return Row(
      children: [
        Expanded(
          child: _metricCard(
            value: '248',
            label: 'Alerts',
            trend: '+12%',
            trendColor: const Color(0xFFFF334B),
            glowColor: const Color(0xFFFF8A00),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricCard(
            value: '14m',
            label: 'MTTR',
            trend: '-22%',
            trendColor: const Color(0xFF00C896),
            glowColor: const Color(0xFF00C896),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricCard(
            value: '96%',
            label: 'SLA',
            glowColor: _cyan,
          ),
        ),
      ],
    );
  }

  Widget _metricCard({
    required String value,
    required String label,
    String? trend,
    Color? trendColor,
    Color glowColor = _blue,
  }) {
    return V2GlassCard(
      borderRadius: 22,
      glowColor: glowColor,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.50),
                ),
              ),
              if (trend != null) ...[
                const Spacer(),
                Text(
                  trend,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: trendColor,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ── Section Header ─────────────────────────────────────────────────

  Widget _buildSectionHeader(
    String title, {
    String? trailing,
    VoidCallback? onTap,
    Color accentColor = _cyan,
  }) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 14,
          decoration: BoxDecoration(
            color: accentColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        const Spacer(),
        if (trailing != null)
          GestureDetector(
            onTap: onTap,
            child: Text(
              trailing,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: accentColor,
              ),
            ),
          ),
      ],
    );
  }

  // ── Solutions ──────────────────────────────────────────────────────

  Widget _buildSolutionsCard() {
    const solutions = <(String, String, IconData, Color, Color)>[
      ('SIEM', 'Splunk', Icons.shield_outlined, Color(0xFF1E5EFF),
          Color(0xFF00C896)),
      ('EDR', 'CrowdStrike', Icons.radar_rounded, Color(0xFF7C4DFF),
          Color(0xFFFFA800)),
      ('WAF', 'Palo Alto', Icons.language_rounded, Color(0xFF00C896),
          Color(0xFF00C896)),
      ('NIPS', 'Firepower', Icons.bolt_rounded, Color(0xFFFF8A00),
          Color(0xFFFF8A00)),
      ('DLP', 'Symantec', Icons.lock_outline_rounded, Color(0xFFFFA800),
          Color(0xFF00C896)),
      ('PAM', 'CyberArk', Icons.person_outline_rounded, Color(0xFFFF334B),
          Color(0xFF8E8E93)),
    ];

    return V2GlassCard(
      child: Column(
        children: [
          for (int i = 0; i < solutions.length; i++) ...[
            _solutionRow(solutions[i]),
            if (i < solutions.length - 1)
              Divider(
                height: 1,
                indent: 58,
                color: Colors.white.withValues(alpha: 0.08),
              ),
          ],
        ],
      ),
    );
  }

  Widget _solutionRow((String, String, IconData, Color, Color) data) {
    final (name, vendor, icon, iconColor, statusColor) = data;
    return GestureDetector(
      onTap: () => context.push(RoutePaths.topology),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: iconColor.withValues(alpha: 0.15),
                border: Border.all(color: iconColor.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, color: iconColor, size: 17),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            Text(
              vendor,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: statusColor,
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.5),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Alert List ─────────────────────────────────────────────────────

  Widget _buildAlertList() {
    if (_incidents.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32),
          child: Text(
            'No pending incidents',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.25),
            ),
          ),
        ),
      );
    }

    return Column(
      children: List.generate(_incidents.length, (index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildDismissibleAlert(_incidents[index], index),
        );
      }),
    );
  }

  Widget _buildDismissibleAlert(Map<String, String> incident, int index) {
    final isCritical = incident['level'] == 'CRITICAL';
    final alertColor =
        isCritical ? const Color(0xFFFF334B) : const Color(0xFFFFA800);

    return Dismissible(
      key: Key(incident['id']!),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF00C896).withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.check_rounded, color: Color(0xFF00C896)),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFFFF334B).withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.block_rounded, color: Color(0xFFFF334B)),
      ),
      onDismissed: (direction) {
        final title = incident['title'];
        setState(() => _incidents.removeAt(index));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              direction == DismissDirection.endToStart
                  ? 'Blocked: $title'
                  : 'Dismissed: $title',
            ),
            backgroundColor: direction == DismissDirection.endToStart
                ? const Color(0xFFFF334B)
                : const Color(0xFF00C896),
          ),
        );
      },
      child: V2GlassCard(
        glowColor: alertColor,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            isCritical
                ? AnimatedBuilder(
                    animation: _glow,
                    builder: (_, _) => Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: alertColor,
                        boxShadow: [
                          BoxShadow(
                            color: alertColor.withValues(
                                alpha: 0.8 * _glow.value),
                            blurRadius: 8,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: alertColor,
                    ),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    incident['title']!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${incident['source']}  ·  ${incident['time']}',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: alertColor.withValues(alpha: 0.18),
              ),
              child: Text(
                incident['level']!,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: alertColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
