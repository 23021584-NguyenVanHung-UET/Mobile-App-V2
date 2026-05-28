import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

// ── Data model ───────────────────────────────────────────────────────

enum TaskPriority { p1, p2, p3 }

enum TaskWorkflow { open, inProgress, resolved }

class TaskItem {
  final String id;
  final TaskPriority priority;
  final TaskWorkflow workflow;
  final String title;
  final String source;
  final String assignee;
  final String assigneeInitials;
  final String slaRemaining;
  final double slaPct;
  final bool isOverdue;
  final String slaTarget;
  final String deadline;
  final String description;
  final List<(String, bool)> checklist;

  const TaskItem({
    required this.id,
    required this.priority,
    required this.workflow,
    required this.title,
    required this.source,
    required this.assignee,
    required this.assigneeInitials,
    required this.slaRemaining,
    required this.slaPct,
    this.isOverdue = false,
    required this.slaTarget,
    required this.deadline,
    required this.description,
    required this.checklist,
  });
}

Color priorityColor(TaskPriority p) => switch (p) {
      TaskPriority.p1 => const Color(0xFFFF2D55),
      TaskPriority.p2 => const Color(0xFFFF6B35),
      TaskPriority.p3 => const Color(0xFFFFA800),
    };

String priorityLabel(TaskPriority p) => switch (p) {
      TaskPriority.p1 => 'P1',
      TaskPriority.p2 => 'P2',
      TaskPriority.p3 => 'P3',
    };

Color workflowColor(TaskWorkflow w) => switch (w) {
      TaskWorkflow.open => const Color(0xFF8B95FF),
      TaskWorkflow.inProgress => const Color(0xFFFFA800),
      TaskWorkflow.resolved => const Color(0xFF00C896),
    };

String workflowLabel(TaskWorkflow w) => switch (w) {
      TaskWorkflow.open => 'Open',
      TaskWorkflow.inProgress => 'In Progress',
      TaskWorkflow.resolved => 'Resolved',
    };

