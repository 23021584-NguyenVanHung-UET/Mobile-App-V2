import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/v2_glass_card.dart';

// ── Context model ────────────────────────────────────────────────────

class ChatContext {
  final String? contextLabel;
  final String? contextTitle;
  final String? metadata;

  const ChatContext({this.contextLabel, this.contextTitle, this.metadata});
}

// ── Message model ────────────────────────────────────────────────────

class _Msg {
  final bool isUser;
  final String text;
  final String time;
  final String? actionLabel;

  const _Msg(this.isUser, this.text, this.time, {this.actionLabel});
}

// ── Screen ───────────────────────────────────────────────────────────

class ChatScreen extends StatefulWidget {
  final ChatContext? chatContext;
  const ChatScreen({super.key, this.chatContext});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with TickerProviderStateMixin {
  static const _maxDaily = 50;

  final _inputCtrl = TextEditingController();
  final _inputFocus = FocusNode();
  final _scrollCtrl = ScrollController();

  final _messages = <_Msg>[];
  bool _isTyping = false;
  bool _contextExpanded = false;
  int _remaining = 47;

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _dotsCtrl;

  bool get _hasContext => widget.chatContext?.contextLabel != null;
  bool get _showSuggestions => _messages.isEmpty && _hasContext;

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
    _dotsCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..repeat();
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _dotsCtrl.dispose();
    _inputCtrl.dispose();
    _inputFocus.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    if (text.trim().isEmpty || _remaining <= 0) return;
    final now = TimeOfDay.now();
    final t =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';

    setState(() {
      _messages.add(_Msg(true, text.trim(), t));
      _remaining--;
      _isTyping = true;
    });
    _inputCtrl.clear();
    _scrollToBottom();

    Timer(const Duration(milliseconds: 1500 + 500), () {
      if (!mounted) return;
      setState(() {
        _isTyping = false;
        _messages.add(_Msg(
          false,
          _generateResponse(text.trim()),
          t,
          actionLabel: _shouldShowAction(text) ? 'Create SOAR task' : null,
        ));
      });
      _scrollToBottom();
    });
  }

  String _generateResponse(String query) {
    final q = query.toLowerCase();
    if (q.contains('explain') || q.contains('what is')) {
      return 'Based on the alert context, this detection indicates a **command-and-control callback** pattern.\n\n'
          'Key indicators:\n'
          '• Beacon interval: 60s ± 5s jitter\n'
          '• Protocol: HTTPS to known C2 infrastructure\n'
          '• Process chain: `document.docx → WINWORD.EXE → powershell.exe → svchost.exe`\n\n'
          'This pattern is consistent with **Cobalt Strike** framework, commonly used by APT29.\n\n'
          '```\nSuricata Rule:\nalert tls any any -> any any (msg:"ET TROJAN Cobalt Strike";\n  flow:established,to_server; content:"|16 03|";\n  sid:2028765; rev:3;)\n```';
    }
    if (q.contains('next step') || q.contains('suggest') || q.contains('recommend')) {
      return 'Recommended immediate actions:\n\n'
          '1. **Isolate endpoint** via EDR — prevent lateral movement\n'
          '2. **Block C2 IP** `185.220.101.34` at perimeter firewall\n'
          '3. **Collect memory dump** before remediation\n'
          '4. **Check for persistence** — scheduled tasks, registry run keys\n'
          '5. **Notify CISO** per incident response policy\n\n'
          'Priority: Steps 1-2 should be done simultaneously. Do NOT reboot the endpoint before memory collection.';
    }
    if (q.contains('cve') || q.contains('vulnerability')) {
      return '**CVE-2026-1234** — OpenSSL Buffer Overflow\n\n'
          '• CVSS Score: **9.8** (Critical)\n'
          '• Affected: OpenSSL 3.0.x before 3.0.15\n'
          '• Vector: Network / No auth required\n'
          '• Impact: Remote code execution\n\n'
          '```\nPatch: openssl-3.0.15\nWorkaround: Disable TLS 1.3 renegotiation\n```\n\n'
          'Your infrastructure scan shows **3 servers** running affected versions.';
    }
    if (q.contains('block') || q.contains('ip')) {
      return 'To block IP `185.220.101.34`:\n\n'
          '```\n# Palo Alto CLI\nset address malicious-c2 ip-netmask 185.220.101.34/32\nset security policy rules block-c2 from any to any\n  source any destination malicious-c2 action deny\ncommit\n```\n\n'
          'I can create a SOAR task to execute this block across all firewalls automatically.';
    }
    return 'I analyzed the available data. Here are my findings:\n\n'
        '• The activity pattern suggests **targeted intrusion** rather than opportunistic scanning\n'
        '• Source IP has been associated with **3 prior campaigns** in our threat intel feed\n'
        '• No evidence of data exfiltration yet, but the C2 channel is active\n\n'
        'Would you like me to:\n'
        '1. Generate a detailed IOC report\n'
        '2. Search for related activity across all endpoints\n'
        '3. Draft an incident notification for stakeholders';
  }

