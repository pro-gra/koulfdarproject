import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.initialized,
    this.message,
  });

  final bool initialized;
  final String? message;
}

abstract final class FirebaseBootstrap {
  static Future<FirebaseBootstrapResult> initialize() async {
    if (Firebase.apps.isNotEmpty) {
      return const FirebaseBootstrapResult(initialized: true);
    }

    try {
      if (kIsWeb) {
        const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');
        const String appId = String.fromEnvironment('FIREBASE_APP_ID');
        const String messagingSenderId =
            String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
        const String authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
        const String storageBucket =
            String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

        if (apiKey.isEmpty || appId.isEmpty || messagingSenderId.isEmpty) {
          return const FirebaseBootstrapResult(
            initialized: false,
            message: 'Web Firebase configuration is missing. Run with the Firebase dart-defines after registering the Koulfdar Web app.',
          );
        }

        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: apiKey,
            appId: appId,
            messagingSenderId: messagingSenderId,
            projectId: AppConfig.firebaseProjectId,
            authDomain: authDomain.isEmpty ? null : authDomain,
            storageBucket: storageBucket.isEmpty ? null : storageBucket,
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
      return const FirebaseBootstrapResult(initialized: true);
    } on FirebaseException catch (error) {
      return FirebaseBootstrapResult(
        initialized: false,
        message: 'Firebase could not initialize (${error.code}). Check the platform configuration.',
      );
    } catch (error) {
      return FirebaseBootstrapResult(
        initialized: false,
        message: 'Firebase initialization failed: $error',
      );
    }
  }
}