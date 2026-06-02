import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../presentation/screens/audio/audio_player_screen.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/register_screen.dart';
import '../../presentation/screens/document/document_vault_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/journal/journal_detail_screen.dart';
import '../../presentation/screens/journal/journal_screen.dart';
import '../../presentation/screens/map/nearby_services_screen.dart';
import '../../presentation/screens/mood/mood_tracker_screen.dart';
import '../../presentation/screens/onboarding/onboarding_screen.dart';
import '../../presentation/screens/onboarding/personalization_screen.dart';
import '../../presentation/screens/profile/profile_screen.dart';
import '../../presentation/screens/profile/subscription_screen.dart';
import '../../presentation/screens/splash/splash_screen.dart';
import '../../presentation/screens/task/task_screen.dart';
import '../../presentation/widgets/common/app_bottom_nav.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

/// Provider that exposes the configured [GoRouter].
final appRouterProvider = Provider<GoRouter>((ref) {
  // Re-evaluate redirects whenever auth state changes
  final authNotifier = _AuthChangeNotifier();

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final user = Supabase.instance.client.auth.currentUser;
      final isLoggedIn = user != null;
      final loc = state.matchedLocation;

      if (loc == '/splash') return null;

      // Not logged in → send to login unless already on an auth route
      if (!isLoggedIn) {
        final isAuthRoute = loc.startsWith('/login') ||
            loc.startsWith('/register') ||
            loc.startsWith('/onboarding');
        if (!isAuthRoute) return '/login';
        return null;
      }

      // Logged in → if on auth route, redirect home
      if (loc.startsWith('/login') || loc.startsWith('/register')) {
        return '/home';
      }

      return null;
    },
    routes: [
      // ── Splash ──────────────────────────────────────────────
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),

      // ── Onboarding ──────────────────────────────────────────
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
        routes: [
          GoRoute(
            path: 'personalization',
            builder: (context, state) => const PersonalizationScreen(),
          ),
        ],
      ),

      // ── Auth ─────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ── Main Shell (bottom nav) ──────────────────────────────
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppBottomNav(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: '/journal',
            builder: (context, state) => const JournalScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) => JournalDetailScreen(
                  journalId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/mood',
            builder: (context, state) => const MoodTrackerScreen(),
          ),
          GoRoute(
            path: '/audio',
            builder: (context, state) => const AudioPlayerScreen(),
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const TaskScreen(),
          ),
        ],
      ),

      // ── Full-screen routes (no shell) ──────────────────────
      GoRoute(
        path: '/document-vault',
        builder: (context, state) => const DocumentVaultScreen(),
      ),
      GoRoute(
        path: '/nearby-services',
        builder: (context, state) => const NearbyServicesScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/subscription',
        builder: (context, state) => const SubscriptionScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

/// Notifies GoRouter when Supabase auth state changes.
class _AuthChangeNotifier extends ChangeNotifier {
  _AuthChangeNotifier() {
    Supabase.instance.client.auth.onAuthStateChange.listen((_) {
      notifyListeners();
    });
  }
}
