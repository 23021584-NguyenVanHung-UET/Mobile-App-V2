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

  // ── 1. Top Bar ─────────────────────────────────────────────────────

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
                'Security Hub',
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
                  color: const Color(0xFFFF2D55),
                  border:
                      Border.all(color: const Color(0xFF060E26), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFFF2D55).withValues(alpha: 0.4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: const Center(
                  child: Text(
                    '5',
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

  // ── Scrollable Content ─────────────────────────────────────────────

  Widget _buildScrollContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatusBanner(),
          const SizedBox(height: 20),
          _buildSectionLabel('TODAY\'S OVERVIEW'),
          const SizedBox(height: 12),
          _buildStatCards(),
          const SizedBox(height: 24),
          _buildSectionLabel('QUICK ACCESS'),
          const SizedBox(height: 12),
          _buildQuickAccessGrid(),
          const SizedBox(height: 24),
          _buildSectionLabel('RECENT ALERTS'),
          const SizedBox(height: 12),
          _buildRecentAlerts(),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  // ── 2. Status Banner ───────────────────────────────────────────────

  Widget _buildStatusBanner() {
    const alertRed = Color(0xFFFF2D55);

    return GestureDetector(
      onTap: () {},
      child: V2GlassCard(
        glowColor: alertRed,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            AnimatedBuilder(
              animation: _glow,
              builder: (_, child) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: alertRed.withValues(alpha: 0.18),
                  border: Border.all(
                      color: alertRed.withValues(alpha: 0.25 * _glow.value)),
                  boxShadow: [
                    BoxShadow(
                      color: alertRed.withValues(alpha: 0.15 * _glow.value),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: alertRed, size: 20),
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '3 incidents unresolved',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Severity: 2 Critical · 1 High',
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

  // ── Section Label ──────────────────────────────────────────────────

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

  // ── 3. Stat Cards (2×2) ────────────────────────────────────────────

  Widget _buildStatCards() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _statCard(
                value: '1,248',
                label: 'Alerts (SIEM)',
                sub: '+18% vs yesterday',
                subColor: const Color(0xFFFF334B),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                value: '37',
                label: 'Playbooks (SOAR)',
                sub: '94% success',
                subColor: const Color(0xFF00C896),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _statCard(
                value: '512',
                label: 'IoC (TI)',
                sub: 'Updated 15 min ago',
                subColor: _cyan,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _statCard(
                value: '99.2%',
                label: 'Endpoints (EDR)',
                sub: '4 to review',
                subColor: const Color(0xFFFFA800),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _statCard({
    required String value,
    required String label,
    required String sub,
    required Color subColor,
  }) {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.50),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: subColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. Quick Access Grid ───────────────────────────────────────────

  Widget _buildQuickAccessGrid() {
    final modules = <(String, String, IconData, Color, String, Color, String)>[
      (
        'SIEM',
        'Search · Dashboards',
        Icons.shield_outlined,
        const Color(0xFF1E5EFF),
        '1,248 alerts',
        const Color(0xFFFF334B),
        RoutePaths.siemDashboard,
      ),
      (
        'SOAR',
        'Playbooks · Cases',
        Icons.auto_fix_high_rounded,
        const Color(0xFF7C4DFF),
        '3 pending',
        const Color(0xFFFFA800),
        RoutePaths.soarHome,
      ),
      (
        'Threat Intel',
        'IoC · Feeds · Reports',
        Icons.travel_explore_rounded,
        const Color(0xFF00D4FF),
        '512 new',
        const Color(0xFF00D4FF),
        RoutePaths.topology,
      ),
      (
        'EDR',
        'Endpoints · Threats',
        Icons.devices_rounded,
        const Color(0xFFFF6B35),
        '4 to review',
        const Color(0xFFFFA800),
        RoutePaths.topology,
      ),
      (
        'NIPS',
        'Network · Intrusion',
        Icons.router_rounded,
        const Color(0xFFFF8A00),
        'Normal',
        const Color(0xFF00C896),
        RoutePaths.topology,
      ),
      (
        'WAF',
        'Web · Requests',
        Icons.language_rounded,
        const Color(0xFF00C896),
        '2 blocked',
        const Color(0xFFFFA800),
        RoutePaths.wafDashboard,
      ),
      (
        'DLP',
        'Data · Policies',
        Icons.lock_outline_rounded,
        const Color(0xFFFFB020),
        'No violations',
        const Color(0xFF00C896),
        RoutePaths.topology,
      ),
      (
        'More',
        'All modules',
        Icons.grid_view_rounded,
        const Color(0xFF8E8E93),
        'View all',
        const Color(0xFF8E8E93),
        RoutePaths.topology,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.1,
      ),
      itemCount: modules.length,
      itemBuilder: (context, index) {
        final m = modules[index];
        return _quickAccessCard(
          name: m.$1,
          desc: m.$2,
          icon: m.$3,
          iconColor: m.$4,
          badge: m.$5,
          badgeColor: m.$6,
          route: m.$7,
        );
      },
    );
  }

  Widget _quickAccessCard({
    required String name,
    required String desc,
    required IconData icon,
    required Color iconColor,
    required String badge,
    required Color badgeColor,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: V2GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: iconColor.withValues(alpha: 0.15),
                border: Border.all(color: iconColor.withValues(alpha: 0.25)),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    desc,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.35),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: badgeColor.withValues(alpha: 0.15),
                    ),
                    child: Text(
                      badge,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── 5. Recent Alerts Feed ──────────────────────────────────────────

  Widget _buildRecentAlerts() {
    const alerts = <(Color, String, String, String)>[
      (
        Color(0xFFFF334B),
        'Ransomware behavior detected',
        'EDR · HOST-DC-01',
        '2m ago',
      ),
      (
        Color(0xFFFF334B),
        'Lateral movement — SMB',
        'SIEM · 10.0.1.44',
        '11m ago',
      ),
      (
        Color(0xFFFFA800),
        'SQL injection attempt blocked',
        'WAF · api.example.com',
        '34m ago',
      ),
      (
        Color(0xFF00D4FF),
        'New IoC matched — C2 domain',
        'TI · Matched 3 hosts',
        '1h ago',
      ),
    ];

    return Column(
      children: alerts.map((a) {
        final (color, title, source, time) = a;
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _alertRow(color, title, source, time),
        );
      }).toList(),
    );
  }

  Widget _alertRow(Color color, String title, String source, String time) {
    final isCritical = color == const Color(0xFFFF334B);

    return V2GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          if (isCritical)
            AnimatedBuilder(
              animation: _glow,
              builder: (_, _) => Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.8 * _glow.value),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  source,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: TextStyle(
              fontSize: 11,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}
