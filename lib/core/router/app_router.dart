import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// --- IMPORTS FOR REAL SCREENS ---
import 'package:measure_me/features/auth/presentation/login_screen.dart';
import 'package:measure_me/features/onboarding/presentation/onboarding_screen.dart';
import 'package:measure_me/features/onboarding/presentation/splash_screen.dart';
import 'package:measure_me/features/home/presentation/main_shell.dart';

// Feature Screens
import 'package:measure_me/features/home/presentation/home_screen.dart';
import 'package:measure_me/features/gigs/presentation/post_gig_screen.dart';
import 'package:measure_me/features/interactions/presentation/my_gigs_screen.dart';
import 'package:measure_me/features/user/presentation/profile_screen.dart';
import 'package:measure_me/features/wallet/presentation/wallet_screen.dart';

// Admin
import 'package:measure_me/features/admin/presentation/admin_dashboard.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      // 1. Startup Logic
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/admin', builder: (context, state) => const AdminDashboard()),
      
      // 2. Main App Shell (Bottom Navigation)
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainShell(navigationShell: navigationShell);
        },
        branches: [
          // Branch 0: Home (Feed)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home', 
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          
          // Branch 1: Post Gig (The dedicated screen)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/post-gig', 
                builder: (context, state) => const PostGigScreen(),
              ),
            ],
          ),
          
          // Branch 2: My Gigs (Management)
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-gigs', 
                builder: (context, state) => const MyGigsScreen(),
              ),
            ],
          ),
          
          // Branch 3: Profile
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile', 
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      
      // 3. Independent Routes (Not part of Bottom Nav)
      GoRoute(path: '/wallet', builder: (context, state) => const WalletScreen()),
    ],
  );
});