import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';

class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({required this.initialized, this.message});
  final bool initialized;
  final String? message;
}

final Provider<FirebaseBootstrapResult> firebaseBootstrapResultProvider =
    Provider<FirebaseBootstrapResult>(
  (Ref ref) => const FirebaseBootstrapResult(initialized: false),
);

abstract final class FirebaseBootstrap {
  static Future<FirebaseBootstrapResult> initialize() async {
    if (AppConfig.firebaseProjectId == 'NOT_CONFIGURED') {
      return const FirebaseBootstrapResult(
        initialized: false,
        message: 'Koulfdar Firebase is not configured. The app is running in demo mode.',
      );
    }
    if (Firebase.apps.isNotEmpty) {
      return const FirebaseBootstrapResult(initialized: true);
    }
    try {
      if (kIsWeb) {
        const String apiKey = String.fromEnvironment('FIREBASE_API_KEY');
        const String appId = String.fromEnvironment('FIREBASE_APP_ID');
        const String senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
        const String authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
        const String bucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
        if (apiKey.isEmpty || appId.isEmpty || senderId.isEmpty) {
          return const FirebaseBootstrapResult(initialized: false, message: 'Koulfdar Web Firebase configuration is missing.');
        }
        await Firebase.initializeApp(options: FirebaseOptions(
          apiKey: apiKey,
          appId: appId,
          messagingSenderId: senderId,
          projectId: AppConfig.firebaseProjectId,
          authDomain: authDomain.isEmpty ? null : authDomain,
          storageBucket: bucket.isEmpty ? null : bucket,
        ));
      } else {
        await Firebase.initializeApp();
      }
      return const FirebaseBootstrapResult(initialized: true);
    } on FirebaseException catch (error) {
      return FirebaseBootstrapResult(initialized: false, message: 'Firebase could not initialize (${error.code}). Check Koulfdar platform configuration.');
    } catch (error) {
      return FirebaseBootstrapResult(initialized: false, message: 'Firebase initialization failed: $error');
    }
  }
}
