import 'dart:ui';
import 'package:flutter/material.dart';

class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});

  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen>
    with TickerProviderStateMixin {
  bool _biometricEnabled = true;
  bool _isTesting = false;
  String _testStatus = 'TAP TO TEST SENSOR';

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentController;
  late final AnimationController _glowController;

  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();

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

    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _contentFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glow = Tween(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _contentController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _runTest() async {
    if (_isTesting) return;
    setState(() {
      _isTesting = true;
      _testStatus = 'SCANNING FINGERPRINT...';
    });

    await Future.delayed(const Duration(milliseconds: 1500));

    if (mounted) {
      setState(() {
        _isTesting = false;
        _testStatus = 'VERIFICATION SUCCESSFUL ✓';
      });

      // Reset to original status after 2 seconds
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _testStatus = 'TAP TO TEST SENSOR';
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: AnimatedBuilder(
              animation: _contentController,
              builder: (ctx, child) => FadeTransition(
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

  Widget _buildBackground() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-1.0, -1.0),
          end: Alignment(1.0, 1.0),
          colors: [Color(0xFF0D1F4E), Color(0xFF060E26), Color(0xFF020810)],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: Listenable.merge([_blobA, _blobB, _blobC]),
        builder: (context, _) {
          final w = MediaQuery.of(context).size.width;
          final h = MediaQuery.of(context).size.height;
          return Stack(
            children: [
              Positioned(
                top: -h * 0.10 + _blobA.value * 18,
                left: -w * 0.20,
                child: Transform.rotate(
                  angle: 2.1,
                  child: _blob(w * 0.80, h * 0.45, const Color(0xFF0D2A6E),
                      0.75 + _blobA.value * 0.10),
                ),
              ),
              Positioned(
                bottom: -h * 0.12 + _blobB.value * 14,
                right: -w * 0.25,
                child: Transform.rotate(
                  angle: -0.52,
                  child: _blob(w * 0.85, h * 0.42, const Color(0xFF1A3A8F),
                      0.55 + _blobB.value * 0.08),
                ),
              ),
              Positioned(
                bottom: h * 0.08 + _blobC.value * 10,
                right: w * 0.02,
                child: _blob(w * 0.55, w * 0.55, const Color(0xFF0044AA),
                    0.28 + _blobC.value * 0.07),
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
        gradient: RadialGradient(colors: [
          color.withValues(alpha: alpha),
          color.withValues(alpha: 0),
        ]),
      ),
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _buildHeader(),
          const SizedBox(height: 48),
          Center(child: _buildSensorGlow()),
          const SizedBox(height: 36),
          Center(child: _buildStatusLabel()),
          const SizedBox(height: 48),
          _buildToggleCard(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => Navigator.of(context).maybePop(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white.withValues(alpha: 0.06),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Icon(
              Icons.chevron_left_rounded,
              color: Colors.white.withValues(alpha: 0.7),
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 16),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment(-0.8, 0),
            end: Alignment(1.0, 0),
            colors: [Colors.white, Color(0xFF93C5FD)],
          ).createShader(bounds),
          child: const Text(
            'Biometrics',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Manage fingerprint and facial validation',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.4),
          ),
        ),
      ],
    );
  }

  Widget _buildSensorGlow() {
    return AnimatedBuilder(
      animation: _glow,
      builder: (context, child) {
        final cyan = const Color(0xFF00D4FF);
        final green = const Color(0xFF00C896);
        final accent = _testStatus.contains('SUCCESS') ? green : cyan;

        return GestureDetector(
          onTap: _runTest,
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: accent.withValues(alpha: 0.22 * _glow.value),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
                BoxShadow(
                  color: const Color(0xFF1E5EFF).withValues(alpha: 0.12 * _glow.value),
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
                    accent.withValues(alpha: 0.12),
                    const Color(0xFF1E5EFF).withValues(alpha: 0.05),
                  ],
                ),
                border: Border.all(
                  color: accent.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: Center(
                child: _isTesting
                    ? SizedBox(
                        width: 44,
                        height: 44,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      )
                    : Icon(
                        _testStatus.contains('SUCCESS')
                            ? Icons.check_circle_outline_rounded
                            : Icons.fingerprint_rounded,
                        color: accent,
                        size: 64,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusLabel() {
    final success = _testStatus.contains('SUCCESS');
    return Text(
      _testStatus,
      style: TextStyle(
        fontFamily: 'monospace',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: success
            ? const Color(0xFF00C896)
            : Colors.white.withValues(alpha: 0.4),
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildToggleCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.06),
                Colors.white.withValues(alpha: 0.02),
              ],
            ),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withValues(alpha: 0.05),
                ),
                child: Icon(
                  Icons.lock_open_rounded,
                  color: Colors.white.withValues(alpha: 0.7),
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Biometric Login',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Use fingerprint when launching',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.35),
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _biometricEnabled,
                onChanged: (val) {
                  setState(() => _biometricEnabled = val);
                },
                activeThumbColor: const Color(0xFF00D4FF),
                activeTrackColor: const Color(0xFF00D4FF).withValues(alpha: 0.25),
                inactiveThumbColor: Colors.white.withValues(alpha: 0.6),
                inactiveTrackColor: Colors.white.withValues(alpha: 0.08),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
