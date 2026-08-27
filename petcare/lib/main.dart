import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'theme/app_theme.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'services/notification_service.dart';
import 'services/messaging_service.dart';
import 'screens/auth/email_verification_screen.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/owner/owner_dashboard.dart';
import 'screens/store/store_dashboard.dart';
import 'screens/shelter/shelter_dashboard.dart';
import 'screens/vet/veterinarian_dashboard.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await FirestoreService.configureOfflinePersistence();
  await NotificationService.instance.initialize();
  await MessagingService.instance.initialize();
  runApp(const PawfectCareApp());
}

class PawfectCareApp extends StatelessWidget {
  const PawfectCareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthService(),
      child: MaterialApp(
        title: 'PawfectCare',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
      ),
    );
  }
}

/// Listens to auth state and routes to the appropriate screen.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();

    return StreamBuilder(
      stream: auth.authStateChanges,
      builder: (context, snapshot) {
        // Show a cozy loading state while checking auth
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'lib/assets/images/logo/logo.png',
                    height: 56,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.pets,
                      size: 56,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const CircularProgressIndicator(
                    color: AppTheme.primaryDark,
                    strokeWidth: 2.5,
                  ),
                ],
              ),
            ),
          );
        }

        // User is logged in — check email verification first
        if (snapshot.hasData) {
          // Check if email verification is needed
          if (!auth.isEmailVerified) {
            return const EmailVerificationScreen();
          }

          return FutureBuilder<UserRole?>(
            future: auth.getUserRole(),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  backgroundColor: Colors.white,
                  body: const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryDark,
                    ),
                  ),
                );
              }

              final role = roleSnapshot.data ?? UserRole.petOwner;

              switch (role) {
                case UserRole.petOwner:
                  return const OwnerDashboard();
                case UserRole.petStore:
                  return const StoreDashboard();
                case UserRole.petShelter:
                  return const ShelterDashboard();
                case UserRole.veterinarian:
                  return const VeterinarianDashboard();
              }
            },
          );
        }

        // Not logged in — show welcome screen
        return const WelcomeScreen();
      },
    );
  }
}