const mockTasks = <TaskItem>[
  TaskItem(
    id: 'INC-4021',
    priority: TaskPriority.p1,
    workflow: TaskWorkflow.inProgress,
    title: 'Ransomware containment — HOST-DC-01',
    source: 'Cortex XSOAR',
    assignee: 'Tuan Nguyen',
    assigneeInitials: 'TN',
    slaRemaining: '1h 22m left',
    slaPct: 0.72,
    slaTarget: 'Response: 1h / Resolution: 4h',
    deadline: 'May 28, 2026 · 16:30 UTC',
    description:
        'Endpoint HOST-DC-01 triggered ransomware detection. Cobalt Strike '
        'beacon confirmed. Isolate endpoint, collect memory dump, block C2 '
        'IP at firewall, notify CISO.',
    checklist: [
      ('Isolate endpoint via EDR', true),
      ('Collect memory dump', true),
      ('Block C2 IP at firewall', false),
      ('Notify CISO and stakeholders', false),
      ('Document initial findings', false),
    ],
  ),
  TaskItem(
    id: 'INC-4019',
    priority: TaskPriority.p1,
    workflow: TaskWorkflow.open,
    title: 'Brute force SSH — 1,200 attempts on VPN GW',
    source: 'PagerDuty',
    assignee: 'Hoang Le',
    assigneeInitials: 'HL',
    slaRemaining: 'Overdue 32m',
    slaPct: 1.0,
    isOverdue: true,
    slaTarget: 'Response: 30m / Resolution: 2h',
    deadline: 'May 28, 2026 · 14:45 UTC',
    description:
        'PagerDuty alert triggered from SIEM correlation rule. Source IP '
        '192.168.1.50 performing SSH brute force against VPN gateway. '
        'Investigate source, block IP, verify no successful auth.',
    checklist: [
      ('Verify source IP and geolocation', false),
      ('Block IP at perimeter firewall', false),
      ('Check for successful logins', false),
      ('Reset affected credentials', false),
    ],
  ),
  TaskItem(
    id: 'INC-4018',
    priority: TaskPriority.p2,
    workflow: TaskWorkflow.inProgress,
    title: 'Suspicious DNS tunneling investigation',
    source: 'Cortex XSOAR',
    assignee: 'Tuan Nguyen',
    assigneeInitials: 'TN',
    slaRemaining: '5h 40m left',
    slaPct: 0.41,
    slaTarget: 'Response: 2h / Resolution: 12h',
    deadline: 'May 28, 2026 · 21:00 UTC',
    description:
        'DNS exfiltration pattern detected from 10.0.3.18. High volume of '
        'TXT record queries to suspicious domain. Analyze DNS logs, check '
        'endpoint for malware, block domain.',
    checklist: [
      ('Analyze DNS query logs', true),
      ('Identify affected endpoints', true),
      ('Block suspicious domain', false),
      ('Run malware scan on endpoint', false),
      ('Verify no data exfiltration', false),
      ('Update threat intel feed', false),
    ],
  ),
  TaskItem(
    id: 'INC-4015',
    priority: TaskPriority.p2,
    workflow: TaskWorkflow.open,
    title: 'WAF SQL injection rule tuning',
    source: 'PagerDuty',
    assignee: 'Minh Pham',
    assigneeInitials: 'MP',
    slaRemaining: '3h 10m left',
    slaPct: 0.58,
    slaTarget: 'Response: 2h / Resolution: 8h',
    deadline: 'May 28, 2026 · 18:30 UTC',
    description:
        'High volume of SQL injection attempts blocked by WAF on /api/auth. '
        'Tune rules to reduce false positives while maintaining protection.',
    checklist: [
      ('Review WAF logs for pattern', false),
      ('Update SQL injection rules', false),
      ('Test with known payloads', false),
    ],
  ),
  TaskItem(
    id: 'INC-4012',
    priority: TaskPriority.p3,
    workflow: TaskWorkflow.inProgress,
    title: 'Firewall rule cleanup — quarterly review',
    source: 'Cortex XSOAR',
    assignee: 'Hoang Le',
    assigneeInitials: 'HL',
    slaRemaining: '2d 4h left',
    slaPct: 0.18,
    slaTarget: 'Resolution: 72h',
    deadline: 'May 30, 2026 · 17:00 UTC',
    description:
        'Quarterly firewall rule audit. Remove deprecated rules, update '
        'documentation, verify compliance with security policy.',
    checklist: [
      ('Export current ruleset', true),
      ('Identify unused rules', true),
      ('Remove deprecated rules', false),
      ('Update documentation', false),
      ('Verify compliance', false),
    ],
  ),
  TaskItem(
    id: 'INC-4010',
    priority: TaskPriority.p2,
    workflow: TaskWorkflow.resolved,
    title: 'Endpoint containment verification',
    source: 'Cortex XSOAR',
    assignee: 'Tuan Nguyen',
    assigneeInitials: 'TN',
    slaRemaining: 'Completed',
    slaPct: 0.65,
    slaTarget: 'Response: 1h / Resolution: 4h',
    deadline: 'May 28, 2026 · 12:00 UTC',
    description: 'Verify endpoint isolation after malware detection.',
    checklist: [
      ('Verify EDR isolation status', true),
      ('Confirm network disconnect', true),
      ('Collect forensic artifacts', true),
      ('Document and close', true),
    ],
  ),
];

