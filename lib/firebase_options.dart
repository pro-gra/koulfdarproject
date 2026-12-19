import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase client configuration for Koulfdar.
/// Regenerate with FlutterFire CLI when adding more platforms.
abstract final class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'Koulfdar Firebase is currently configured for Android and Web.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCj6meYeabPNgJqoJUOKpK7QYiKQddw-nQ',
    appId: '1:940017931009:web:2e3be4005f275328e2c100',
    messagingSenderId: '940017931009',
    projectId: 'koulfdar-ac4e5',
    authDomain: 'koulfdar-ac4e5.firebaseapp.com',
    storageBucket: 'koulfdar-ac4e5.firebasestorage.app',
    measurementId: 'G-7MQQJ0T9S0',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBgTcOHWup33VmuOhS0Q1AcHPzDBEsYFjg',
    appId: '1:940017931009:android:a679a06b43af5ca9e2c100',
    messagingSenderId: '940017931009',
    projectId: 'koulfdar-ac4e5',
    storageBucket: 'koulfdar-ac4e5.firebasestorage.app',
  );
}
