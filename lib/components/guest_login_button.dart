import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';

class GuestLoginButton extends StatelessWidget {
  const GuestLoginButton({super.key});

  Future<void> _signInGuest(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
      if (context.mounted) context.go('/guest');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Kunde inte logga in som gäst: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      icon: const Icon(Icons.person_outline),
      label: const Text('Testa som gäst'),
      onPressed: () => _signInGuest(context),
    );
  }
}
