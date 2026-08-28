import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../widgets/shared_widgets.dart';
import '../../theme/app_theme.dart';

/// Shown after signup to confirm the user's role.
/// In this app, role is set during signup, so this screen
/// serves as a post-signup welcome/onboarding screen.
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const PawfectLogo(size: 100),
              const SizedBox(height: 24),
              Text(
                'Welcome to PawfectCare! 🐾',
                style: GoogleFonts.poppins(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your account has been created successfully!',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Text(
                'You\'re all set. Tap below to get started.',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: AppTheme.primaryDark,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              PrimaryButton(
                text: 'Get Started',
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
