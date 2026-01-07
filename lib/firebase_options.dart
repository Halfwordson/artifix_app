// GENERATED FILE - DO NOT MODIFY
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCac94il1BzyOOemk9Go2ojktBTCekSEsc',
    authDomain: 'arifix-310bc.firebaseapp.com',
    projectId: 'arifix-310bc',
    storageBucket: 'arifix-310bc.appspot.com',
    messagingSenderId: '329021968891',
    appId: '1:329021968891:web:063718d5d36143d93c3b5e',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCU0pwWnHb3blSvlZMbtzh5IG8dZzzIiR0',
    appId: '1:329021968891:ios:d854ecde025148033c3b5e',
    messagingSenderId: '329021968891',
    projectId: 'arifix-310bc',
    iosBundleId: 'com.example.artifixApp',
    storageBucket: 'arifix-310bc.firebasestorage.app',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCU0pwWnHb3blSvlZMbtzh5IG8dZzzIiR0',
    appId: '1:329021968891:ios:d854ecde025148033c3b5e',
    messagingSenderId: '329021968891',
    projectId: 'arifix-310bc',
    iosBundleId: 'com.example.artifixApp',
    storageBucket: 'arifix-310bc.firebasestorage.app',
  );
}
