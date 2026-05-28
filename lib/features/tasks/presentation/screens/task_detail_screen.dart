import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_glass_card.dart';
import '../../../ai_chat/presentation/screens/chat_screen.dart';
import 'tasks_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final TaskItem task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen>
    with TickerProviderStateMixin {
  static const _userTier = _Tier.t3;

  late List<bool> _checkStates;

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentCtrl;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _checkStates = widget.task.checklist.map((c) => c.$2).toList();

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

  TaskItem get _t => widget.task;

  Color get _pColor => priorityColor(_t.priority);

  Color get _slaColor => _t.isOverdue
      ? const Color(0xFFFF2D55)
      : _t.slaPct >= 0.80
          ? const Color(0xFFFFA800)
          : const Color(0xFF00C896);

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
                  const SizedBox(height: 12),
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Task Detail',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  _t.id,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: _pColor.withValues(alpha: 0.18),
              border: Border.all(color: _pColor.withValues(alpha: 0.30)),
            ),
            child: Text(
              priorityLabel(_t.priority),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _pColor,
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
          _buildTaskHeader(),
          const SizedBox(height: 16),
          _buildSlaBlock(),
          const SizedBox(height: 16),
          _buildWorkflowStepper(),
          const SizedBox(height: 16),
          _buildDescription(),
          const SizedBox(height: 16),
          _buildArtifacts(),
          const SizedBox(height: 20),
          _sectionLabel('CHECKLIST'),
          const SizedBox(height: 12),
          _buildChecklist(),
          const SizedBox(height: 20),
          _buildActionBar(),
          const SizedBox(height: 24),
          _sectionLabel('AUDIT TRAIL'),
          const SizedBox(height: 12),
          _buildAuditTrail(),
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

  // ── Task Header ────────────────────────────────────────────────────

  Widget _buildTaskHeader() {
    final wColor = workflowColor(_t.workflow);

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _pColor,
                  boxShadow: [
                    BoxShadow(
                      color: _pColor.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _t.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _chipBadge(workflowLabel(_t.workflow), wColor),
              const SizedBox(width: 8),
              _chipBadge(_t.source, const Color(0xFF1E5EFF)),
              const Spacer(),
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF1E5EFF).withValues(alpha: 0.20),
                  border: Border.all(
                      color: const Color(0xFF1E5EFF).withValues(alpha: 0.30)),
                ),
                child: Center(
                  child: Text(
                    _t.assigneeInitials,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _t.assignee,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chipBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.15),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  // ── B. SLA Block ───────────────────────────────────────────────────

  Widget _buildSlaBlock() {
    final borderColor = _t.isOverdue
        ? const Color(0xFFFF2D55).withValues(alpha: 0.30)
        : Colors.white.withValues(alpha: 0.14);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: V2GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 16, color: _slaColor),
                const SizedBox(width: 8),
                Text(
                  'SLA STATUS',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: Colors.white.withValues(alpha: 0.35),
                    letterSpacing: 1.0,
                  ),
                ),
                const Spacer(),
                Text(
                  _t.slaRemaining,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: _slaColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 8,
                child: Stack(
                  children: [
                    Container(
                        color: Colors.white.withValues(alpha: 0.06)),
                    FractionallySizedBox(
                      widthFactor: _t.slaPct.clamp(0.0, 1.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          gradient: LinearGradient(
                            colors: [
                              _slaColor.withValues(alpha: 0.8),
                              _slaColor.withValues(alpha: 0.5),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: _slaColor.withValues(alpha: 0.4),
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
            const SizedBox(height: 14),
            _metaRow('Deadline', _t.deadline),
            _divider(),
            _metaRow('Target', _t.slaTarget),
            _divider(),
            _metaRow('Used', '${(_t.slaPct * 100).toInt()}% of SLA budget'),
          ],
        ),
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.35),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Divider(height: 1, color: Colors.white.withValues(alpha: 0.06));
  }

  // ── C. Workflow Stepper ────────────────────────────────────────────

  Widget _buildWorkflowStepper() {
    const steps = [TaskWorkflow.open, TaskWorkflow.inProgress, TaskWorkflow.resolved];
    final currentIdx = steps.indexOf(_t.workflow);

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              for (int i = 0; i < steps.length; i++) ...[
                Expanded(child: _stepNode(steps[i], i, currentIdx)),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: i < currentIdx
                          ? const Color(0xFF00C896).withValues(alpha: 0.5)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          _buildWorkflowAction(currentIdx),
        ],
      ),
    );
  }

  Widget _stepNode(TaskWorkflow step, int idx, int currentIdx) {
    final isDone = idx < currentIdx;
    final isCurrent = idx == currentIdx;
    final color = isDone
        ? const Color(0xFF00C896)
        : isCurrent
            ? workflowColor(step)
            : Colors.white.withValues(alpha: 0.15);

    return Column(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withValues(alpha: isDone ? 0.25 : isCurrent ? 0.20 : 0.08),
            border: Border.all(color: color.withValues(alpha: 0.50)),
          ),
          child: Icon(
            isDone ? Icons.check_rounded : Icons.circle,
            size: isDone ? 14 : 8,
            color: color,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          workflowLabel(step),
          style: TextStyle(
            fontSize: 9,
            fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w500,
            color: isCurrent ? Colors.white : Colors.white.withValues(alpha: 0.35),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkflowAction(int currentIdx) {
    final isOpen = currentIdx == 0;
    final isInProgress = currentIdx == 1;
    final isResolved = currentIdx == 2;

    if (isResolved) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_rounded,
              size: 16, color: const Color(0xFF00C896).withValues(alpha: 0.7)),
          const SizedBox(width: 6),
          Text(
            'Task completed',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF00C896).withValues(alpha: 0.8),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () {
              if (isOpen) {
                _showSnack('Task started — status changed to In Progress');
              } else if (isInProgress) {
                _showResolveDialog();
              }
            },
            child: V2GlassCard(
              borderRadius: 12,
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2563EB).withValues(alpha: 0.40),
                      const Color(0xFF1040BB).withValues(alpha: 0.25),
                    ],
                  ),
                ),
                child: Center(
                  child: Text(
                    isOpen ? 'Start Working' : 'Mark Resolved',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_userTier == _Tier.t3) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showSnack('Reassign — coming soon'),
            child: V2GlassCard(
              borderRadius: 12,
              child: SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.person_add_alt_1_rounded,
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.7),
                    size: 18),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showConfirm(
              'Escalate to Manager',
              'Escalate this task to management?',
              () => _showSnack('Escalated to manager'),
            ),
            child: V2GlassCard(
              borderRadius: 12,
              child: SizedBox(
                width: 42,
                height: 42,
                child: Icon(Icons.arrow_upward_rounded,
                    color: const Color(0xFFFFA800).withValues(alpha: 0.7),
                    size: 18),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // ── Description ────────────────────────────────────────────────────

  Widget _buildDescription() {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DESCRIPTION',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.35),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _t.description,
            style: TextStyle(
              fontSize: 13,
              color: Colors.white.withValues(alpha: 0.70),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ── Artifacts ──────────────────────────────────────────────────────

  Widget _buildArtifacts() {
    const artifacts = <(IconData, String, String)>[
      (Icons.computer_rounded, 'Host', 'HOST-DC-01'),
      (Icons.language_rounded, 'Src IP', '10.0.5.22'),
      (Icons.travel_explore_rounded, 'Dst IP', '185.220.101.34'),
      (Icons.fingerprint_rounded, 'Hash', 'a3f2...c8d1'),
      (Icons.person_outline_rounded, 'User', 'svc_admin'),
    ];

    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ARTIFACTS',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.35),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: artifacts.map((a) {
              final (icon, label, value) = a;
              return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white.withValues(alpha: 0.04),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon,
                        size: 13,
                        color: Colors.white.withValues(alpha: 0.35)),
                    const SizedBox(width: 6),
                    Text(
                      '$label: ',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'monospace',
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ── D. Checklist ───────────────────────────────────────────────────

  Widget _buildChecklist() {
    return V2GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Column(
        children: [
          for (int i = 0; i < _t.checklist.length; i++) ...[
            _checkRow(i),
            if (i < _t.checklist.length - 1)
              Divider(
                  height: 1,
                  indent: 36,
                  color: Colors.white.withValues(alpha: 0.06)),
          ],
        ],
      ),
    );
  }

  Widget _checkRow(int index) {
    final (label, _) = _t.checklist[index];
    final checked = _checkStates[index];

    return GestureDetector(
      onTap: () => setState(() => _checkStates[index] = !_checkStates[index]),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: checked
                    ? const Color(0xFF00C896).withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.04),
                border: Border.all(
                  color: checked
                      ? const Color(0xFF00C896).withValues(alpha: 0.50)
                      : Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: checked
                  ? const Icon(Icons.check_rounded,
                      size: 13, color: Color(0xFF00C896))
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: checked ? FontWeight.w400 : FontWeight.w600,
                  color: checked
                      ? Colors.white.withValues(alpha: 0.30)
                      : Colors.white.withValues(alpha: 0.75),
                  decoration:
                      checked ? TextDecoration.lineThrough : null,
                  decorationColor: Colors.white.withValues(alpha: 0.20),
                ),
              ),
            ),
            if (checked)
              Text(
                '15:18',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.20),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Action Bar ─────────────────────────────────────────────────────

  Widget _buildActionBar() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _actionChip(
          Icons.link_rounded,
          'View Alert',
          const Color(0xFF00D4FF),
          () => _showSnack('Navigating to linked alert'),
        ),
        _actionChip(
          Icons.note_add_outlined,
          'Add Note',
          Colors.white.withValues(alpha: 0.6),
          () => _showSnack('Note dialog — coming soon'),
        ),
        _actionChip(
          Icons.auto_awesome_rounded,
          'Ask AI',
          const Color(0xFF7C4DFF),
          () => context.push(
            RoutePaths.aiChat,
            extra: ChatContext(
              contextLabel: _t.id,
              contextTitle: _t.title,
            ),
          ),
        ),
        if (_t.isOverdue)
          _actionChip(
            Icons.warning_amber_rounded,
            'Breach Reason',
            const Color(0xFFFF2D55),
            () => _showSnack('Breach reason required before resolve'),
          ),
      ],
    );
  }

  Widget _actionChip(
      IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: V2GlassCard(
        borderRadius: 12,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── E. Audit Trail ─────────────────────────────────────────────────

  Widget _buildAuditTrail() {
    const entries = <(_AuditType, String, String, String)>[
      (
        _AuditType.sla,
        'System',
        'SLA warning — 20% time remaining',
        '15:22',
      ),
      (
        _AuditType.note,
        'Tuan Nguyen',
        'Cobalt Strike beacon confirmed. C2 IP added to blocklist.',
        '15:18',
      ),
      (
        _AuditType.status,
        'Tuan Nguyen',
        'Status changed: Open → In Progress',
        '15:14',
      ),
      (
        _AuditType.assignment,
        'System',
        'Assigned to Tuan Nguyen via XSOAR auto-assign',
        '15:12',
      ),
      (
        _AuditType.status,
        'Cortex XSOAR',
        'Task created from playbook "Ransomware Response"',
        '15:12',
      ),
    ];

    return Column(
      children: [
        for (int i = 0; i < entries.length; i++)
          _auditEntry(entries[i], isLast: i == entries.length - 1),
      ],
    );
  }

  Widget _auditEntry((_AuditType, String, String, String) entry,
      {bool isLast = false}) {
    final (type, actor, content, time) = entry;
    final isSystem = actor == 'System' || actor == 'Cortex XSOAR';

    final (IconData icon, Color color) = switch (type) {
      _AuditType.status => (Icons.swap_horiz_rounded, const Color(0xFF8B95FF)),
      _AuditType.note => (Icons.edit_note_rounded, Colors.white.withValues(alpha: 0.5)),
      _AuditType.assignment => (Icons.person_add_alt_1_rounded, const Color(0xFF1E5EFF)),
      _AuditType.sla => (Icons.schedule_rounded, const Color(0xFFFFA800)),
    };

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.12),
                    border: Border.all(color: color.withValues(alpha: 0.25)),
                  ),
                  child: Icon(icon, size: 12, color: color),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        actor,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight:
                              isSystem ? FontWeight.w500 : FontWeight.w700,
                          color: Colors.white.withValues(
                              alpha: isSystem ? 0.40 : 0.75),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    content,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.50),
                      height: 1.4,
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

  // ── Helpers ────────────────────────────────────────────────────────

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: const Color(0xFF0A0E1F),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showConfirm(String title, String body, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0F1328),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: Text(title,
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
        content: Text(body,
            style: TextStyle(
                fontSize: 13,
                color: Colors.white.withValues(alpha: 0.55))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: const Text('Confirm',
                style: TextStyle(
                    color: Color(0xFF00D4FF),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  void _showResolveDialog() {
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF0F1328),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
        ),
        title: const Text('Mark Resolved',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add a resolution note:',
                style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.55))),
            const SizedBox(height: 12),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white.withValues(alpha: 0.05),
                border: Border.all(
                    color: Colors.white.withValues(alpha: 0.10)),
              ),
              child: TextField(
                controller: noteCtrl,
                maxLines: 3,
                style: const TextStyle(
                    fontSize: 13, color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Describe resolution...',
                  hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.20)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.45))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnack('Task resolved');
            },
            child: const Text('Resolve',
                style: TextStyle(
                    color: Color(0xFF00C896),
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

enum _AuditType { status, note, assignment, sla }

enum _Tier {
  // ignore: unused_field
  t2,
  t3,
}
