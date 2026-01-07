// lib/app_router.dart
import 'dart:async'; // <-- VIKTIGT
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/user_role_service.dart';
import 'models/user_role.dart';

// Skärmar
import 'package:artifix_app/screens/splash/splash_screen.dart';
import 'package:artifix_app/screens/auth/login_screen.dart';
import 'package:artifix_app/screens/auth/register_screen.dart';
import 'package:artifix_app/screens/guest/guest_home_screen.dart';
import 'package:artifix_app/screens/interest/interest_form_screen.dart';
import 'package:artifix_app/screens/handyman/handyman_home_screen.dart';
import 'package:artifix_app/screens/booking/booking_screen.dart';
import 'package:artifix_app/screens/booking/new_booking_screen.dart';
import 'package:artifix_app/screens/admin/admin_interest_screen.dart'; // kompakt version
import 'package:artifix_app/screens/admin/backfill_created_at_screen.dart';
import 'package:artifix_app/screens/admin/backfill_created_at_bookings_screen.dart';
import 'package:artifix_app/screens/admin/admin_experts_screen.dart';
import 'package:artifix_app/screens/guest/guest_experts_screen.dart';
import 'package:artifix_app/screens/guest/expert_apply_screen.dart';
import 'package:artifix_app/screens/admin/admin_call_sessions_screen.dart';

Future<UserRole> _getRole() async => UserRoleService.getRole();
String _roleHomeFrom(UserRole r) => r == UserRole.admin
    ? '/bookings'
    : r == UserRole.handyman
        ? '/handyman'
        : '/guest';

/// Triggar GoRouter refresh när auth ändras.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;
  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    debugLogDiagnostics: false,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(
      FirebaseAuth.instance.userChanges(),
    ),
    redirect: (context, state) async {
      final user = FirebaseAuth.instance.currentUser;
      final loc = state.uri.toString();

      if (loc == '/splash') return null;

      final isPublic =
          loc == '/login' || loc == '/register' || loc == '/guest' || loc == '/interest';
      if (user == null) return isPublic ? null : '/login';

      if (loc == '/login' || loc == '/register') {
        final role = await _getRole();
        final home = _roleHomeFrom(role);
        if (loc != home) return home;
        return null;
      }

      final isAdminRoute = loc.startsWith('/admin') || loc == '/bookings';
      if (isAdminRoute) {
        final role = await _getRole();
        if (role != UserRole.admin) return _roleHomeFrom(role);
      }

      if (loc == '/handyman') {
        final role = await _getRole();
        if (role != UserRole.handyman && role != UserRole.admin) {
          return _roleHomeFrom(role);
        }
      }

      return null;
    },
    routes: <RouteBase>[
      GoRoute(path: '/splash', name: 'splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/login', name: 'login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', name: 'register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/guest', name: 'guest_home', builder: (_, __) => const GuestHomeScreen()),
      GoRoute(path: '/experts', name: 'guest_experts', builder: (_, __) => const GuestExpertsScreen()),
      GoRoute(path: '/expert-apply', name: 'expert_apply', builder: (_, __) => const ExpertApplyScreen()),
      GoRoute(path: '/interest', name: 'interest_form', builder: (_, __) => const InterestFormScreen()),
      GoRoute(path: '/handyman', name: 'handyman_home', builder: (_, __) => const HandymanHomeScreen()),

      GoRoute(
        path: '/bookings',
        name: 'bookings',
        builder: (_, __) => const BookingScreen(),
        routes: [
          GoRoute(
            path: 'new',
            name: 'new_booking',
            builder: (_, __) => const NewBookingScreen(),
          ),
        ],
      ),

      GoRoute(
        path: '/admin/interests',
        name: 'admin_interests',
        builder: (_, __) => const AdminInterestScreen(),
      ),
      GoRoute(
        path: '/admin/experts',
        name: 'admin_experts',
        builder: (_, __) => const AdminExpertsScreen(),
      ),
      GoRoute(
        path: '/admin/call-sessions',
        name: 'admin_call_sessions',
        builder: (_, __) => const AdminCallSessionsScreen(),
      ),
      GoRoute(
        path: '/admin/backfill',
        name: 'admin_backfill_interests',
        builder: (_, __) => const BackfillCreatedAtScreen(),
      ),
      GoRoute(
        path: '/admin/backfill-bookings',
        name: 'admin_backfill_bookings',
        builder: (_, __) => const BackfillCreatedAtBookingsScreen(),
      ),

      GoRoute(path: '/', redirect: (_, __) => '/splash'),
    ],
  );
}
