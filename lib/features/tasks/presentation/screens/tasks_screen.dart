import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

// ─── Enums & Data ──────────────────────────────────────────────────────

enum _TaskStatus { todo, inProgress, review }

enum _Severity { critical, high, medium, low }

class _TaskData {
  final String id;
  final _TaskStatus status;
  final _Severity severity;
  final String title;
  final String elapsed;
  final int progress;
  final int total;
  final bool breachWarning;

  const _TaskData({
    required this.id,
    required this.status,
    required this.severity,
    required this.title,
    required this.elapsed,
    required this.progress,
    required this.total,
    this.breachWarning = false,
  });
}

Color _severityColor(_Severity s) => switch (s) {
      _Severity.critical => const Color(0xFFFF2D55),
      _Severity.high => const Color(0xFFFF6B35),
      _Severity.medium => const Color(0xFFFFB020),
      _Severity.low => const Color(0xFF00C896),
    };

String _severityLabel(_Severity s) => switch (s) {
      _Severity.critical => 'P1',
      _Severity.high => 'P2',
      _Severity.medium => 'P3',
      _Severity.low => 'P4',
    };

Color _statusColor(_TaskStatus s) => switch (s) {
      _TaskStatus.todo => const Color(0xFF8B95FF),
      _TaskStatus.inProgress => const Color(0xFFFFB020),
      _TaskStatus.review => const Color(0xFF00C896),
    };

String _statusLabel(_TaskStatus s) => switch (s) {
      _TaskStatus.todo => 'To Do',
      _TaskStatus.inProgress => 'Active',
      _TaskStatus.review => 'Review',
    };

const _tasks = <_TaskData>[
  _TaskData(
    id: 'T-001',
    status: _TaskStatus.inProgress,
    severity: _Severity.critical,
    title: 'Brute-force on VPN gateway',
    elapsed: '2h 15m',
    progress: 3,
    total: 5,
    breachWarning: true,
  ),
  _TaskData(
    id: 'T-002',
    status: _TaskStatus.todo,
    severity: _Severity.high,
    title: 'Suspicious outbound traffic',
    elapsed: '45m',
    progress: 0,
    total: 4,
    breachWarning: true,
  ),
  _TaskData(
    id: 'T-003',
    status: _TaskStatus.review,
    severity: _Severity.medium,
    title: 'Firewall rules update',
    elapsed: '1h 30m',
    progress: 4,
    total: 4,
  ),
  _TaskData(
    id: 'T-004',
    status: _TaskStatus.todo,
    severity: _Severity.low,
    title: 'IR runbook updates',
    elapsed: '15m',
    progress: 1,
    total: 3,
  ),
  _TaskData(
    id: 'T-005',
    status: _TaskStatus.inProgress,
    severity: _Severity.high,
    title: 'Malware sample analysis',
    elapsed: '1h 05m',
    progress: 2,
    total: 6,
  ),
  _TaskData(
    id: 'T-006',
    status: _TaskStatus.review,
    severity: _Severity.medium,
    title: 'PAM policy validation',
    elapsed: '3h 20m',
    progress: 3,
    total: 3,
  ),
  _TaskData(
    id: 'T-007',
    status: _TaskStatus.todo,
    severity: _Severity.high,
    title: 'NIPS alert spike triage',
    elapsed: '20m',
    progress: 0,
    total: 4,
  ),
  _TaskData(
    id: 'T-008',
    status: _TaskStatus.review,
    severity: _Severity.critical,
    title: 'Endpoint containment verify',
    elapsed: '4h 10m',
    progress: 5,
    total: 5,
  ),
];

