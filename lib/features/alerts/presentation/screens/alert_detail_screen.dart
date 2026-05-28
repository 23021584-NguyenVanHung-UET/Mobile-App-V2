import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_glass_card.dart';
import '../../../ai_chat/presentation/screens/chat_screen.dart';
import 'alerts_screen.dart';

class AlertDetailScreen extends StatefulWidget {
  final AlertItem alert;
  const AlertDetailScreen({super.key, required this.alert});

  @override
  State<AlertDetailScreen> createState() => _AlertDetailScreenState();
}

class _AlertDetailScreenState extends State<AlertDetailScreen>
    with TickerProviderStateMixin {
  // Default to T3 for demo — change to UserTier.t2 to see restricted actions
  static const _userTier = _UserTier.t3;

  final _noteController = TextEditingController();
  final _noteFocus = FocusNode();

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
    _noteController.dispose();
    _noteFocus.dispose();
    super.dispose();
  }

  AlertItem get _a => widget.alert;

  Color get _sevColor => switch (_a.severity) {
        'CRITICAL' => const Color(0xFFFF2D55),
        'HIGH' => const Color(0xFFFF334B),
        'MEDIUM' => const Color(0xFFFFA800),
        _ => const Color(0xFF00D4FF),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
                  _buildNoteInput(),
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
                  'Alert Detail',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '1 of 2 Critical alerts',
                  style: TextStyle(
                    fontSize: 11,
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
              color: _sevColor.withValues(alpha: 0.18),
              border: Border.all(color: _sevColor.withValues(alpha: 0.30)),
            ),
            child: Text(
              _a.severity,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: _sevColor,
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
          _buildAlertHeader(),
          const SizedBox(height: 16),
          _buildMetadataBlock(),
          const SizedBox(height: 16),
          _buildMessageBlock(),
          if (_a.source == 'TI') ...[
            const SizedBox(height: 16),
            _buildTiContextBlock(),
          ],
          if (_a.isInfra) ...[
            const SizedBox(height: 16),
            _buildInfraBlock(),
          ],
          const SizedBox(height: 20),
          _buildActionBar(),
          const SizedBox(height: 24),
          _buildSectionLabel('ACTIVITY TIMELINE'),
          const SizedBox(height: 12),
          _buildTimeline(),
          const SizedBox(height: 20),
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

  // ── Alert Header ───────────────────────────────────────────────────

  Widget _buildAlertHeader() {
    final statusColor = switch (_a.status) {
      'Acknowledged' => const Color(0xFF00D4FF),
      'Escalated' => const Color(0xFFFFA800),
      'Closed' => const Color(0xFF00C896),
      _ => Colors.white.withValues(alpha: 0.30),
    };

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
                  color: _sevColor,
                  boxShadow: [
                    BoxShadow(
                      color: _sevColor.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              if (_a.isInfra)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(Icons.build_rounded,
                      size: 14,
                      color: const Color(0xFFFFA800).withValues(alpha: 0.7)),
                ),
              Expanded(
                child: Text(
                  _a.title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: statusColor.withValues(alpha: 0.15),
                ),
                child: Text(
                  _a.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _a.time,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
              const Spacer(),
              Text(
                'ID: ALR-${_a.id.padLeft(4, '0')}',
                style: TextStyle(
                  fontSize: 10,
                  fontFamily: 'monospace',
                  color: Colors.white.withValues(alpha: 0.25),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Metadata Block ─────────────────────────────────────────────────

  Widget _buildMetadataBlock() {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _metaRow('Source', _a.source),
          _divider(),
          _metaRow('Hostname / IP', _a.host),
          _divider(),
          _metaRow('Src IP', '10.0.5.22'),
          _divider(),
          _metaRow('Dst IP', '185.220.101.34'),
          _divider(),
          _metaRow('Organization', 'SOC Operations'),
          _divider(),
          _metaRow('First seen', 'May 28, 2026 · 15:12 UTC'),
        ],
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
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
    return Divider(
      height: 1,
      color: Colors.white.withValues(alpha: 0.06),
    );
  }

  // ── Full Message ───────────────────────────────────────────────────

  Widget _buildMessageBlock() {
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
            'Host 10.0.5.22 initiated outbound connection to known C2 server '
            '185.220.101.34:443 using encrypted TLS channel. Beacon interval '
            'pattern detected at 60-second intervals consistent with Cobalt '
            'Strike framework. Process: svchost.exe (PID 4892). Parent: '
            'powershell.exe. EDR agent flagged anomalous behavior chain: '
            'document open → macro execution → PowerShell download cradle → '
            'persistence via scheduled task.',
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

  // ── TI Context Block ───────────────────────────────────────────────

  Widget _buildTiContextBlock() {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.travel_explore_rounded,
                  size: 16, color: const Color(0xFF00D4FF).withValues(alpha: 0.7)),
              const SizedBox(width: 8),
              Text(
                'THREAT INTELLIGENCE',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.35),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _metaRow('Reputation', 'Malicious (98/100)'),
          _divider(),
          _metaRow('Tags', 'APT29, Cobalt Strike, C2'),
          _divider(),
          _metaRow('Campaign', 'NIGHTOWL-2026'),
          _divider(),
          _metaRow('First reported', 'Apr 12, 2026'),
        ],
      ),
    );
  }

  // ── Infrastructure Alert Block ─────────────────────────────────────

  Widget _buildInfraBlock() {
    return V2GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.build_rounded,
                  size: 16,
                  color: const Color(0xFFFFA800).withValues(alpha: 0.7)),
              const SizedBox(width: 8),
              Text(
                'INFRASTRUCTURE DETAILS',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Colors.white.withValues(alpha: 0.35),
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _metaRow('Service', _a.host),
          _divider(),
          _metaRow('Expiry date', 'Jun 09, 2026'),
          _divider(),
          _metaRow('Days remaining', '12 days'),
          _divider(),
          _metaRow('Certificate issuer', 'Let\'s Encrypt R3'),
        ],
      ),
    );
  }

  // ── C. Action Bar — tier-based ─────────────────────────────────────

  Widget _buildActionBar() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _actionChip(
          icon: Icons.check_circle_outline_rounded,
          label: 'Acknowledge',
          color: const Color(0xFF00D4FF),
          onTap: () => _showSnack('Alert acknowledged'),
        ),
        _actionChip(
          icon: Icons.arrow_upward_rounded,
          label: 'Escalate',
          color: const Color(0xFFFFA800),
          onTap: () => _showConfirmDialog(
            'Escalate Alert',
            'Escalate this alert to T3 analyst?',
            () => _showSnack('Escalated to T3'),
          ),
        ),
        _actionChip(
          icon: Icons.note_add_outlined,
          label: 'Add Note',
          color: Colors.white.withValues(alpha: 0.6),
          onTap: () {
            _noteFocus.requestFocus();
          },
        ),
        _actionChip(
          icon: Icons.auto_awesome_rounded,
          label: 'Ask AI',
          color: const Color(0xFF7C4DFF),
          onTap: () => context.push(
            RoutePaths.aiChat,
            extra: ChatContext(
              contextLabel: 'ALR-${_a.id.padLeft(4, '0')}',
              contextTitle: _a.title,
            ),
          ),
        ),
        if (_userTier == _UserTier.t3) ...[
          _actionChip(
            icon: Icons.person_add_alt_1_rounded,
            label: 'Assign',
            color: const Color(0xFF7C4DFF),
            onTap: () => _showSnack('Assign dialog — coming soon'),
          ),
          _actionChip(
            icon: Icons.cancel_outlined,
            label: 'Close',
            color: const Color(0xFF00C896),
            onTap: () => _showConfirmDialog(
              'Close Alert',
              'Close this alert? Select a reason:',
              () {
                _showSnack('Alert closed');
                if (mounted) context.pop();
              },
            ),
          ),
          if (_a.source == 'EDR' || _a.source == 'SIEM')
            _actionChip(
              icon: Icons.play_arrow_rounded,
              label: 'Run Playbook',
              color: const Color(0xFF1E5EFF),
              onTap: () => _showSnack('Playbook triggered'),
            ),
        ],
      ],
    );
  }

  Widget _actionChip({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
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

  void _showConfirmDialog(String title, String body, VoidCallback onConfirm) {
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
                    color: Color(0xFF00D4FF), fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  // ── D. Activity Timeline ───────────────────────────────────────────

  Widget _buildTimeline() {
    const entries = <(String, String, String, String)>[
      ('SYS', 'System', 'Alert created from EDR detection rule', '15:12'),
      ('TN', 'Tuan Nguyen', 'Acknowledged — investigating C2 traffic', '15:14'),
      ('TN', 'Tuan Nguyen',
          'Confirmed Cobalt Strike beacon. Isolating host via EDR.', '15:18'),
      ('HL', 'Hoang Le', 'Escalated to T3 — potential APT activity', '15:22'),
    ];

    return Column(
      children: [
        for (int i = 0; i < entries.length; i++)
          _timelineEntry(entries[i], isLast: i == entries.length - 1),
      ],
    );
  }

  Widget _timelineEntry((String, String, String, String) entry,
      {bool isLast = false}) {
    final (initials, name, content, time) = entry;
    final isSystem = initials == 'SYS';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isSystem
                        ? Colors.white.withValues(alpha: 0.06)
                        : const Color(0xFF1E5EFF).withValues(alpha: 0.20),
                    border: Border.all(
                      color: isSystem
                          ? Colors.white.withValues(alpha: 0.10)
                          : const Color(0xFF1E5EFF).withValues(alpha: 0.30),
                    ),
                  ),
                  child: Center(
                    child: isSystem
                        ? Icon(Icons.settings_rounded,
                            size: 12,
                            color: Colors.white.withValues(alpha: 0.30))
                        : Text(
                            initials,
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                  ),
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
                        name,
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

  // ── Note Input ─────────────────────────────────────────────────────

  Widget _buildNoteInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 10, 20, MediaQuery.of(context).viewInsets.bottom + 16),
      decoration: BoxDecoration(
        color: const Color(0xFF060A18).withValues(alpha: 0.85),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withValues(alpha: 0.05),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: TextField(
                  controller: _noteController,
                  focusNode: _noteFocus,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Add a note...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.20),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding:
                        const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                if (_noteController.text.trim().isNotEmpty) {
                  _showSnack('Note added');
                  _noteController.clear();
                  _noteFocus.unfocus();
                }
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF2563EB).withValues(alpha: 0.50),
                      const Color(0xFF1040BB).withValues(alpha: 0.35),
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0xFF60A5FA).withValues(alpha: 0.20),
                  ),
                ),
                child: const Icon(Icons.send_rounded,
                    color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _UserTier {
  // ignore: unused_field
  t2,
  t3,
}
