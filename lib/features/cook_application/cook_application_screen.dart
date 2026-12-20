import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/session_providers.dart';

String _tr(BuildContext context, String en, String fr, String ar) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'fr': return fr;
    case 'ar': return ar;
    default: return en;
  }
}

class CookApplicationScreen extends ConsumerStatefulWidget {
  const CookApplicationScreen({super.key});

  @override
  ConsumerState<CookApplicationScreen> createState() => _CookApplicationScreenState();
}

class _CookApplicationScreenState extends ConsumerState<CookApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _neighborhood = TextEditingController();
  final _bio = TextEditingController();
  final _cuisine = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _neighborhood.dispose();
    _bio.dispose();
    _cuisine.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _busy) return;
    setState(() => _busy = true);
    try {
      await ref.read(sessionProvider.notifier).submitCookApplication(
        name: _name.text,
        neighborhood: _neighborhood.text,
        bio: _bio.text,
        cuisine: _cuisine.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tr(context, 'Thanks! Your kitchen introduction is with our team for review.', 'Merci ! Notre équipe va examiner la présentation de votre cuisine.', 'شكراً! التعريف بالمطبخ ديالك وصل للفريق باش يراجعو.'))),
      );
      context.go('/b/home');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (!session.signedIn) {
      return Scaffold(
        appBar: AppBar(title: Text(_tr(context, 'Tell us about your kitchen', 'Présentez votre cuisine', 'عرفنا بالمطبخ ديالك'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 48),
                const SizedBox(height: 16),
                Text(_tr(context, 'Create an account or sign in before applying to become a cook.', 'Créez un compte ou connectez-vous avant de proposer votre cuisine.', 'صايب حساب أو دخل قبل ما تقدم باش تولي طباخ.'),
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/login'),
                  child: Text(_tr(context, 'Sign in / Create account', 'Connexion / Créer un compte', 'دخول / إنشاء حساب')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_tr(context, 'A little about your kitchen', 'Un peu sur votre cuisine', 'شوية على المطبخ ديالك'))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const Icon(Icons.soup_kitchen_rounded, size: 54),
              const SizedBox(height: 14),
              Text(_tr(context, 'Bring your homemade food to your neighborhood', 'Partagez votre cuisine maison avec votre quartier', 'شارك ماكلة الدار مع الجيران ديالك'),
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(_tr(context, 'Tell us a little about your kitchen. Our team will review your application before your cook profile and menu become public.', 'Présentez-nous votre cuisine. Notre équipe examinera votre candidature avant de publier votre profil et votre menu.', 'عرفنا شوية على المطبخ ديالك. الفريق غادي يراجع الطلب قبل ما ينشر الملف والقائمة ديالك.'),
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: _tr(context, 'Your name', 'Votre nom', 'الاسم ديالك')),
                validator: (v) => v == null || v.trim().length < 2 ? _tr(context, 'Enter your name.', 'Saisissez votre nom.', 'دخل الاسم ديالك.') : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _neighborhood,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: _tr(context, 'Neighborhood / city', 'Quartier / ville', 'الحي / المدينة')),
                validator: (v) => v == null || v.trim().length < 2 ? _tr(context, 'Enter your neighborhood.', 'Saisissez votre quartier.', 'دخل الحي ديالك.') : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cuisine,
                decoration: InputDecoration(labelText: _tr(context, 'What do you love cooking?', 'Qu’aimez-vous cuisiner ?', 'شنو كتعجبك تطيب؟')),
                validator: (v) => v == null || v.trim().isEmpty ? _tr(context, 'Tell us what you cook.', 'Indiquez ce que vous cuisinez.', 'قول لينا شنو كطيب.') : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bio,
                minLines: 3,
                maxLines: 5,
                decoration: InputDecoration(
                  labelText: _tr(context, 'About your cooking', 'À propos de votre cuisine', 'على الماكلة ديالك'),
                  hintText: _tr(context, 'Your recipes, experience and what makes your food special…', 'Vos recettes, votre expérience et ce qui rend votre cuisine unique…', 'الوصفات ديالك والتجربة وشنو كيميز الماكلة ديالك…'),
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.trim().length < 20 ? _tr(context, 'Please write at least 20 characters.', 'Écrivez au moins 20 caractères.', 'كتب على الأقل 20 حرف.') : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(_tr(context, 'Send my introduction', 'Envoyer ma présentation', 'صيفط التعريف ديالي')),
              ),
              const SizedBox(height: 10),
              Text(_tr(context, 'You can keep browsing as a buyer while your application is reviewed.', 'Vous pouvez continuer à utiliser Koulfdar comme acheteur pendant l’examen.', 'تقدر تبقى تتصفح Koulfdar كمشتري حتى يتراجع الطلب ديالك.'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
