import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

// ── Mock data ────────────────────────────────────────────────────────

class AlertItem {
  final String id;
  final String severity;
  final String title;
  final String source;
  final String host;
  final String time;
  final String status;
  final bool isInfra;
  final bool isRead;

  const AlertItem({
    required this.id,
    required this.severity,
    required this.title,
    required this.source,
    required this.host,
    required this.time,
    this.status = 'New',
    this.isInfra = false,
    this.isRead = false,
  });
}

const _mockAlerts = <AlertItem>[
  AlertItem(
    id: '1',
    severity: 'CRITICAL',
    title: 'Ransomware C2 callback detected',
    source: 'EDR',
    host: '10.0.5.22',
    time: '2m ago',
  ),
  AlertItem(
    id: '2',
    severity: 'CRITICAL',
    title: 'Active lateral movement via SMB',
    source: 'SIEM',
    host: '10.0.1.44',
    time: '5m ago',
    status: 'Acknowledged',
    isRead: true,
  ),
  AlertItem(
    id: '3',
    severity: 'HIGH',
    title: 'Brute force SSH — 1,200 attempts',
    source: 'SIEM',
    host: '192.168.1.50',
    time: '12m ago',
  ),
  AlertItem(
    id: '4',
    severity: 'HIGH',
    title: 'SQL injection on /api/auth endpoint',
    source: 'WAF',
    host: 'api.example.com',
    time: '18m ago',
    status: 'Escalated',
    isRead: true,
  ),
  AlertItem(
    id: '5',
    severity: 'HIGH',
    title: 'New IoC matched — C2 domain in DNS',
    source: 'TI',
    host: 'malware-c2.evil.com',
    time: '25m ago',
  ),
  AlertItem(
    id: '6',
    severity: 'MEDIUM',
    title: 'Suspicious PowerShell execution',
    source: 'EDR',
    host: 'HOST-WS-04',
    time: '34m ago',
    isRead: true,
  ),
  AlertItem(
    id: '7',
    severity: 'MEDIUM',
    title: 'Port scan detected — 500 ports',
    source: 'SIEM',
    host: '10.0.4.10',
    time: '42m ago',
  ),
  AlertItem(
    id: '8',
    severity: 'MEDIUM',
    title: 'SSL certificate expires in 12 days',
    source: 'SIEM',
    host: 'portal.company.com',
    time: '1h ago',
    isInfra: true,
    status: 'Acknowledged',
    isRead: true,
  ),
  AlertItem(
    id: '9',
    severity: 'LOW',
    title: 'Domain renewal in 28 days',
    source: 'SIEM',
    host: 'company.com',
    time: '2h ago',
    isInfra: true,
    isRead: true,
  ),
  AlertItem(
    id: '10',
    severity: 'MEDIUM',
    title: 'Service health check failed — API GW',
    source: 'SIEM',
    host: 'gw.internal:8080',
    time: '3h ago',
    isInfra: true,
  ),
];

