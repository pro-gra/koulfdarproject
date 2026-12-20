import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization/l10n_ext.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/theme_ext.dart';
import '../../core/widgets/brand/koulfdar_logo.dart';
import '../../core/widgets/buttons.dart';
import '../../core/widgets/inputs.dart';
import '../../core/widgets/overlays.dart';
import '../../core/widgets/shapes/arch.dart';
import '../../core/widgets/shapes/zellige.dart';
import '../../data/providers/session_providers.dart';
import '../../data/models/session.dart';
import '../../data/providers/orders_providers.dart';
import '../../data/providers/favorites_providers.dart';
import '../../data/repositories/firebase_user_repository.dart';

enum _LoginStep { phone, otp }

/// Phone number and Firebase SMS verification.
///
/// With [modal] true the screen was pushed from another flow (for example
/// the cart) and pops with `true` once signed in, `false` for guest.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.modal = false, this.nextRoute});

  final bool modal;
  final String? nextRoute;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _phone = TextEditingController();
  _LoginStep _step = _LoginStep.phone;
  bool _invalid = false;
  bool _busy = false;
  String _code = '';
  String _countryCode = '+212';
  String? _verificationId;
  ConfirmationResult? _webConfirmation;
  int _seconds = 0;
  Timer? _timer;

  bool get _validPhone {
    final String digits = _phone.text;
    if (_countryCode == '+212') {
      return digits.length == 9 && '567'.contains(digits[0]);
    }
    if (_countryCode == '+86') {
      return digits.length == 11 && digits.startsWith('1') &&
          '3456789'.contains(digits[1]);
    }
    return false;
  }

  int get _phoneLength => _countryCode == '+86' ? 11 : 9;
  String get _phoneHint => _countryCode == '+86' ? '138 0013 8000' : '6 12 34 56 78';

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _seconds = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (Timer t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _seconds--);
      if (_seconds <= 0) {
        t.cancel();
      }
    });
  }

  Future<void> _sendCode() async {
    if (!_validPhone) {
      setState(() => _invalid = true);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _invalid = false;
      _busy = true;
    });
    try {
      final String phoneNumber = '$_countryCode${_phone.text}';
      if (kIsWeb) {
        _webConfirmation = await FirebaseAuth.instance.signInWithPhoneNumber(phoneNumber);
        if (!mounted) return;
        setState(() { _busy = false; _step = _LoginStep.otp; _code = ''; });
        _startCountdown();
      } else {
        await FirebaseAuth.instance.verifyPhoneNumber(
          phoneNumber: phoneNumber,
          timeout: const Duration(seconds: 60),
          verificationCompleted: (PhoneAuthCredential credential) async {
            try {
              final result = await FirebaseAuth.instance.signInWithCredential(credential);
              await _completeSignIn(result.user);
            } catch (error) { if (mounted) _showAuthError(error); }
          },
          verificationFailed: (FirebaseAuthException error) {
            if (!mounted) return;
            setState(() => _busy = false);
            _showAuthError(error);
          },
          codeSent: (String verificationId, int? resendToken) {
            if (!mounted) return;
            setState(() { _verificationId = verificationId; _busy = false; _step = _LoginStep.otp; _code = ''; });
            _startCountdown();
          },
          codeAutoRetrievalTimeout: (String verificationId) { _verificationId = verificationId; },
        );
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showAuthError(error);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final provider = GoogleAuthProvider()..addScope('email')..addScope('profile');
      final UserCredential result = kIsWeb
          ? await FirebaseAuth.instance.signInWithPopup(provider)
          : await FirebaseAuth.instance.signInWithProvider(provider);
      await _completeSignIn(result.user);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showAuthError(error);
    }
  }

  Future<void> _verify() async {
    if (_code.length != 6 || _busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final UserCredential result;
      if (kIsWeb) {
        final confirmation = _webConfirmation;
        if (confirmation == null) throw StateError('Please request a new verification code.');
        result = await confirmation.confirm(_code);
      } else {
        final verificationId = _verificationId;
        if (verificationId == null) throw StateError('Please request a new verification code.');
        result = await FirebaseAuth.instance.signInWithCredential(
          PhoneAuthProvider.credential(verificationId: verificationId, smsCode: _code),
        );
      }
      await _completeSignIn(result.user);
    } catch (error) {
      if (!mounted) return;
      setState(() => _busy = false);
      _showAuthError(error);
    }
  }

  Future<void> _completeSignIn(User? user) async {
    if (user == null) throw StateError('Firebase did not return a user account.');
    final repository = FirebaseUserRepository();
    await repository.ensureProfile(user);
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
    ref.invalidate(ordersProvider);
    ref.invalidate(favoriteDishesProvider);
    ref.invalidate(favoriteCooksProvider);
    setState(() => _busy = false);
    if (widget.modal) { context.pop(true); } else { context.go(widget.nextRoute ?? (ref.read(sessionProvider).role == AppRole.cook ? '/chef/studio' : '/b/home')); }
  }

  void _showAuthError(Object error) {
    final String message = error is FirebaseAuthException ? (error.message ?? error.code) : error.toString();
    showAppSnack(context, message, icon: Icons.error_outline_rounded);
  }
  void _guest() {
    if (widget.modal) {
      context.pop(false);
    } else {
      context.go('/b/home');
    }
  }

  void _resend() { _sendCode(); }

  @override
  Widget build(BuildContext context) {
    final bool otp = _step == _LoginStep.otp;

    Widget leading;
    if (otp) {
      leading = AppBackButton(
        onPressed: () => setState(() {
          _step = _LoginStep.phone;
          _busy = false;
        }),
      );
    } else if (widget.modal) {
      leading = AppIconButton(
        icon: Icons.close_rounded,
        semanticLabel: context.l10n.semClose,
        onPressed: () => context.pop(false),
      );
    } else {
      leading = const SizedBox(width: 48, height: 48);
    }

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  leading,
                  const Spacer(),
                  const KoulfdarWordmark(fontSize: 22),
                  const Spacer(),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.gutter,
                ),
                child: AnimatedSwitcher(
                  duration: context.motion(const Duration(milliseconds: 260)),
                  child: KeyedSubtree(
                    key: ValueKey<_LoginStep>(_step),
                    child: otp ? _otpStep(context) : _phoneStep(context),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _art(BuildContext context, IconData icon) {
    return Center(
      child: SizedBox(
        width: 112,
        height: 132,
        child: ArchFrame(
          ringWidth: 2.5,
          ringColor: context.saffron,
          child: ColoredBox(
            color: context.orangeTint,
            child: ZelligeBackground(
              color: context.scheme.primary.withValues(alpha: 0.16),
              cell: 30,
              child: Center(
                child: Icon(icon, size: 44, color: context.scheme.primary),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _phoneStep(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 20),
        _art(context, Icons.phone_iphone_rounded),
        const SizedBox(height: 28),
        Text(l10n.authPhoneTitle, style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          l10n.authPhoneBody,
          style: context.text.bodyMedium?.copyWith(color: context.mutedColor),
        ),
        const SizedBox(height: 24),
        PhoneField(
          controller: _phone,
          autofocus: true,
          countryCode: _countryCode,
          maxLength: _phoneLength,
          hint: _phoneHint,
          onCountryChanged: (String code) {
            setState(() {
              _countryCode = code;
              _phone.clear();
              _invalid = false;
            });
          },
          errorText: _invalid ? l10n.authPhoneInvalid : null,
          onChanged: (String _) {
            if (_invalid) {
              setState(() => _invalid = false);
            }
          },
          onSubmitted: (String _) => _sendCode(),
        ),
        const SizedBox(height: 20),
        AppButton(
          label: l10n.authSendCode,
          loading: _busy,
          onPressed: _sendCode,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy ? null : _signInWithGoogle,
          icon: const Icon(Icons.g_mobiledata_rounded, size: 26),
          label: Text(Localizations.localeOf(context).languageCode == 'fr'
              ? 'Continuer avec Google'
              : Localizations.localeOf(context).languageCode == 'ar'
                  ? 'المتابعة باستخدام Google'
                  : 'Continue with Google'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
        const SizedBox(height: 8),
        AppButton(
          label: l10n.authGuest,
          variant: AppButtonVariant.ghost,
          onPressed: _guest,
        ),
        const SizedBox(height: 16),
        Text(
          l10n.authTerms,
          textAlign: TextAlign.center,
          style: context.text.bodySmall?.copyWith(color: context.mutedColor),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _otpStep(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 20),
        _art(context, Icons.sms_rounded),
        const SizedBox(height: 28),
        Text(l10n.authOtpTitle, style: context.text.headlineMedium),
        const SizedBox(height: 8),
        Text(
          l10n.authOtpBody('$_countryCode ${_phone.text}'),
          style: context.text.bodyMedium?.copyWith(color: context.mutedColor),
        ),
        const SizedBox(height: 28),
        OtpField(
          semanticLabel: l10n.authCodeLabel,
          onChanged: (String v) => setState(() => _code = v),
          onCompleted: (String _) => _verify(),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Icon(Icons.info_outline_rounded, size: 16, color: context.mutedColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Enter the SMS code sent to your phone.',
                style: context.text.bodySmall?.copyWith(
                  color: context.mutedColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        AppButton(
          label: l10n.authVerify,
          loading: _busy,
          onPressed: _code.length == 6 ? _verify : null,
        ),
        const SizedBox(height: 12),
        Center(
          child: _seconds > 0
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    l10n.authResendIn(_seconds.toString()),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.mutedColor,
                    ),
                  ),
                )
              : TextButton(onPressed: _resend, child: Text(l10n.authResend)),
        ),
        Center(
          child: TextButton(
            onPressed: () => setState(() {
              _step = _LoginStep.phone;
              _busy = false;
            }),
            child: Text(l10n.authChangeNumber),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
