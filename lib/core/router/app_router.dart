import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/landing_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/register_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/profile/screens/medical_profile_screen.dart';
import '../../features/qrcode/screens/qr_code_screen.dart';
import '../../features/risk/screens/risk_analysis_screen.dart';
import '../../features/history/screens/scan_history_screen.dart';
import '../../features/scan/screens/scan_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/admin/screens/admin_dashboard_screen.dart';
import '../../features/emergency/screens/emergency_view_screen.dart';
import '../providers/auth_provider.dart';
import '../widgets/main_nav_scaffold.dart';

class AppRouter {
  static GoRouter router(AuthProvider authProvider) {
    return GoRouter(
      initialLocation: '/',
      refreshListenable: authProvider,
      redirect: (context, state) {
        if (authProvider.loading) return null;

        final isLoggedIn = authProvider.isLoggedIn;
        final isAuthRoute = state.matchedLocation == '/login' ||
            state.matchedLocation == '/register' ||
            state.matchedLocation == '/forgot-password' ||
            state.matchedLocation == '/';

        // Not logged in and trying to access protected route
        if (!isLoggedIn && !isAuthRoute) {
          // Allow emergency view without auth
          if (state.matchedLocation.startsWith('/emergency/')) return null;
          return '/';
        }

        // Logged in and trying to access auth screens
        if (isLoggedIn && isAuthRoute) {
          return authProvider.user!.isAdmin ? '/admin' : '/dashboard';
        }

        return null;
      },
      routes: [
        // Public routes
        GoRoute(
          path: '/',
          builder: (context, state) => const LandingScreen(),
        ),
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (context, state) => const ForgotPasswordScreen(),
        ),
        GoRoute(
          path: '/emergency/:qrToken',
          builder: (context, state) {
            final qrToken = state.pathParameters['qrToken']!;
            return EmergencyViewScreen(qrToken: qrToken);
          },
        ),

        // Protected routes wrapped in shell for bottom nav
        ShellRoute(
          builder: (context, state, child) {
            return MainNavScaffold(child: child);
          },
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
            GoRoute(
              path: '/profile',
              builder: (context, state) => const MedicalProfileScreen(),
            ),
            GoRoute(
              path: '/qr-code',
              builder: (context, state) => const QrCodeScreen(),
            ),
            GoRoute(
              path: '/risk-analysis',
              builder: (context, state) => const RiskAnalysisScreen(),
            ),
            GoRoute(
              path: '/history',
              builder: (context, state) => const ScanHistoryScreen(),
            ),
            GoRoute(
              path: '/scan',
              builder: (context, state) => const ScanScreen(),
            ),
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),

        // Admin routes (separate shell, no user bottom nav)
        GoRoute(
          path: '/admin',
          builder: (context, state) => const AdminDashboardScreen(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        backgroundColor: const Color(0xFF0A0F1D),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFEF4444), size: 48),
              const SizedBox(height: 16),
              const Text(
                'Page not found',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go('/'),
                child: const Text('Go Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
