import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../widgets/grid_painter.dart';
import '../widgets/orbit_painter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _orbitController;
  late final AnimationController _pulseController;
  late final AnimationController _contentController;
  late final AnimationController _progressController;
  late final AnimationController _starController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _pulse;
  late final Animation<double> _titleOpacity;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _subtitleOpacity;
  late final Animation<double> _progressValue;
  late final Animation<double> _statusOpacity;
  late final Animation<double> _footerOpacity;

  late final List<Star> _stars;
  int _statusIndex = 0;
  Timer? _statusTimer;

  static const _statusMessages = [
    'INITIALIZING SECURE MODULE...',
    'VERIFYING DEVICE INTEGRITY · PASSED ✓',
    'ESTABLISHING ENCRYPTED TUNNEL · CONNECTED ✓',
    'SYSTEM READY',
  ];

  @override
  void initState() {
    super.initState();
    _generateStars();
    _initControllers();
    _initAnimations();
    _startSequence();
  }

  void _generateStars() {
    final rng = Random(42);
    _stars = List.generate(50, (_) {
      return Star(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        size: 0.5 + rng.nextDouble() * 1.5,
        speed: 0.3 + rng.nextDouble() * 0.8,
        phase: rng.nextDouble() * pi * 2,
      );
    });
  }

  void _initControllers() {
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4000),
    );
    _starController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 10000),
    )..repeat();
  }

  void _initAnimations() {
    _logoScale = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
    );
    _logoOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );
    _pulse = Tween(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _titleOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );
    _subtitleOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
      ),
    );
    _progressValue = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeInOut),
    );
    _statusOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.4, 0.7, curve: Curves.easeOut),
      ),
    );
    _footerOpacity = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _contentController,
        curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
      ),
    );
  }

  void _startSequence() async {
    await Future.delayed(const Duration(milliseconds: 200));
    _logoController.forward();
    await Future.delayed(const Duration(milliseconds: 1000));
    _contentController.forward();
    await Future.delayed(const Duration(milliseconds: 500));
    _progressController.forward();

    _statusTimer = Timer.periodic(const Duration(milliseconds: 1100), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_statusIndex < _statusMessages.length - 1) {
        setState(() => _statusIndex++);
      } else {
        t.cancel();
        Future.delayed(const Duration(milliseconds: 600), () {
          if (mounted) context.go(RoutePaths.login);
        });
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _orbitController.dispose();
    _pulseController.dispose();
    _contentController.dispose();
    _progressController.dispose();
    _starController.dispose();
    _statusTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [
              Color(0xFF0D1533),
              Color(0xFF080C20),
              Color(0xFF03050E),
              Color(0xFF010204),
            ],
            stops: [0.0, 0.35, 0.7, 1.0],
          ),
        ),
        child: Stack(
          children: [_buildStarfield(), _buildNebulaGlow(), _buildContent()],
        ),
      ),
    );
  }

  Widget _buildStarfield() {
    return AnimatedBuilder(
      animation: _starController,
      builder: (context, _) => CustomPaint(
        painter: StarfieldPainter(
          animationValue: _starController.value,
          stars: _stars,
        ),
        size: Size.infinite,
      ),
    );
  }

  Widget _buildNebulaGlow() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) {
        final h = MediaQuery.of(context).size.height;
        final w = MediaQuery.of(context).size.width;
        return Stack(
          children: [
            Positioned(
              top: h * 0.2,
              left: w * 0.5 - 150,
              child: _nebula(300, const Color(0xFF1A73E8), 0.08),
            ),
            Positioned(
              top: h * 0.05,
              right: -80,
              child: _nebula(250, const Color(0xFF00BCD4), 0.05),
            ),
            Positioned(
              bottom: h * 0.1,
              left: -50,
              child: _nebula(200, AppColors.primary, 0.04),
            ),
            Positioned(
              bottom: h * 0.3,
              right: -40,
              child: _nebula(180, const Color(0xFF1A73E8), 0.03),
            ),
          ],
        );
      },
    );
  }

  Widget _nebula(double size, Color color, double baseAlpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: baseAlpha * _pulse.value),
            color.withValues(alpha: baseAlpha * 0.3 * _pulse.value),
            color.withValues(alpha: 0),
          ],
          stops: const [0.0, 0.4, 1.0],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return SafeArea(
      child: Column(
        children: [
          const Spacer(flex: 3),
          _buildLogoSection(),
          const SizedBox(height: 40),
          _buildTitle(),
          const SizedBox(height: 10),
          _buildSubtitle(),
          const Spacer(flex: 2),
          _buildProgressSection(),
          const Spacer(),
          _buildFooter(),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  Widget _buildLogoSection() {
    return AnimatedBuilder(
      animation: _logoController,
      builder: (context, _) => Opacity(
        opacity: _logoOpacity.value,
        child: Transform.scale(
          scale: _logoScale.value,
          child: SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [_buildOrbits(), _buildLogoGlow(), _buildLogo()],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrbits() {
    return AnimatedBuilder(
      animation: Listenable.merge([_orbitController, _pulseController]),
      builder: (context, _) => CustomPaint(
        painter: OrbitPainter(
          rotation: _orbitController.value * pi * 2,
          radius: 75,
          pulse: _pulse.value,
        ),
        size: const Size(220, 220),
      ),
    );
  }

  Widget _buildLogoGlow() {
    return AnimatedBuilder(
      animation: _pulse,
      builder: (context, _) => Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(
                0xFF1A73E8,
              ).withValues(alpha: 0.4 * _pulse.value),
              blurRadius: 35,
              spreadRadius: 5,
            ),
            BoxShadow(
              color: const Color(
                0xFF00BCD4,
              ).withValues(alpha: 0.2 * _pulse.value),
              blurRadius: 55,
              spreadRadius: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo() {
    return Image.asset(
      'assets/images/logo.png',
      width: 100,
      height: 100,
      fit: BoxFit.contain,
    );
  }

  Widget _buildTitle() {
    return AnimatedBuilder(
      animation: _contentController,
      builder: (context, _) => SlideTransition(
        position: _titleSlide,
        child: Opacity(
          opacity: _titleOpacity.value,
          child: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Colors.white, Color(0xFF90CAF9)],
            ).createShader(bounds),
            child: const Text(
              'V2 Platform',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 2.0,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return AnimatedBuilder(
      animation: _contentController,
      builder: (context, _) => Opacity(
        opacity: _subtitleOpacity.value,
        child: Text(
          'Security Operations · Mobile Command Center',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.45),
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    return AnimatedBuilder(
      animation: Listenable.merge([_contentController, _progressController]),
      builder: (context, _) => Opacity(
        opacity: _statusOpacity.value,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 56),
          child: Column(
            children: [
              _buildProgressBar(),
              const SizedBox(height: 18),
              _buildStatusText(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      height: 3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: Colors.white.withValues(alpha: 0.06),
      ),
      child: Stack(
        children: [
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _progressValue.value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF1A73E8),
                    const Color(0xFF00BCD4),
                    AppColors.primary,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00BCD4).withValues(alpha: 0.6),
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
          if (_progressValue.value > 0 && _progressValue.value < 1)
            Positioned(
              left:
                  (_progressValue.value *
                      (MediaQuery.of(context).size.width - 112)) -
                  4,
              top: -3,
              child: Container(
                width: 8,
                height: 9,
                decoration: BoxDecoration(
                  color: const Color(0xFF00BCD4),
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00BCD4).withValues(alpha: 0.8),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStatusText() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: Text(
        _statusMessages[_statusIndex],
        key: ValueKey(_statusIndex),
        style: TextStyle(
          fontSize: 10,
          color: _statusIndex == _statusMessages.length - 1
              ? const Color(0xFF00BCD4).withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.4),
          letterSpacing: 2.0,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return AnimatedBuilder(
      animation: _contentController,
      builder: (context, _) => Opacity(
        opacity: _footerOpacity.value,
        child: Text(
          'V2SECURE.VN · v1.0.0 (build 1)',
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withValues(alpha: 0.18),
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}
