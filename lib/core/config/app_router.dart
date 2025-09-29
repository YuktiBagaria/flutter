// lib/core/config/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/pages/splash_page.dart';
import '../../presentation/pages/onboarding/welcome_page.dart';
import '../../presentation/pages/onboarding/login_page.dart';
import '../../presentation/pages/onboarding/signup_page.dart';
import '../../presentation/pages/onboarding/mode_selection_page.dart';
import '../../presentation/pages/main_navigation.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/chatbot/ai_chat_page.dart';
import '../../presentation/pages/trackers/trackers_page.dart';
import '../../presentation/pages/calendar/calendar_page.dart';
import '../../presentation/pages/profile/profile_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final isAuthenticated = authProvider.isAuthenticated;
      final isLoading = authProvider.authState == AuthState.loading;

      // If loading, stay on current route
      if (isLoading) return null;

      // If not authenticated and not on auth pages, redirect to welcome
      final authPages = ['/splash', '/welcome', '/login', '/signup', '/mode-selection'];
      if (!isAuthenticated && !authPages.contains(state.matchedLocation)) {
        return '/welcome';
      }

      // If authenticated and on auth pages, redirect to home
      if (isAuthenticated && authPages.contains(state.matchedLocation)) {
        return '/home';
      }

      return null;
    },
    routes: [
      // Splash Screen
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      
      // Auth Routes
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomePage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: '/mode-selection',
        builder: (context, state) => const ModeSelectionPage(),
      ),
      
      // Main App Routes with Bottom Navigation
      ShellRoute(
        builder: (context, state, child) => MainNavigation(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/chat',
            builder: (context, state) => const AIChatPage(),
          ),
          GoRoute(
            path: '/trackers',
            builder: (context, state) => const TrackersPage(),
          ),
          GoRoute(
            path: '/calendar',
            builder: (context, state) => const CalendarPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Page not found: ${state.matchedLocation}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
}