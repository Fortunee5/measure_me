import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:measure_me/core/theme/app_theme.dart';
import 'package:measure_me/features/auth/data/auth_repository.dart';
import 'package:measure_me/features/onboarding/data/onboarding_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigate();
  }

  Future<void> _navigate() async {
    // Artificial delay for branding
    await Future.delayed(const Duration(seconds: 3));
    if (!mounted) return;

    final hasSeenOnboarding = await ref.read(onboardingRepositoryProvider).hasSeenOnboarding();
    final token = await ref.read(storageProvider).read(key: 'auth_token');

    if (!hasSeenOnboarding) {
      context.go('/onboarding');
    } else if (token != null) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryTeal,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Measure.me',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppTheme.secondaryGreen,
                letterSpacing: 1.5,
              ),
            ).animate().fadeIn(duration: 800.ms).scale(delay: 300.ms),
            const SizedBox(height: 20),
            const CircularProgressIndicator(color: Colors.white)
                .animate()
                .fadeIn(delay: 1000.ms),
          ],
        ),
      ),
    );
  }
}