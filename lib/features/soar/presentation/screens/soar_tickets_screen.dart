import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/v2_glass_card.dart';

// ── Data model ──────────────────────────────────────────────────────

class _Ticket {
  final int id;
  final String alert;
  final String severity;
  final String srcIp;
  final String soarStatus;
  final String actions;
  final String duration;
  final String sla;
  final String time;
  final List<_Execution> executions;

  const _Ticket({
    required this.id,
    required this.alert,
    required this.severity,
    required this.srcIp,
    required this.soarStatus,
    required this.actions,
    required this.duration,
    required this.sla,
    required this.time,
    this.executions = const [],
  });
}

class _Execution {
  final String status;
  final String mode;
  final String srcIp;
  final String playbook;
  final String actions;
  final String duration;
  final String time;

  const _Execution({
    required this.status,
    required this.mode,
    required this.srcIp,
    required this.playbook,
    required this.actions,
    required this.duration,
    required this.time,
  });
}

const _mockTickets = <_Ticket>[
  _Ticket(
    id: 14508,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '172.170.252.255',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '40.0s',
    sla: 'BREACHED',
    time: '19:31',
    executions: [
      _Execution(
        status: 'PARTIAL',
        mode: 'AUTOMATIC',
        srcIp: '172.170.252.255',
        playbook: 'Playbook to solve Web application attack from network',
        actions: '8/9',
        duration: '29.5s',
        time: '19:31:33',
      ),
      _Execution(
        status: 'PARTIAL',
        mode: 'MANUAL',
        srcIp: '172.170.252.255',
        playbook: 'Playbook to solve Web application attack from network',
        actions: '0/1',
        duration: '3ms',
        time: '19:30:55',
      ),
    ],
  ),
  _Ticket(
    id: 14507,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '42.113.243.44',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '40.1s',
    sla: 'BREACHED',
    time: '19:16',
    executions: [
      _Execution(
        status: 'PARTIAL',
        mode: 'AUTOMATIC',
        srcIp: '42.113.243.44',
        playbook: 'Playbook to solve Web application attack from network',
        actions: '8/9',
        duration: '29.5s',
        time: '19:16:18',
      ),
    ],
  ),
  _Ticket(
    id: 14506,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '20.226.24.199',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '39.5s',
    sla: 'BREACHED',
    time: '18:32',
  ),
  _Ticket(
    id: 14505,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '116.97.10.187',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '40.0s',
    sla: 'BREACHED',
    time: '16:29',
  ),
  _Ticket(
    id: 14504,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '66.249.73.65',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '37.8s',
    sla: 'BREACHED',
    time: '16:05',
  ),
  _Ticket(
    id: 14503,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '10.101.101.219',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '18.0s',
    sla: 'BREACHED',
    time: '15:59',
  ),
  _Ticket(
    id: 14502,
    alert: '[V2Secure] Web Application Attacks from WAF log',
    severity: 'HIGH',
    srcIp: '185.177.72.54',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '39.6s',
    sla: 'BREACHED',
    time: '15:39',
  ),
  _Ticket(
    id: 14501,
    alert: '[V2Secure] A Network attack is detected from network',
    severity: 'HIGH',
    srcIp: '163.223.58.66',
    soarStatus: 'COMPLETED',
    actions: '8/10',
    duration: '37.8s',
    sla: 'BREACHED',
    time: '15:35',
  ),
];

// ── Screen ──────────────────────────────────────────────────────────

class SoarTicketsScreen extends StatefulWidget {
  const SoarTicketsScreen({super.key});

  @override
  State<SoarTicketsScreen> createState() => _SoarTicketsScreenState();
}

