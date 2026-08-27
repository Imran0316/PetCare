import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _emailSent = false;
  bool _checking = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Auto-check verification status every 3 seconds
    _timer = Timer.periodic(const Duration(seconds: 3), (_) async {
      final auth = context.read<AuthService>();
      await auth.reloadUser();
      if (auth.isEmailVerified && mounted) {
        // Email verified — navigate back to root so AuthGate routes correctly
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _sendVerification() async {
    setState(() => _checking = true);
    final auth = context.read<AuthService>();
    final error = await auth.sendEmailVerification();
    if (mounted) {
      setState(() {
        _checking = false;
        _emailSent = error == null;
      });
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.read<AuthService>();
    final email = auth.currentUser?.email ?? '';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(flex: 2),
              // Icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.primaryDark.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_unread_outlined,
                  size: 56,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                'Verify your email',
                style: AppTheme.sora(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'We sent a verification link to',
                style: AppTheme.sora(
                  fontSize: 14,
                  color: AppTheme.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                email,
                style: AppTheme.sora(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primaryDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Check your inbox and click the link to verify your account.',
                style: AppTheme.sora(
                  fontSize: 13,
                  color: AppTheme.textLight,
                ),
                textAlign: TextAlign.center,
              ),
              const Spacer(flex: 2),
              // Resend button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _checking ? null : _sendVerification,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryDark,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _checking
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          _emailSent ? 'Resend verification email' : 'Send verification email',
                          style: AppTheme.sora(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 16),
              if (_emailSent)
                Text(
                  '✅ Verification email sent! Check your inbox.',
                  style: AppTheme.sora(
                    fontSize: 13,
                    color: AppTheme.primaryDark,
                  ),
                ),
              const SizedBox(height: 16),
              // Sign out option
              TextButton(
                onPressed: () => auth.signOut(),
                child: Text(
                  'Sign out',
                  style: AppTheme.sora(
                    fontSize: 14,
                    color: AppTheme.textLight,
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
