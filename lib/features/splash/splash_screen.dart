import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/brand/koulfdar_logo.dart';
import '../../core/widgets/shapes/zellige.dart';
import '../../data/providers/session_providers.dart';
import '../../data/repositories/firebase_user_repository.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: AppMotion.slow,
  )..forward();
  Timer? _timer;
  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 900), _leave);
  }

  Future<void> _leave() async {
    if (!mounted || _leaving) return;
    _leaving = true;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        final repository = FirebaseUserRepository();
        final profile = await repository.getProfile(user.uid);
        final application = await repository.getCookApplication(user.uid);
    final cookProfile = await repository.getCookProfile(user.uid);
        if (!mounted) return;
        ref.read(sessionProvider.notifier).restoreProfile(
          user: user,
          profile: profile,
          application: application,
          cookProfile: cookProfile,
        );
      } catch (_) {
        // Keep the authenticated session available even if profile hydration
        // is temporarily unavailable; the profile screen can retry later.
      }
      if (!mounted) return;
      context.go('/b/home');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    context.go(prefs.getBool('koulfdar_onboarding_seen') == true
        ? '/b/home'
        : '/onboarding');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          FadeTransition(
            opacity: context.reduceMotion
                ? const AlwaysStoppedAnimation<double>(1)
                : CurvedAnimation(parent: _fade, curve: Curves.easeOut),
            child: ZelligeBackground(
              color: context.borderColor,
              cell: 56,
              fadeTop: true,
              fadeBottom: true,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Appear(child: KoulfdarMark(size: 104)),
                const SizedBox(height: 22),
                const Appear(
                  index: 1,
                  child: KoulfdarWordmark(fontSize: 42, showMark: false),
                ),
                const SizedBox(height: 8),
                Appear(
                  index: 2,
                  child: Text(
                    context.l10n.appTagline,
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.mutedColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
