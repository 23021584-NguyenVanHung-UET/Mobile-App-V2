import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

class MfaScreen extends StatefulWidget {
  const MfaScreen({super.key});

  @override
  State<MfaScreen> createState() => _MfaScreenState();
}

class _MfaScreenState extends State<MfaScreen> with TickerProviderStateMixin {
  final _otpController = TextEditingController();
  final _otpFocusNode = FocusNode();
  bool _isVerifying = false;

  int _countdown = 30;
  Timer? _timer;

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentController;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final AnimationController _glowController;
  late final Animation<double> _glowPulse;
  late final AnimationController _cursorController;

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

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _contentFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _contentController, curve: Curves.easeOut));

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _glowPulse = Tween(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _cursorController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);

    _otpController.addListener(_onOtpChanged);
    _startCountdown();
  }

  void _onOtpChanged() {
    final text = _otpController.text;
    if (text.length == 6 && !_isVerifying) {
      _handleVerify();
    }
    setState(() {});
  }

  void _startCountdown() {
    _countdown = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _countdown = 30;
        }
      });
    });
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _contentController.dispose();
    _glowController.dispose();
    _cursorController.dispose();
    _timer?.cancel();
    _otpController.dispose();
    _otpFocusNode.dispose();
    super.dispose();
  }

  String _digitAt(int i) {
    final text = _otpController.text;
    return i < text.length ? text[i] : '';
  }

  int get _currentIndex => _otpController.text.length.clamp(0, 5);

  void _handleVerify() async {
    if (_otpController.text.length < 6) return;
    setState(() => _isVerifying = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isVerifying = false);
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: AnimatedBuilder(
              animation: _contentController,
              builder: (context, child) => FadeTransition(
                opacity: _contentFade,
                child: SlideTransition(position: _contentSlide, child: child),
              ),
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Background ──────────────────────────────────────────────────────

  Widget _buildBackground() {
    return Container(
      color: const Color(0xFF020610),
      child: AnimatedBuilder(
        animation: Listenable.merge([_blobA, _blobB, _blobC]),
        builder: (context, _) {
          final w = MediaQuery.of(context).size.width;
          final h = MediaQuery.of(context).size.height;
          return Stack(children: [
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
          ]);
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
        gradient: RadialGradient(colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ]),
      ),
    );
  }

  // ─── Content ─────────────────────────────────────────────────────────

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 8),
          _buildAppBar(),
          const SizedBox(height: 32),
          _buildShieldIcon(),
          const SizedBox(height: 24),
          _buildTitle(),
          const SizedBox(height: 8),
          _buildSubtitle(),
          const SizedBox(height: 32),
          _buildOtpBoxes(),
          const SizedBox(height: 28),
          _buildTimerCard(),
          const SizedBox(height: 36),
          _buildVerifyButton(),
          const SizedBox(height: 28),
          _buildFooterLink(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: () => Navigator.of(context).maybePop(),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Icon(
            Icons.chevron_left_rounded,
            color: Colors.white.withValues(alpha: 0.7),
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildShieldIcon() {
    return AnimatedBuilder(
      animation: _glowPulse,
      builder: (context, child) => Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF00D4FF)
                  .withValues(alpha: 0.25 * _glowPulse.value),
              blurRadius: 40,
              spreadRadius: 8,
            ),
            BoxShadow(
              color: const Color(0xFF1E5EFF)
                  .withValues(alpha: 0.15 * _glowPulse.value),
              blurRadius: 60,
              spreadRadius: 12,
            ),
          ],
        ),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: const Alignment(-0.8, -0.8),
              end: const Alignment(0.8, 0.8),
              colors: [
                const Color(0xFF00D4FF).withValues(alpha: 0.15),
                const Color(0xFF1E5EFF).withValues(alpha: 0.08),
              ],
            ),
            border: Border.all(
              color: const Color(0xFF00D4FF).withValues(alpha: 0.3),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: Color(0xFF00D4FF),
            size: 36,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment(-0.8, 0),
        end: Alignment(1.0, 0),
        colors: [Colors.white, Color(0xFF93C5FD)],
      ).createShader(bounds),
      child: const Text(
        'Verify Identity',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        'Enter the 6-digit code from your authenticator',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 14,
          color: Colors.white.withValues(alpha: 0.45),
          height: 1.5,
        ),
      ),
    );
  }

  // ─── OTP Boxes ───────────────────────────────────────────────────────

  Widget _buildOtpBoxes() {
    return GestureDetector(
      onTap: () => _otpFocusNode.requestFocus(),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(6, (i) {
              final digit = _digitAt(i);
              final isFilled = digit.isNotEmpty;
              final isFocused = i == _currentIndex && !_isVerifying;
              return Padding(
                padding: EdgeInsets.only(left: i > 0 ? 10 : 0),
                child: _buildSingleBox(digit, isFilled, isFocused),
              );
            }),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _otpController,
                focusNode: _otpFocusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                enableInteractiveSelection: false,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleBox(String digit, bool isFilled, bool isFocused) {
    const cyanAccent = Color(0xFF00D4FF);
    final borderColor = isFilled
        ? cyanAccent.withValues(alpha: 0.5)
        : isFocused
            ? cyanAccent.withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.10);

    return Container(
      width: 50,
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isFilled
              ? [
                  cyanAccent.withValues(alpha: 0.12),
                  cyanAccent.withValues(alpha: 0.04),
                ]
              : [
                  Colors.white.withValues(alpha: 0.10),
                  Colors.white.withValues(alpha: 0.04),
                ],
        ),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          if (isFilled || isFocused)
            BoxShadow(
              color: cyanAccent.withValues(alpha: 0.18),
              blurRadius: 16,
            ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: isFilled
            ? Text(
                digit,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              )
            : isFocused
                ? AnimatedBuilder(
                    animation: _cursorController,
                    builder: (context, _) => Container(
                      width: 2,
                      height: 24,
                      decoration: BoxDecoration(
                        color: cyanAccent.withValues(
                            alpha: _cursorController.value),
                        borderRadius: BorderRadius.circular(1),
                        boxShadow: [
                          BoxShadow(
                            color: cyanAccent.withValues(
                                alpha: 0.5 * _cursorController.value),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                    ),
                  )
                : null,
      ),
    );
  }

  // ─── Timer Card ──────────────────────────────────────────────────────

  Widget _buildTimerCard() {
    return V2GlassCard(
      borderRadius: 22,
      glowColor: const Color(0xFF00D4FF),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              _buildCountdownBadge(),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Refreshes in ${_countdown}s',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'TOTP · 30s window',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white.withValues(alpha: 0.30),
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: _startCountdown,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.white.withValues(alpha: 0.06),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.7),
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildCountdownBadge() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: const Alignment(-0.8, -0.8),
          end: const Alignment(0.8, 0.8),
          colors: [
            const Color(0xFF00D4FF).withValues(alpha: 0.15),
            const Color(0xFF1E5EFF).withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: const Color(0xFF00D4FF).withValues(alpha: 0.2),
        ),
      ),
      child: Center(
        child: Text(
          '$_countdown',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF00D4FF),
          ),
        ),
      ),
    );
  }

  // ─── Verify Button ───────────────────────────────────────────────────

  Widget _buildVerifyButton() {
    final allFilled = _otpController.text.length == 6;
    final opacity = allFilled ? 1.0 : 0.4;

    return GestureDetector(
      onTap: allFilled && !_isVerifying ? _handleVerify : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: opacity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: Container(
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(
                  begin: Alignment(-1.0, -0.8),
                  end: Alignment(0.8, 1.0),
                  colors: [
                    Color(0xFF00D4FF),
                    Color(0xFF1E5EFF),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00D4FF).withValues(alpha: 0.35),
                    blurRadius: 24,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: const Color(0xFF1E5EFF).withValues(alpha: 0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Center(
                child: _isVerifying
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 1.8,
                        ),
                      )
                    : const Text(
                        'Verify',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── Footer ──────────────────────────────────────────────────────────

  Widget _buildFooterLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Don\'t have an MFA device? ',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ),
        GestureDetector(
          onTap: () {},
          child: Text(
            'Contact SOC Lead',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF00D4FF).withValues(alpha: 0.8),
            ),
          ),
        ),
      ],
    );
  }
}