// ─── Screen ────────────────────────────────────────────────────────────

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with TickerProviderStateMixin {
  static const _cyan = Color(0xFF00D4FF);
  static const _blue = Color(0xFF1E5EFF);

  int _activeFilter = 0;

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

  List<_TaskData> get _filteredTasks {
    if (_activeFilter == 0) return _tasks;
    final status = [
      _TaskStatus.todo,
      _TaskStatus.inProgress,
      _TaskStatus.review,
    ][_activeFilter - 1];
    return _tasks.where((t) => t.status == status).toList();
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildSlaWarning(),
                  const SizedBox(height: 16),
                  _buildFilterChips(),
                  const SizedBox(height: 12),
                  Expanded(child: _buildTaskList()),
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
                initialIcon: 2,
                onIconChanged: (index) {
                  if (index == 0) context.go(RoutePaths.home);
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  color: _blue.withValues(alpha: 0.12),
                  border: Border.all(color: _blue.withValues(alpha: 0.25)),
                ),
                child: Text(
                  'SOAR · PagerDuty',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: _cyan.withValues(alpha: 0.8),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const Spacer(),
              V2GlassCard(
                borderRadius: 12,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.search_rounded,
                      color: Colors.white.withValues(alpha: 0.6), size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              begin: Alignment(-0.8, 0),
              end: Alignment(1.0, 0),
              colors: [Colors.white, Color(0xFF93C5FD)],
            ).createShader(bounds),
            child: const Text(
              'Tasks',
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
            '${_tasks.length} active · ${_tasks.where((t) => t.breachWarning).length} at risk',
            style: TextStyle(
                fontSize: 12, color: Colors.white.withValues(alpha: 0.35)),
          ),
        ],
      ),
    );
  }

  // ── SLA Warning ────────────────────────────────────────────────────

  Widget _buildSlaWarning() {
    final breachCount = _tasks.where((t) => t.breachWarning).length;
    if (breachCount == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: V2GlassCard(
        glowColor: const Color(0xFFFF2D55),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFF2D55).withValues(alpha: 0.18),
              ),
              child: const Icon(Icons.schedule_rounded,
                  color: Color(0xFFFF7A8A), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$breachCount SLA at risk',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFFF7A8A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Near deadline',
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
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: const Color(0xFFFF2D55).withValues(alpha: 0.18),
                border: Border.all(
                    color: const Color(0xFFFF2D55).withValues(alpha: 0.3)),
              ),
              child: const Text(
                'View',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFFF7A8A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Filter Chips ───────────────────────────────────────────────────

  Widget _buildFilterChips() {
    final filters = <(String, int, Color)>[
      ('All', _tasks.length, Colors.white),
      (
        'To Do',
        _tasks.where((t) => t.status == _TaskStatus.todo).length,
        _statusColor(_TaskStatus.todo)
      ),
      (
        'Active',
        _tasks.where((t) => t.status == _TaskStatus.inProgress).length,
        _statusColor(_TaskStatus.inProgress)
      ),
      (
        'Review',
        _tasks.where((t) => t.status == _TaskStatus.review).length,
        _statusColor(_TaskStatus.review)
      ),
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        itemCount: filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final (label, count, dotColor) = filters[index];
          final active = _activeFilter == index;
          return GestureDetector(
            onTap: () => setState(() => _activeFilter = index),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: active
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.30),
                              _blue.withValues(alpha: 0.18),
                            ],
                          )
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.12),
                              Colors.white.withValues(alpha: 0.04),
                            ],
                          ),
                    border: Border.all(
                      color: active
                          ? Colors.white.withValues(alpha: 0.30)
                          : Colors.white.withValues(alpha: 0.10),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              dotColor.withValues(alpha: active ? 1.0 : 0.5),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$label $count',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.w400,
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Task List ──────────────────────────────────────────────────────

  Widget _buildTaskList() {
    final tasks = _filteredTasks;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 100),
      itemCount: tasks.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) => _buildTaskCard(tasks[index]),
    );
  }

  Widget _buildTaskCard(_TaskData task) {
    final sevColor = _severityColor(task.severity);
    final statColor = _statusColor(task.status);
    final progressFraction =
        task.total > 0 ? task.progress / task.total : 0.0;

    return V2GlassCard(
      glowColor: sevColor,
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 3.5,
              decoration: BoxDecoration(
                color: sevColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  bottomLeft: Radius.circular(24),
                ),
                boxShadow: [
                  BoxShadow(
                    color: sevColor.withValues(alpha: 0.4),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildBadge(_statusLabel(task.status), statColor),
                        const SizedBox(width: 6),
                        _buildBadge(_severityLabel(task.severity), sevColor),
                        if (task.breachWarning) ...[
                          const SizedBox(width: 6),
                          Icon(Icons.warning_amber_rounded,
                              size: 14,
                              color: const Color(0xFFFF2D55)
                                  .withValues(alpha: 0.7)),
                        ],
                        const Spacer(),
                        Text(
                          task.elapsed,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.40),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progressFraction,
                              minHeight: 4,
                              backgroundColor:
                                  Colors.white.withValues(alpha: 0.08),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                progressFraction >= 1.0
                                    ? const Color(0xFF00C896)
                                    : _cyan.withValues(alpha: 0.7),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          '${task.progress}/${task.total}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Colors.white.withValues(alpha: 0.45),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}
