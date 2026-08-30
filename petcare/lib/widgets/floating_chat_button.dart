import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../screens/shared/pet_ai_chat_screen.dart';
import '../theme/app_theme.dart';

/// A small floating chat button with a Lottie bird animation.
/// Intended to be placed inside a [Stack] at the bottom-right corner.
class FloatingChatButton extends StatelessWidget {
  const FloatingChatButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: 20,
      bottom: 20,
      child: GestureDetector(
        onTap: () {
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const PetAiChatScreen()));
        },
        child: Column(
          mainAxisSize: MainAxisSize
              .min, // Taake column sirf icon aur text jitni jagah le
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                // Note: Is ka alpha 0 hai, yaani ye invisible hai.
                // Agar aap circle dikhana chahte hain toh color change karein.
                color: const Color.fromARGB(0, 3, 192, 60),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryLight.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: Lottie.asset(
                  '/images/WaveyBirdie.json',
                  width: 44,
                  height: 44,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.pets,
                    color: AppTheme.primaryLight,
                    size: 28,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 0), // Icon aur text ke darmiyan gap
            Text(
              'furryAI',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(
                  255,
                  255,
                  255,
                  255,
                ), // Theme se match karta hua color
                letterSpacing: 0.5,
                shadows: [
                  Shadow(
                    blurRadius: 2.0,
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(1, 1),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