class _SoarTicketsScreenState extends State<SoarTicketsScreen>
    with TickerProviderStateMixin {
  final _filters = ['All', 'Completed', 'Partial', 'Breached'];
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

  List<_Ticket> get _filtered {
    return switch (_activeFilter) {
      1 => _mockTickets.where((t) => t.soarStatus == 'COMPLETED').toList(),
      2 => _mockTickets.where((t) => t.soarStatus == 'PARTIAL').toList(),
      3 => _mockTickets.where((t) => t.sla == 'BREACHED').toList(),
      _ => _mockTickets,
    };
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
                  Expanded(child: _buildTicketList()),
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
            'IDR Tickets',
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
              color: const Color(0xFF1E5EFF).withValues(alpha: 0.20),
            ),
            child: Text(
              '${_mockTickets.length}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFF93C5FD),
              ),
            ),
          ),
          const Spacer(),
          V2GlassCard(
            borderRadius: 11,
            child: SizedBox(
              width: 38,
              height: 38,
              child: Icon(Icons.search_rounded,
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
          final color = i == 3
              ? const Color(0xFFFF2D55)
              : const Color(0xFF00D4FF);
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

  // ── Ticket List ────────────────────────────────────────────────────

  Widget _buildTicketList() {
    final tickets = _filtered;
    if (tickets.isEmpty) {
      return Center(
        child: Text(
          'No tickets matching filter',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.25),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
      physics: const BouncingScrollPhysics(),
      itemCount: tickets.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _ticketCard(tickets[i]),
      ),
    );
  }

  Widget _ticketCard(_Ticket t) {
    final sevColor = t.severity == 'HIGH'
        ? const Color(0xFFFF334B)
        : const Color(0xFFFFA800);
    final slaColor = t.sla == 'BREACHED'
        ? const Color(0xFFFF2D55)
        : const Color(0xFF00C896);
    final soarColor = t.soarStatus == 'COMPLETED'
        ? const Color(0xFF00C896)
        : const Color(0xFFFFA800);

    return GestureDetector(
      onTap: () => _showExecutionSheet(t),
      child: V2GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '#${t.id}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: sevColor.withValues(alpha: 0.15),
                  ),
                  child: Text(
                    t.severity,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: sevColor,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  t.time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              t.alert,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.60),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(Icons.language_rounded,
                    size: 12,
                    color: Colors.white.withValues(alpha: 0.30)),
                const SizedBox(width: 4),
                Text(
                  t.srcIp,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Colors.white.withValues(alpha: 0.50),
                  ),
                ),
                const Spacer(),
                _miniBadge(t.soarStatus, soarColor),
                const SizedBox(width: 6),
                _miniBadge(t.sla, slaColor),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'Actions: ${t.actions}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.30),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Duration: ${t.duration}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.30),
                  ),
                ),
                const Spacer(),
                if (t.executions.isNotEmpty)
                  Icon(Icons.chevron_right_rounded,
                      size: 16,
                      color: Colors.white.withValues(alpha: 0.20)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _miniBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: color.withValues(alpha: 0.15),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  // ── Execution Timeline Bottom Sheet ────────────────────────────────

  void _showExecutionSheet(_Ticket ticket) {
    if (ticket.executions.isEmpty) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.65,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0E1F),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Execution Timeline — #${ticket.id}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            ...ticket.executions.map((e) => _executionRow(e)),
          ],
        ),
      ),
    );
  }

  Widget _executionRow(_Execution e) {
    final statusColor = e.status == 'COMPLETED'
        ? const Color(0xFF00C896)
        : e.status == 'PARTIAL'
            ? const Color(0xFFFFA800)
            : const Color(0xFFFF2D55);
    final modeColor = e.mode == 'AUTOMATIC'
        ? const Color(0xFF00C896)
        : const Color(0xFFFFA800);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: Colors.white.withValues(alpha: 0.04),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _miniBadge(e.status, statusColor),
                const SizedBox(width: 6),
                _miniBadge(e.mode, modeColor),
                const Spacer(),
                Text(
                  e.time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              e.playbook,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.55),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  e.srcIp,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
                const Spacer(),
                Text(
                  'Acts: ${e.actions}',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.30),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  e.duration,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.30),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
