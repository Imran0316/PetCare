import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../../theme/app_theme.dart';
import '../../main.dart';

/// A visually rich splash screen with animated floating particles,
/// gradient background, glow effects, and the WaveyBirdie Lottie animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final AnimationController _slideController;
  late final Animation<Offset> _slideAnimation;
  late final AnimationController _particleController;

  @override
  void initState() {
    super.initState();

    // ── Fade-in for text ──
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) _fadeController.forward();
    });

    // ── Pulse / glow effect for the logo area ──
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // ── Slide-up for subtitle ──
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) _slideController.forward();
    });

    // ── Particle animation loop ──
    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    // ── Navigate away after splash ──
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const AuthGate()),
        );
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    _slideController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Layer 1: Rich gradient background ──
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF061F10),
                  Color(0xFF0A2E1A),
                  Color(0xFF0D3B20),
                  Color(0xFF0F4A28),
                  Color(0xFF0A2E1A),
                ],
                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
              ),
            ),
          ),

          // ── Layer 2: Subtle radial glow top-center ──
          Positioned(
            top: -size.height * 0.15,
            left: size.width * 0.1,
            right: size.width * 0.1,
            child: Container(
              height: size.height * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primaryDark.withValues(alpha: 0.25),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Layer 3: Radial glow bottom-left ──
          Positioned(
            bottom: -size.height * 0.2,
            left: -size.width * 0.15,
            child: Container(
              width: size.width * 0.6,
              height: size.height * 0.5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF1A6B3C).withValues(alpha: 0.2),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Layer 4: Animated floating particles ──
          AnimatedBuilder(
            animation: _particleController,
            builder: (context, _) {
              return CustomPaint(
                size: Size(size.width, size.height),
                painter: _ParticlePainter(
                  progress: _particleController.value,
                ),
              );
            },
          ),

          // ── Layer 5: Center content ──
          SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Glow + Bird stacked on top of each other
                  SizedBox(
                    width: 240,
                    height: 240,
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, _) {
                        return Stack(
                          alignment: Alignment.center,
                          children: [
                            // Pulsing glow circle behind the bird
                            Container(
                              width: 240 * _pulseAnimation.value,
                              height: 240 * _pulseAnimation.value,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: RadialGradient(
                                  colors: [
                                    AppTheme.primaryDark
                                        .withValues(alpha: 0.35 * _pulseAnimation.value),
                                    AppTheme.primaryDark
                                        .withValues(alpha: 0.12 * _pulseAnimation.value),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                            // Lottie bird with pulse
                            Transform.scale(
                              scale: _pulseAnimation.value,
                              child: Lottie.asset(
                                'images/WaveyBirdie.json',
                                width: 180,
                                height: 180,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.pets,
                                  size: 120,
                                  color: AppTheme.primaryLight,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 28),

                  // App name with fade-in
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Text(
                      'PawfectCare',
                      style: AppTheme.sora(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.white,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Subtitle with slide-up + fade
                  SlideTransition(
                    position: _slideAnimation,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        'Your pet care companion',
                        style: AppTheme.sora(
                          fontSize: 15,
                          color: AppTheme.primaryLight.withValues(alpha: 0.85),
                          letterSpacing: 1.0,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 56),

                  // Loading dots
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: const _LoadingDots(),
                  ),
                ],
              ),
            ),
          ),

          // ── Layer 6: Bottom decorative wave line ──
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: CustomPaint(
                size: Size(double.infinity, 30),
                painter: _WavePainter(
                  color: AppTheme.primaryLight.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),

          // ── Version text ──
          Positioned(
            bottom: 24,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Text(
                'v1.0.0',
                textAlign: TextAlign.center,
                style: AppTheme.sora(
                  fontSize: 11,
                  color: AppTheme.textLight.withValues(alpha: 0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Floating particles painter ──────────────────────────────────
class _ParticlePainter extends CustomPainter {
  _ParticlePainter({required this.progress});
  final double progress;

  static final _random = Random(42);
  static final _particles = List.generate(30, (i) {
    return _Particle(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      size: 2.0 + _random.nextDouble() * 4.0,
      speed: 0.3 + _random.nextDouble() * 0.7,
      opacity: 0.1 + _random.nextDouble() * 0.25,
      phase: _random.nextDouble() * pi * 2,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _particles) {
      final dx = p.x * size.width +
          sin(progress * 2 * pi * p.speed + p.phase) * 30;
      final dy = (p.y * size.height -
              progress * p.speed * size.height * 0.3 +
              size.height) %
          size.height;

      final paint = Paint()
        ..color = AppTheme.primaryLight.withValues(alpha: p.opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

      canvas.drawCircle(Offset(dx, dy), p.size, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) => old.progress != progress;
}

class _Particle {
  final double x, y, size, speed, opacity, phase;
  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.opacity,
    required this.phase,
  });
}

// ── Wave painter for bottom decoration ─────────────────────
class _WavePainter extends CustomPainter {
  _WavePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path();
    path.moveTo(0, size.height / 2);

    for (double x = 0; x <= size.width; x++) {
      final y = size.height / 2 + sin(x * 0.03) * 8 + sin(x * 0.015) * 4;
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter old) => false;
}

// ── Loading dots animation ──────────────────────────────────
class _LoadingDots extends StatefulWidget {
  const _LoadingDots();
  @override
  State<_LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<_LoadingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final offset = i * 0.33;
            final value = ((_controller.value + offset) % 1.0);
            final opacity = (sin(value * pi)).clamp(0.0, 1.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.primaryLight.withValues(alpha: opacity * 0.7),
              ),
            );
          }),
        );
      },
    );
  }
}
