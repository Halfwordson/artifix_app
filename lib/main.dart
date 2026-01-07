import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'web_url_strategy.dart';
import 'firebase_options.dart';
import 'app.dart'; // <- Denna fil innehåller ArtifixApp-klassen
import 'package:artifix_app/services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🛠 Web-only: aktivera path URL strategy (no-op på iOS/Android/Desktop)
  configureWebUrlStrategy();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Säkerställ att vi har en inloggad (anonym) användare för Firestore-regler
  await AuthService.ensureAnonymousSignIn();

  runApp(const ArtifixApp());
}
