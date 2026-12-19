import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/widgets/appear.dart';
import '../../core/widgets/brand/koulfdar_logo.dart';
import '../../core/widgets/shapes/zellige.dart';
import '../../data/providers/session_providers.dart';

/// Logo on a fading zellige field, then hands over to onboarding or home.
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

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1600), _leave);
  }

  void _leave() {
    if (!mounted) {
      return;
    }
    final bool seen = ref.read(onboardingSeenProvider);
    context.go(seen ? '/b/home' : '/onboarding');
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