// ── Screen ───────────────────────────────────────────────────────────

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen>
    with TickerProviderStateMixin {
  final _severities = ['All', 'Critical', 'High', 'Medium', 'Low'];
  final _sources = ['All', 'SIEM', 'EDR', 'WAF', 'TI'];
  final _timeRanges = ['All', '1h', '24h', '7d'];

  String _selectedSeverity = 'All';
  String _selectedSource = 'All';
  String _selectedTime = 'All';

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

  List<AlertItem> get _filtered {
    return _mockAlerts.where((a) {
      if (_selectedSeverity != 'All' &&
          a.severity != _selectedSeverity.toUpperCase()) {
        return false;
      }
      if (_selectedSource != 'All' && a.source != _selectedSource) {
        return false;
      }
      return true;
    }).toList();
  }

  int get _unresolvedCount =>
      _mockAlerts.where((a) => a.status == 'New').length;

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
                    child: _buildSeverityFilter(),
                  ),
                  const SizedBox(height: 14),
                  Expanded(child: _buildAlertList()),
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
                initialIcon: 1,
                onIconChanged: (i) {
                  if (i == 0) context.go(RoutePaths.home);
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

  // ── Top Bar ────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Text(
            'Alerts',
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
              color: const Color(0xFFFF334B).withValues(alpha: 0.20),
            ),
            child: Text(
              '$_unresolvedCount',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: Color(0xFFFF334B),
              ),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => _showAdvancedFilter(context),
            child: V2GlassCard(
              borderRadius: 11,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(Icons.tune_rounded,
                    color: Colors.white.withValues(alpha: 0.6), size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Severity Filter Pills ──────────────────────────────────────────

  Widget _buildSeverityFilter() {
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _severities.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final s = _severities[i];
          final selected = _selectedSeverity == s;
          final color = _severityColor(s);
          return GestureDetector(
            onTap: () => setState(() => _selectedSeverity = s),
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
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  s,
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

  Color _severityColor(String s) {
    return switch (s.toUpperCase()) {
      'CRITICAL' => const Color(0xFFFF2D55),
      'HIGH' => const Color(0xFFFF334B),
      'MEDIUM' => const Color(0xFFFFA800),
      'LOW' => const Color(0xFF00D4FF),
      _ => const Color(0xFF1E5EFF),
    };
  }

  Color _statusColor(String s) {
    return switch (s) {
      'Acknowledged' => const Color(0xFF00D4FF),
      'Escalated' => const Color(0xFFFFA800),
      'Closed' => const Color(0xFF00C896),
      _ => Colors.white.withValues(alpha: 0.30),
    };
  }

  // ── Alert List ─────────────────────────────────────────────────────

  Widget _buildAlertList() {
    final alerts = _filtered;
    if (alerts.isEmpty) {
      return Center(
        child: Text(
          'No alerts matching filter',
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
      itemCount: alerts.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: _buildAlertCard(alerts[i]),
      ),
    );
  }

  Widget _buildAlertCard(AlertItem alert) {
    final color = _severityColor(alert.severity);
    final isInfra = alert.isInfra;
    final iconColor = isInfra ? const Color(0xFFFFA800) : color;

    return GestureDetector(
      onTap: () => context.push(RoutePaths.alertDetail, extra: alert),
      child: V2GlassCard(
        padding: EdgeInsets.zero,
        child: Container(
          decoration: !alert.isRead
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  color: Colors.white.withValues(alpha: 0.03),
                )
              : null,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Severity indicator
              Column(
                children: [
                  const SizedBox(height: 2),
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: iconColor,
                      boxShadow: [
                        if (!alert.isRead)
                          BoxShadow(
                            color: iconColor.withValues(alpha: 0.5),
                            blurRadius: 6,
                          ),
                      ],
                    ),
                  ),
                  if (isInfra) ...[
                    const SizedBox(height: 4),
                    Icon(Icons.build_rounded,
                        size: 10,
                        color: Colors.white.withValues(alpha: 0.25)),
                  ],
                ],
              ),
              const SizedBox(width: 12),
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            alert.isRead ? FontWeight.w500 : FontWeight.w700,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${alert.source} · ${alert.host}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          alert.time,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.30),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Status badge
              Column(
                children: [
                  const SizedBox(height: 2),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      color: _statusColor(alert.status).withValues(alpha: 0.15),
                    ),
                    child: Text(
                      alert.status,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: _statusColor(alert.status),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Advanced Filter Bottom Sheet ───────────────────────────────────

  void _showAdvancedFilter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _AdvancedFilterSheet(
        sources: _sources,
        timeRanges: _timeRanges,
        selectedSource: _selectedSource,
        selectedTime: _selectedTime,
        onApply: (source, time) {
          setState(() {
            _selectedSource = source;
            _selectedTime = time;
          });
        },
      ),
    );
  }
}

// ── Advanced Filter Sheet ────────────────────────────────────────────

class _AdvancedFilterSheet extends StatefulWidget {
  final List<String> sources;
  final List<String> timeRanges;
  final String selectedSource;
  final String selectedTime;
  final void Function(String source, String time) onApply;

  const _AdvancedFilterSheet({
    required this.sources,
    required this.timeRanges,
    required this.selectedSource,
    required this.selectedTime,
    required this.onApply,
  });

  @override
  State<_AdvancedFilterSheet> createState() => _AdvancedFilterSheetState();
}

class _AdvancedFilterSheetState extends State<_AdvancedFilterSheet> {
  late String _source;
  late String _time;

  @override
  void initState() {
    super.initState();
    _source = widget.selectedSource;
    _time = widget.selectedTime;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0E1F),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.08),
          width: 1,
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
          const Text(
            'Filter Alerts',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'SOURCE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.35),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.sources.map((s) {
              final sel = _source == s;
              return GestureDetector(
                onTap: () => setState(() => _source = s),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: sel
                        ? const Color(0xFF1E5EFF).withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: sel
                          ? const Color(0xFF1E5EFF).withValues(alpha: 0.40)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    s,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                      color: sel
                          ? const Color(0xFF00D4FF)
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Text(
            'TIME RANGE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.35),
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.timeRanges.map((t) {
              final sel = _time == t;
              return GestureDetector(
                onTap: () => setState(() => _time = t),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: sel
                        ? const Color(0xFF1E5EFF).withValues(alpha: 0.20)
                        : Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: sel
                          ? const Color(0xFF1E5EFF).withValues(alpha: 0.40)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Text(
                    t,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                      color: sel
                          ? const Color(0xFF00D4FF)
                          : Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: GestureDetector(
              onTap: () {
                widget.onApply(_source, _time);
                Navigator.pop(context);
              },
              child: V2GlassCard(
                borderRadius: 14,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF2563EB).withValues(alpha: 0.45),
                        const Color(0xFF1040BB).withValues(alpha: 0.30),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