  bool _shouldShowAction(String query) {
    final q = query.toLowerCase();
    return q.contains('block') || q.contains('isolate') || q.contains('create');
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 8),
                _buildTopBar(),
                if (_hasContext) _buildContextBanner(),
                Expanded(child: _buildChatArea()),
                if (_showSuggestions) _buildSuggestedPrompts(),
                _buildInputBar(),
              ],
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
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF7C4DFF).withValues(alpha: 0.40),
                  const Color(0xFF1E5EFF).withValues(alpha: 0.30),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.30),
              ),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                size: 16, color: Colors.white),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'Security analysis',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF00C896),
                  ),
                ),
              ],
            ),
          ),
          // Rate limit indicator
          _buildRateIndicator(),
        ],
      ),
    );
  }

  // ── E. Rate Limit Indicator ────────────────────────────────────────

  Widget _buildRateIndicator() {
    final color = _remaining <= 3
        ? const Color(0xFFFF2D55)
        : _remaining <= 10
            ? const Color(0xFFFFA800)
            : Colors.white.withValues(alpha: 0.30);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: color.withValues(alpha: 0.12),
      ),
      child: Text(
        '$_remaining/$_maxDaily',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  // ── C. Context Banner ──────────────────────────────────────────────

  Widget _buildContextBanner() {
    final ctx = widget.chatContext!;

    return GestureDetector(
      onTap: () => setState(() => _contextExpanded = !_contextExpanded),
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFF7C4DFF).withValues(alpha: 0.10),
          border: Border.all(
              color: const Color(0xFF7C4DFF).withValues(alpha: 0.20)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.link_rounded,
                    size: 14,
                    color: const Color(0xFFB794FF).withValues(alpha: 0.7)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Context: ${ctx.contextLabel ?? ''} — ${ctx.contextTitle ?? 'New chat'}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFB794FF),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(
                  _contextExpanded
                      ? Icons.expand_less_rounded
                      : Icons.expand_more_rounded,
                  size: 16,
                  color: const Color(0xFFB794FF).withValues(alpha: 0.5),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Icon(Icons.close_rounded,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.25)),
                ),
              ],
            ),
            if (_contextExpanded) ...[
              const SizedBox(height: 8),
              Text(
                'Injected: Alert metadata, SrcIp, DstIp, ClassType, '
                'full message, related incident history.',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.white.withValues(alpha: 0.35),
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Chat Area ──────────────────────────────────────────────────────

  Widget _buildChatArea() {
    if (_messages.isEmpty && !_isTyping) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome_rounded,
                size: 40,
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.25)),
            const SizedBox(height: 12),
            Text(
              _hasContext
                  ? 'Ask about this incident'
                  : 'Start a conversation',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _messages.length && _isTyping) return _buildTypingIndicator();
        return _buildBubble(_messages[i]);
      },
    );
  }

  // ── Bubbles ────────────────────────────────────────────────────────

  Widget _buildBubble(_Msg msg) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
            msg.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!msg.isUser) ...[
            Container(
              width: 26,
              height: 26,
              margin: const EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF7C4DFF).withValues(alpha: 0.35),
                    const Color(0xFF1E5EFF).withValues(alpha: 0.25),
                  ],
                ),
              ),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 12, color: Colors.white),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: msg.isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft:
                          Radius.circular(msg.isUser ? 16 : 4),
                      bottomRight:
                          Radius.circular(msg.isUser ? 4 : 16),
                    ),
                    color: msg.isUser
                        ? const Color(0xFF1E5EFF).withValues(alpha: 0.25)
                        : Colors.white.withValues(alpha: 0.05),
                    border: Border.all(
                      color: msg.isUser
                          ? const Color(0xFF1E5EFF).withValues(alpha: 0.30)
                          : Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: msg.isUser
                      ? Text(
                          msg.text,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.white,
                            height: 1.4,
                          ),
                        )
                      : _buildRichContent(msg.text),
                ),
                if (msg.actionLabel != null) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: () => _showSnack('Task created in SOAR'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color:
                            const Color(0xFF00C896).withValues(alpha: 0.12),
                        border: Border.all(
                            color: const Color(0xFF00C896)
                                .withValues(alpha: 0.25)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow_rounded,
                              size: 14,
                              color: const Color(0xFF00C896)
                                  .withValues(alpha: 0.8)),
                          const SizedBox(width: 4),
                          Text(
                            msg.actionLabel!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF00C896),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 4),
                Text(
                  msg.time,
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.white.withValues(alpha: 0.20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Rich content (markdown-like) ───────────────────────────────────

  Widget _buildRichContent(String text) {
    final parts = <Widget>[];
    final lines = text.split('\n');
    bool inCodeBlock = false;
    final codeBuffer = StringBuffer();

    for (final line in lines) {
      if (line.startsWith('```')) {
        if (inCodeBlock) {
          parts.add(_codeBlock(codeBuffer.toString().trimRight()));
          codeBuffer.clear();
          inCodeBlock = false;
        } else {
          inCodeBlock = true;
        }
        continue;
      }

      if (inCodeBlock) {
        if (codeBuffer.isNotEmpty) codeBuffer.write('\n');
        codeBuffer.write(line);
        continue;
      }

      if (line.startsWith('• ') || line.startsWith('- ')) {
        parts.add(_bulletLine(line.substring(2)));
      } else if (RegExp(r'^\d+\. ').hasMatch(line)) {
        parts.add(_bulletLine(line));
      } else if (line.isEmpty) {
        parts.add(const SizedBox(height: 6));
      } else {
        parts.add(_richText(line));
      }
    }

    if (inCodeBlock && codeBuffer.isNotEmpty) {
      parts.add(_codeBlock(codeBuffer.toString().trimRight()));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts,
    );
  }

  Widget _richText(String line) {
    final spans = <InlineSpan>[];
    final re = RegExp(r'\*\*(.+?)\*\*|`(.+?)`');
    int pos = 0;

    for (final match in re.allMatches(line)) {
      if (match.start > pos) {
        spans.add(TextSpan(
          text: line.substring(pos, match.start),
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.70),
            height: 1.5,
          ),
        ));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(
          text: match.group(1),
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.85),
            height: 1.5,
          ),
        ));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(
          text: match.group(2),
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'monospace',
            color: const Color(0xFF00D4FF).withValues(alpha: 0.8),
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            height: 1.5,
          ),
        ));
      }
      pos = match.end;
    }

    if (pos < line.length) {
      spans.add(TextSpan(
        text: line.substring(pos),
        style: TextStyle(
          fontSize: 13,
          color: Colors.white.withValues(alpha: 0.70),
          height: 1.5,
        ),
      ));
    }

    return RichText(text: TextSpan(children: spans));
  }

  Widget _bulletLine(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.30),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: _richText(text)),
        ],
      ),
    );
  }

  Widget _codeBlock(String code) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withValues(alpha: 0.04),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Stack(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Text(
              code,
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: const Color(0xFF00D4FF).withValues(alpha: 0.7),
                height: 1.5,
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: code));
                _showSnack('Copied to clipboard');
              },
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  color: Colors.white.withValues(alpha: 0.06),
                ),
                child: Icon(Icons.copy_rounded,
                    size: 12,
                    color: Colors.white.withValues(alpha: 0.30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Typing Indicator ───────────────────────────────────────────────

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF7C4DFF).withValues(alpha: 0.35),
                  const Color(0xFF1E5EFF).withValues(alpha: 0.25),
                ],
              ),
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                size: 12, color: Colors.white),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(16),
              ),
              color: Colors.white.withValues(alpha: 0.05),
              border: Border.all(
                  color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: AnimatedBuilder(
              animation: _dotsCtrl,
              builder: (_, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final delay = i * 0.25;
                  final v = ((_dotsCtrl.value + delay) % 1.0);
                  final alpha = v < 0.5 ? v * 2 : (1 - v) * 2;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFF7C4DFF)
                            .withValues(alpha: 0.3 + alpha * 0.5),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── F. Suggested Prompts ───────────────────────────────────────────

  Widget _buildSuggestedPrompts() {
    final prompts = _hasContext
        ? [
            'Explain this alert',
            'Suggest next steps',
            'Find related CVEs',
            'Analyze source IP',
          ]
        : [
            'Analyze a log entry',
            'Explain a CVE',
            'IR checklist',
          ];

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: prompts.map((p) {
          return GestureDetector(
            onTap: () {
              _inputCtrl.text = p;
              _inputFocus.requestFocus();
            },
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: const Color(0xFF7C4DFF).withValues(alpha: 0.10),
                border: Border.all(
                    color: const Color(0xFF7C4DFF).withValues(alpha: 0.20)),
              ),
              child: Text(
                p,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFB794FF),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ── Input Bar ──────────────────────────────────────────────────────

  Widget _buildInputBar() {
    final disabled = _remaining <= 0;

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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (disabled)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xFFFF2D55).withValues(alpha: 0.10),
                    border: Border.all(
                        color: const Color(0xFFFF2D55)
                            .withValues(alpha: 0.20)),
                  ),
                  child: const Text(
                    'Daily limit reached. Resets at 00:00 UTC.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFFFF7A8A),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: Colors.white.withValues(alpha: 0.05),
                      border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: TextField(
                      controller: _inputCtrl,
                      focusNode: _inputFocus,
                      enabled: !disabled,
                      style: const TextStyle(
                          fontSize: 13, color: Colors.white),
                      textInputAction: TextInputAction.send,
                      onSubmitted: _sendMessage,
                      decoration: InputDecoration(
                        hintText: disabled
                            ? 'Limit reached'
                            : 'Ask about security...',
                        hintStyle: TextStyle(
                          fontSize: 13,
                          color: Colors.white.withValues(alpha: 0.20),
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 11),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: disabled
                      ? null
                      : () => _sendMessage(_inputCtrl.text),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: disabled
                          ? null
                          : LinearGradient(
                              colors: [
                                const Color(0xFF7C4DFF)
                                    .withValues(alpha: 0.50),
                                const Color(0xFF1E5EFF)
                                    .withValues(alpha: 0.35),
                              ],
                            ),
                      color: disabled
                          ? Colors.white.withValues(alpha: 0.05)
                          : null,
                      border: Border.all(
                        color: disabled
                            ? Colors.white.withValues(alpha: 0.06)
                            : const Color(0xFF7C4DFF)
                                .withValues(alpha: 0.25),
                      ),
                    ),
                    child: Icon(Icons.send_rounded,
                        color: disabled
                            ? Colors.white.withValues(alpha: 0.15)
                            : Colors.white,
                        size: 18),
                  ),
                ),
              ],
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
}
