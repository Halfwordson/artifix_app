import 'dart:async';
import 'package:artifix_app/services/user_role_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<User?> signIn(String email, String password) async {
    try {
      final result = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final user = result.user;
      if (user != null) {
        await user.getIdToken(true); // uppdatera claims direkt efter login
      }
      return user;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  static Future<User?> register(String email, String password) async {
    try {
      final result = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final user = result.user;
      if (user != null) {
        await user.getIdToken(true); // uppdatera claims direkt efter registrering
      }
      return user;
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  static Future<void> logout() async {
    await _auth.signOut();
    await UserRoleService.clearRole();
  }

  static User? get currentUser => _auth.currentUser;

  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  static Future<void> waitForAuthReady() async {
    final completer = Completer<void>();
    late final StreamSubscription sub;
    sub = _auth.authStateChanges().listen((_) {
      sub.cancel();
      completer.complete();
    });
    await completer.future;
  }

  // Säkerställ att vi är inloggade anonymt (för gästläge och Firestore-regler)
  static Future<User?> ensureAnonymousSignIn() async {
    final user = _auth.currentUser;
    if (user == null) {
      final cred = await _auth.signInAnonymously();
      return cred.user;
    }
    return user;
  }

  static Future<void> refreshIdToken() async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.getIdToken(true);
    }
  }
}
