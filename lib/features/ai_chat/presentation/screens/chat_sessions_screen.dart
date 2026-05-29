import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_bottom_navbar.dart';
import '../../../../shared/widgets/v2_glass_card.dart';
import 'chat_screen.dart';

// ── Mock sessions ────────────────────────────────────────────────────

class ChatSession {
  final String id;
  final String title;
  final String preview;
  final String time;
  final String? linkedAlert;
  final String? linkedTask;

  const ChatSession({
    required this.id,
    required this.title,
    required this.preview,
    required this.time,
    this.linkedAlert,
    this.linkedTask,
  });

  bool get isLinked => linkedAlert != null || linkedTask != null;
}

const _mockSessions = <ChatSession>[
  ChatSession(
    id: 's1',
    title: 'Ransomware C2 callback analysis',
    preview: 'The beacon pattern suggests Cobalt Strike with 60s...',
    time: '15m ago',
    linkedAlert: 'ALR-0001',
  ),
  ChatSession(
    id: 's2',
    title: 'SSH brute force — containment steps',
    preview: 'Recommended: block source IP at perimeter, reset...',
    time: '1h ago',
    linkedTask: 'INC-4019',
  ),
  ChatSession(
    id: 's3',
    title: 'CVE-2026-1234 explanation',
    preview: 'This CVE affects OpenSSL 3.x with a CVSS score of...',
    time: '3h ago',
  ),
  ChatSession(
    id: 's4',
    title: 'DNS tunnel detection rules',
    preview: 'For detecting DNS tunneling, focus on TXT record...',
    time: '5h ago',
    linkedAlert: 'ALR-0007',
  ),
  ChatSession(
    id: 's5',
    title: 'Incident response playbook review',
    preview: 'The current runbook covers 80% of scenarios but...',
    time: '1d ago',
  ),
  ChatSession(
    id: 's6',
    title: 'NIPS rule optimization',
    preview: 'Reduce false positives by tuning threshold from...',
    time: '2d ago',
  ),
];

// ── Screen ───────────────────────────────────────────────────────────

class ChatSessionsScreen extends StatefulWidget {
  const ChatSessionsScreen({super.key});

  @override
  State<ChatSessionsScreen> createState() => _ChatSessionsScreenState();
}

class _ChatSessionsScreenState extends State<ChatSessionsScreen>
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

  List<ChatSession> get _linked =>
      _mockSessions.where((s) => s.isLinked).toList();
  List<ChatSession> get _general =>
      _mockSessions.where((s) => !s.isLinked).toList();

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
                  Expanded(child: _buildSessionList()),
                ],
              ),
            ),
          ),
          // FAB — new chat
          Positioned(
            right: 20,
            bottom: 96,
            child: GestureDetector(
              onTap: () => context.push(RoutePaths.aiChat),
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF2563EB).withValues(alpha: 0.60),
                      const Color(0xFF1040BB).withValues(alpha: 0.40),
                    ],
                  ),
                  border: Border.all(
                    color: const Color(0xFF60A5FA).withValues(alpha: 0.25),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.30),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.add_rounded,
                    color: Colors.white, size: 24),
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
                initialIcon: 3,
                onIconChanged: (i) {
                  if (i == 0) context.go(RoutePaths.home);
                  if (i == 1) context.go(RoutePaths.alerts);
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

  // ── Top Bar ────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Text(
            'AI Assistant',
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
              color: AppColors.primary.withValues(alpha: 0.20),
            ),
            child: Text(
              '${_mockSessions.length}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFFB794FF),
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

  // ── Session List ───────────────────────────────────────────────────

  Widget _buildSessionList() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_linked.isNotEmpty) ...[
            _sectionLabel('LINKED TO INCIDENTS'),
            const SizedBox(height: 10),
            ..._linked.map((s) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _sessionCard(s),
                )),
            const SizedBox(height: 20),
          ],
          _sectionLabel('GENERAL'),
          const SizedBox(height: 10),
          ..._general.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _sessionCard(s),
              )),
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
            color: AppColors.cyan,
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

  Widget _sessionCard(ChatSession session) {
    return GestureDetector(
      onTap: () => context.push(RoutePaths.aiChat,
          extra: ChatContext(
            contextLabel: session.linkedAlert ?? session.linkedTask,
            contextTitle: session.title,
          )),
      child: V2GlassCard(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (session.isLinked) ...[
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(5),
                      color: AppColors.primary.withValues(alpha: 0.15),
                    ),
                    child: Text(
                      session.linkedAlert ?? session.linkedTask ?? '',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFB794FF),
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    session.title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  session.time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.25),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              session.preview,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.35),
                height: 1.3,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
