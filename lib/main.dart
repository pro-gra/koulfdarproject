import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/services/firebase_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final FirebaseBootstrapResult firebaseResult =
      await FirebaseBootstrap.initialize();
  runApp(
    ProviderScope(
      overrides: <Override>[
        firebaseBootstrapResultProvider.overrideWithValue(firebaseResult),
      ],
      child: const KoulfdarApp(),
    ),
  );
}