// ── Screen ───────────────────────────────────────────────────────────

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen>
    with TickerProviderStateMixin {
  static const _cyan = Color(0xFF00D4FF);
  static const _blue = Color(0xFF1E5EFF);

  final _filters = ['All', 'My Tasks', 'Overdue', 'Breaching'];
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

  int get _openCount =>
      mockTasks.where((t) => t.workflow != TaskWorkflow.resolved).length;

  int get _breachCount =>
      mockTasks.where((t) => t.isOverdue || t.slaPct >= 0.80).length;

  List<TaskItem> get _filtered {
    var list = List<TaskItem>.from(mockTasks);
    switch (_activeFilter) {
      case 1:
        list = list.where((t) => t.assigneeInitials == 'TN').toList();
      case 2:
        list = list.where((t) => t.isOverdue).toList();
      case 3:
        list = list
            .where((t) => t.slaPct >= 0.80 && !t.isOverdue)
            .toList();
    }
    list.sort((a, b) {
      if (a.isOverdue && !b.isOverdue) return -1;
      if (!a.isOverdue && b.isOverdue) return 1;
      return b.slaPct.compareTo(a.slaPct);
    });
    return list;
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
                    child: _buildFilterPills(),
                  ),
                  const SizedBox(height: 14),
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
                  if (index == 1) context.go(RoutePaths.alerts);
                  if (index == 3) context.go(RoutePaths.aiSessions);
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

  // ── Top Bar ────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Text(
            'Tasks',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: _blue.withValues(alpha: 0.20),
            ),
            child: Text(
              '$_openCount open',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF93C5FD),
              ),
            ),
          ),
          if (_breachCount > 0) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: const Color(0xFFFF2D55).withValues(alpha: 0.20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule_rounded,
                      size: 11, color: Color(0xFFFF7A8A)),
                  const SizedBox(width: 4),
                  Text(
                    '$_breachCount SLA',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFFF7A8A),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Spacer(),
          V2GlassCard(
            borderRadius: 11,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(Icons.sort_rounded,
                  color: Colors.white.withValues(alpha: 0.6), size: 18),
            ),
          ),
        ],
      ),
    );
  }

  // ── Filter Pills ───────────────────────────────────────────────────

  Widget _buildFilterPills() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final label = _filters[i];
          final selected = _activeFilter == i;
          final color = i == 2
              ? const Color(0xFFFF2D55)
              : i == 3
                  ? const Color(0xFFFFA800)
                  : _cyan;
          return GestureDetector(
            onTap: () => setState(() => _activeFilter = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                color: selected
                    ? color.withValues(alpha: 0.20)
                    : Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                  color: selected
                      ? color.withValues(alpha: 0.40)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected
                        ? color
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

  // ── Task List ──────────────────────────────────────────────────────

  Widget _buildTaskList() {
    final tasks = _filtered;
    if (tasks.isEmpty) {
      return Center(
        child: Text(
          'No tasks matching filter',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.25),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _buildTaskCard(tasks[i]),
      ),
    );
  }

  Widget _buildTaskCard(TaskItem task) {
    final pColor = priorityColor(task.priority);
    final wColor = workflowColor(task.workflow);
    final slaColor = task.isOverdue
        ? const Color(0xFFFF2D55)
        : task.slaPct >= 0.80
            ? const Color(0xFFFFA800)
            : const Color(0xFF00C896);
    final checkedCount = task.checklist.where((c) => c.$2).length;

    return GestureDetector(
      onTap: () => context.push(RoutePaths.taskDetail, extra: task),
      child: V2GlassCard(
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 3.5,
                decoration: BoxDecoration(
                  color: pColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(22),
                    bottomLeft: Radius.circular(22),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: pColor.withValues(alpha: 0.4),
                      blurRadius: 6,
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
                      // Row 1: badges + assignee
                      Row(
                        children: [
                          _badge(priorityLabel(task.priority), pColor),
                          const SizedBox(width: 6),
                          _badge(workflowLabel(task.workflow), wColor),
                          const SizedBox(width: 6),
                          Text(
                            task.source,
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white.withValues(alpha: 0.30),
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _blue.withValues(alpha: 0.20),
                              border: Border.all(
                                  color: _blue.withValues(alpha: 0.30)),
                            ),
                            child: Center(
                              child: Text(
                                task.assigneeInitials,
                                style: const TextStyle(
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Row 2: title
                      Text(
                        task.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      // Row 3: SLA countdown + checklist progress
                      Row(
                        children: [
                          Icon(Icons.schedule_rounded,
                              size: 13, color: slaColor),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              task.slaRemaining,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: slaColor,
                              ),
                            ),
                          ),
                          Text(
                            '$checkedCount/${task.checklist.length}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.white.withValues(alpha: 0.35),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // SLA progress bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: SizedBox(
                          height: 4,
                          child: Stack(
                            children: [
                              Container(
                                color: Colors.white.withValues(alpha: 0.06),
                              ),
                              FractionallySizedBox(
                                widthFactor: task.slaPct.clamp(0.0, 1.0),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    color: slaColor,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            slaColor.withValues(alpha: 0.4),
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _badge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color.withValues(alpha: 0.30)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
