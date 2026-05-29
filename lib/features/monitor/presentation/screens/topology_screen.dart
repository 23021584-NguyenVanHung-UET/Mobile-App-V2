import 'dart:math';
import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../widgets/connection_painter.dart';

// ─── Node data model ───────────────────────────────────────────────────

class _NodeData {
  final String name;
  final IconData icon;
  final Color accent;
  final bool isCore;

  double fx;
  double fy;

  _NodeData(
    this.name,
    this.icon,
    this.accent,
    this.fx,
    this.fy, [
    this.isCore = false,
  ]);
}

// ─── Screen ────────────────────────────────────────────────────────────

class TopologyScreen extends StatefulWidget {
  const TopologyScreen({super.key});

  @override
  State<TopologyScreen> createState() => _TopologyScreenState();
}

class _TopologyScreenState extends State<TopologyScreen>
    with TickerProviderStateMixin {
  static const _siemR = 36.0;
  static const _nodeR = 28.0;
  static const _cyan = AppColors.cyan;
  static const _blue = AppColors.primary;

  // Star topology: every satellite → SIEM (index 0)
  static const _starEdges = [
    (1, 0), // SOAR → SIEM
    (2, 0), // WAF → SIEM
    (3, 0), // EDR → SIEM
    (4, 0), // TI → SIEM
    (5, 0), // NIPS → SIEM
    (6, 0), // DLP → SIEM
    (7, 0), // PAM → SIEM
  ];

  late final List<_NodeData> _nodes;

  void _initNodes() {
    const cx = 0.48;
    const cy = 0.42;
    const count = 7;
    const radius = 0.34;
    const startAngle = -pi / 2;

    final specs = <(String, IconData, Color)>[
      ('SOAR', Icons.auto_fix_high_rounded, AppColors.primary),
      ('WAF', Icons.language_rounded, AppColors.healthy),
      ('EDR', Icons.devices_rounded, const Color(0xFFFF6B35)),
      ('TI', Icons.travel_explore_rounded, AppColors.cyan),
      ('NIPS', Icons.router_rounded, const Color(0xFFFF8A00)),
      ('DLP', Icons.lock_outline_rounded, const Color(0xFFFFB020)),
      ('PAM', Icons.monitor_heart_outlined, AppColors.critical),
    ];

    final satellites = <_NodeData>[];
    for (int i = 0; i < count; i++) {
      final angle = startAngle + (2 * pi * i / count);
      satellites.add(_NodeData(
        specs[i].$1,
        specs[i].$2,
        specs[i].$3,
        cx + radius * cos(angle),
        cy + radius * sin(angle) * 0.88,
      ));
    }

    _nodes = [
      _NodeData('V2-SIEM', Icons.shield_outlined, _cyan, cx, cy, true),
      ...satellites,
    ];
  }

  // ── Animation controllers ──────────────────────────────────────────

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentCtrl;
  late final AnimationController _glowCtrl;
  late final AnimationController _flowCtrl;

  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _glow;

  int _draggingIndex = -1;

  @override
  void initState() {
    super.initState();
    _initNodes();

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
    _contentFade = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));
    _contentSlide = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentCtrl, curve: Curves.easeOut));

    _glowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _glow = Tween(begin: 0.5, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _flowCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat();
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _contentCtrl.dispose();
    _glowCtrl.dispose();
    _flowCtrl.dispose();
    super.dispose();
  }

  // ── Build ──────────────────────────────────────────────────────────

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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: _buildHeader(),
                  ),
                  const SizedBox(height: 4),
                  Expanded(child: _buildTopologyView()),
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
                onIconChanged: (index) {
                  if (index == 2) context.go(RoutePaths.tasks);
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

  // ── Header ─────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.white.withValues(alpha: 0.10),
                      Colors.white.withValues(alpha: 0.04),
                    ],
                  ),
                  border:
                      Border.all(color: Colors.white.withValues(alpha: 0.10)),
                ),
                child: Icon(
                  Icons.chevron_left_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 24,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildLiveBadge(),
        const SizedBox(height: 8),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment(-0.8, 0),
            end: Alignment(1.0, 0),
            colors: [Colors.white, Color(0xFF93C5FD)],
          ).createShader(bounds),
          child: const Text(
            'Topology',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '8 solutions · live',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }

  Widget _buildLiveBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.healthy,
            boxShadow: [
              BoxShadow(
                color: AppColors.healthy.withValues(alpha: 0.6),
                blurRadius: 6,
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        const Text(
          'LIVE',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: AppColors.healthy,
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '·  PRODUCTION',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.30),
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  // ── Topology view ──────────────────────────────────────────────────

  Widget _buildTopologyView() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;

        final positions =
            _nodes.map((n) => Offset(n.fx * w, n.fy * h)).toList();

        final edges = _starEdges.map((e) {
          final fromR = _nodes[e.$1].isCore ? _siemR : _nodeR;
          final toR = _nodes[e.$2].isCore ? _siemR : _nodeR;
          return (positions[e.$1], fromR, positions[e.$2], toR);
        }).toList();

        return Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedBuilder(
              animation: _flowCtrl,
              builder: (context, _) => CustomPaint(
                size: Size(w, h),
                painter: ConnectionPainter(
                  edges: edges,
                  flow: _flowCtrl.value,
                ),
              ),
            ),
            for (int i = 0; i < _nodes.length; i++)
              _positionedDraggableNode(i, w, h),
          ],
        );
      },
    );
  }

  // ── Draggable node wrapper ─────────────────────────────────────────

  Widget _positionedDraggableNode(int index, double areaW, double areaH) {
    final node = _nodes[index];
    final cx = node.fx * areaW;
    final cy = node.fy * areaH;
    final isBeingDragged = _draggingIndex == index;

    final halfW = node.isCore ? 55.0 : 44.0;
    final halfH = node.isCore ? 62.0 : 42.0;

    return Positioned(
      left: cx - halfW,
      top: cy - halfH,
      child: GestureDetector(
        onPanStart: (_) => setState(() => _draggingIndex = index),
        onPanUpdate: (details) {
          setState(() {
            node.fx += details.delta.dx / areaW;
            node.fy += details.delta.dy / areaH;
            node.fx = node.fx.clamp(0.05, 0.95);
            node.fy = node.fy.clamp(0.02, 0.95);
          });
        },
        onPanEnd: (_) => setState(() => _draggingIndex = -1),
        child: AnimatedScale(
          scale: isBeingDragged ? 1.12 : 1.0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
          child: AnimatedOpacity(
            opacity: isBeingDragged ? 0.85 : 1.0,
            duration: const Duration(milliseconds: 150),
            child: node.isCore ? _buildSiemNode() : _buildRegularNode(node),
          ),
        ),
      ),
    );
  }

  // ── SIEM node (3D floating) ────────────────────────────────────────

  Widget _buildSiemNode() {
    return SizedBox(
      width: 110,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: _cyan.withValues(alpha: 0.12),
              border: Border.all(color: _cyan.withValues(alpha: 0.25)),
            ),
            child: const Text(
              'CORE · TRIGGER',
              style: TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: _cyan,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(height: 6),
          AnimatedBuilder(
            animation: _glow,
            builder: (context, _) => Container(
              width: _siemR * 2,
              height: _siemR * 2,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _cyan.withValues(alpha: 0.22 * _glow.value),
                    blurRadius: 36,
                    spreadRadius: 6,
                  ),
                  BoxShadow(
                    color: _blue.withValues(alpha: 0.14 * _glow.value),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.50),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipOval(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: const Alignment(-0.8, -1.0),
                        end: const Alignment(0.8, 1.0),
                        colors: [
                          _cyan.withValues(alpha: 0.22),
                          _cyan.withValues(alpha: 0.10),
                          _blue.withValues(alpha: 0.06),
                          Colors.white.withValues(alpha: 0.02),
                        ],
                        stops: const [0.0, 0.3, 0.6, 1.0],
                      ),
                      border: Border.all(
                        color: _cyan.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          top: 6,
                          left: 10,
                          child: Container(
                            width: 18,
                            height: 10,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.30),
                                  Colors.white.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const Center(
                          child:
                              Icon(Icons.shield_outlined, color: _cyan, size: 30),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'V2-SIEM',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Splunk',
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }

  // ── Regular node (3D floating glass sphere) ────────────────────────

  Widget _buildRegularNode(_NodeData node) {
    return SizedBox(
      width: 88,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _nodeR * 2,
            height: _nodeR * 2,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: node.accent.withValues(alpha: 0.16),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.50),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
                BoxShadow(
                  color: node.accent.withValues(alpha: 0.06),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: const Alignment(-0.8, -1.0),
                      end: const Alignment(0.8, 1.0),
                      colors: [
                        Colors.white.withValues(alpha: 0.22),
                        Colors.white.withValues(alpha: 0.10),
                        node.accent.withValues(alpha: 0.08),
                        Colors.white.withValues(alpha: 0.02),
                      ],
                      stops: const [0.0, 0.3, 0.6, 1.0],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1.2,
                    ),
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 5,
                        left: 8,
                        child: Container(
                          width: 14,
                          height: 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: RadialGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.28),
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Icon(
                          node.icon,
                          color: node.accent,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            node.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
