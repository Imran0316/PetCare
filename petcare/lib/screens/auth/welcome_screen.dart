import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../theme/app_theme.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FDF9),
      body: Stack(
        children: [
          // ── Soft gradient background ─────────────────────────────
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF9FDF9),
                    Color(0xFFF0F9F0),
                    Color(0xFFE8F5E8),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),

          // ── Decorative soft circles ─────────────────────────────
          Positioned(
            top: -80,
            right: -60,
            child: _decorativeCircle(200, AppTheme.primaryLight.withValues(alpha: 0.15)),
          ),
          Positioned(
            top: 120,
            left: -100,
            child: _decorativeCircle(160, AppTheme.primaryLight.withValues(alpha: 0.1)),
          ),
          Positioned(
            bottom: 200,
            right: -40,
            child: _decorativeCircle(120, AppTheme.primaryLight.withValues(alpha: 0.08)),
          ),

          // ── Scattered paw prints ────────────────────────────────
          const Positioned(
            top: 80,
            right: 40,
            child: _PawPrint(size: 28, opacity: 0.08, angle: -0.3),
          ),
          const Positioned(
            top: 160,
            left: 30,
            child: _PawPrint(size: 22, opacity: 0.06, angle: 0.4),
          ),
          const Positioned(
            top: 300,
            right: 80,
            child: _PawPrint(size: 18, opacity: 0.05, angle: 0.8),
          ),
          const Positioned(
            bottom: 300,
            left: 20,
            child: _PawPrint(size: 24, opacity: 0.07, angle: -0.5),
          ),
          const Positioned(
            bottom: 250,
            right: 60,
            child: _PawPrint(size: 20, opacity: 0.06, angle: 0.2),
          ),

          // ── Main content ────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // Logo with soft green glow
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryDark.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Image.asset(
                      'lib/assets/images/logo/logo.png',
                      height: 48,
                      errorBuilder: (_, _, _) => Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.pets, color: AppTheme.primaryDark, size: 32),
                          const SizedBox(width: 6),
                          Text(
                            'PawfectCare',
                            style: GoogleFonts.sora(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(flex: 1),

                  // Welcome text
                  Text(
                    'Welcome to',
                    style: GoogleFonts.sora(
                      fontSize: 26,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'PawfectCare',
                    style: GoogleFonts.sora(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryDark,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'All-in-one care for your pets,\nall in your pocket.',
                    style: GoogleFonts.sora(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppTheme.textLight,
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const Spacer(flex: 1),

                  // ── Pet image with soft shadow & glow ────────────
                  SizedBox(
                    height: 260,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Soft green circle behind the image
                        Container(
                          width: 240,
                          height: 240,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppTheme.primaryLight.withValues(alpha: 0.25),
                                AppTheme.primaryLight.withValues(alpha: 0.05),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        // The pet image
                        Image.asset(
                          'lib/assets/images/petsImages/dog_cat.jfif',
                          height: 240,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('🐶', style: TextStyle(fontSize: 80)),
                              SizedBox(width: 8),
                              Text('🐱', style: TextStyle(fontSize: 80)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(flex: 1),

                  // ── Get Started button ───────────────────────────
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SignupScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryDark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        elevation: 0,
                        shadowColor: Colors.transparent,
                      ),
                      child: Text(
                        'Get Started',
                        style: GoogleFonts.sora(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Already have account
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: Text(
                      'I already have an account',
                      style: GoogleFonts.sora(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textLight,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _decorativeCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}

// ── Paw Print Widget ─────────────────────────────────────────────────
class _PawPrint extends StatelessWidget {
  const _PawPrint({
    required this.size,
    required this.opacity,
    required this.angle,
  });

  final double size;
  final double opacity;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Icon(
        Icons.pets,
        size: size,
        color: AppTheme.primaryDark.withValues(alpha: opacity),
      ),
    );
  }
}
