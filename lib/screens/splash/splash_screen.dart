import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:artifix_app/services/auth_service.dart';
import 'package:artifix_app/services/user_role_service.dart';
import 'package:artifix_app/models/user_role.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      await AuthService.waitForAuthReady();
      if (!mounted) return;

      final user = FirebaseAuth.instance.currentUser;
      final role = await UserRoleService.getRole();
      if (!mounted) return;

      final email = user?.email?.toLowerCase() ?? '';

      debugPrint('👤 Inloggad e-post: $email');
      debugPrint('🎭 Användarroll: $role');

      if (email == 'admin@artifix.se') {
        context.go('/admin/interests');
      } else if (email == 'handyman@artifix.se') {
        context.go('/handyman');
      } else if (role == UserRole.guest) {
        context.go('/guest');
      } else {
        context.go('/guest'); // Fallback
      }
    } catch (e) {
      debugPrint('❌ Fel i SplashScreen init: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ett fel uppstod: $e')),
        );
        context.go('/guest'); // Absolut fallback
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
