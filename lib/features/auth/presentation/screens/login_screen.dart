import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../shared/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../shared/widgets/v2_glass_card.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberDevice = true;
  bool _isLoading = false;

  late final AnimationController _blobA;
  late final AnimationController _blobB;
  late final AnimationController _blobC;
  late final AnimationController _contentController;
  late final Animation<double> _contentFade;
  late final Animation<Offset> _contentSlide;

  @override
  void initState() {
    super.initState();
    _blobA = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200))
      ..repeat(reverse: true);
    _blobB = AnimationController(vsync: this, duration: const Duration(milliseconds: 5800))
      ..repeat(reverse: true);
    _blobC = AnimationController(vsync: this, duration: const Duration(milliseconds: 3600))
      ..repeat(reverse: true);
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _contentFade = Tween(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOut),
    );
    _contentSlide = Tween(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(CurvedAnimation(parent: _contentController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _blobA.dispose();
    _blobB.dispose();
    _blobC.dispose();
    _contentController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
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

  // ─── Background ────────────────────────────────────────────────────────────

  Widget _buildBackground() {
    return Container(
      color: AppColors.canvas,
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

  // ─── Content ───────────────────────────────────────────────────────────────

  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          const SizedBox(height: 72),
          _buildHeader(),
          const SizedBox(height: 36),
          _buildForm(),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.20),
                blurRadius: 32,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
        ),
        const SizedBox(height: 20),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            begin: Alignment(-0.8, 0),
            end: Alignment(1.0, 0),
            colors: [Colors.white, Color(0xFF93C5FD)],
          ).createShader(bounds),
          child: const Text(
            'Sign In',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w600,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'V2 Security · Operations Center',
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.30),
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }

  Widget _buildForm() {
    return V2GlassCard(
      borderRadius: 28,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        children: [
          _buildInput(
            controller: _emailController,
            hint: 'Work email',
            icon: Icons.alternate_email_rounded,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 10),
          _buildInput(
            controller: _passwordController,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            obscure: _obscurePassword,
            suffix: GestureDetector(
              onTap: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
              child: Icon(
                _obscurePassword
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: Colors.white.withValues(alpha: 0.28),
                size: 17,
              ),
            ),
          ),
          const SizedBox(height: 18),
          _buildRememberRow(),
          const SizedBox(height: 22),
          _buildPrimaryButton(),
        ],
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscure = false,
    Widget? suffix,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.04),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.10),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 15),
              Icon(icon, color: Colors.white.withValues(alpha: 0.28), size: 17),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  keyboardType: keyboardType,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.22),
                      fontSize: 15,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (suffix != null) ...[
                suffix,
                const SizedBox(width: 15),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRememberRow() {
    return Row(
      children: [
        GestureDetector(
          onTap: () => setState(() => _rememberDevice = !_rememberDevice),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: _rememberDevice
                  ? const Color(0xFF2563EB).withValues(alpha: 0.85)
                  : Colors.transparent,
              border: Border.all(
                color: _rememberDevice
                    ? const Color(0xFF60A5FA).withValues(alpha: 0.5)
                    : Colors.white.withValues(alpha: 0.18),
                width: 1,
              ),
            ),
            child: _rememberDevice
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 12)
                : null,
          ),
        ),
        const SizedBox(width: 9),
        Text(
          'Remember this device',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white.withValues(alpha: 0.38),
            fontWeight: FontWeight.w400,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: () {},
          child: Text(
            'Forgot password?',
            style: TextStyle(
              fontSize: 13,
              color: const Color(0xFF60A5FA).withValues(alpha: 0.75),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPrimaryButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _handleLogin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                begin: const Alignment(-1.0, -0.8),
                end: const Alignment(0.8, 1.0),
                colors: [
                  const Color(0xFF2563EB).withValues(alpha: 0.55),
                  const Color(0xFF1040BB).withValues(alpha: 0.40),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF60A5FA).withValues(alpha: 0.25),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Center(
              child: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 1.8,
                      ),
                    )
                  : const Text(
                      'Continue',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleLogin() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isLoading = false);
      context.go(RoutePaths.mfa);
    }
  }
}
