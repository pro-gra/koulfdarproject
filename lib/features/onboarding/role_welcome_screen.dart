import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/session.dart';
import '../../data/providers/session_providers.dart';

String _copy(BuildContext context, String en, String fr, String ar) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'fr': return fr;
    case 'ar': return ar;
    default: return en;
  }
}

/// First screen for new and guest sessions: choose the way to use Koulfdar.
class RoleWelcomeScreen extends ConsumerWidget {
  const RoleWelcomeScreen({super.key});

  @override
  Future<void> _chooseBuyer(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider);
    if (session.signedIn) await ref.read(sessionProvider.notifier).switchRole(AppRole.buyer);
    if (context.mounted) context.go('/b/home');
  }

  Future<void> _chooseCook(BuildContext context, WidgetRef ref) async {
    final session = ref.read(sessionProvider);
    if (session.signedIn && session.cookStatus == CookStatus.approved) {
      await ref.read(sessionProvider.notifier).switchRole(AppRole.cook);
      if (context.mounted) context.go('/b/home');
      return;
    }
    if (session.signedIn && session.cookStatus == CookStatus.pending) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_copy(context, 'Your cook application is still being reviewed. You can continue browsing while you wait.', 'Votre candidature est toujours en cours d’examen. Vous pouvez continuer à parcourir Koulfdar.', 'الطلب ديالك باقي كيتراجع. تقدر تكمل التصفح حتى يجيك الرد.'))));
      if (context.mounted) context.go('/b/home');
      return;
    }
    if (context.mounted) context.push('/chef/intro');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 30, 22, 28),
              children: [
                const SizedBox(height: 18),
                Icon(Icons.ramen_dining_rounded, size: 48, color: theme.colorScheme.primary),
                const SizedBox(height: 18),
                Text('Koulfdar', textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900, letterSpacing: -1)),
                const SizedBox(height: 10),
                Text(
                  _copy(context, 'What brings you to Koulfdar?', 'Que venez-vous faire sur Koulfdar ?', 'شنو جابك لكولفدار؟'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  _copy(context, 'Choose your experience. You can change how you use the app later.', 'Choisissez votre expérience. Vous pourrez changer de mode plus tard.', 'اختار التجربة ديالك، وتقدر تبدل الاختيار من بعد.'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 30),
                _ChoiceCard(
                  icon: Icons.shopping_bag_outlined,
                  title: _copy(context, 'I’m here to discover food', 'Je veux découvrir des plats', 'بغيت نكتاشف الماكلة'),
                  description: _copy(context, 'Find homemade meals and order from cooks near you.', 'Trouvez des repas faits maison et commandez près de chez vous.', 'قلب على ماكلة الدار وطلب من الطباخة القريبين ليك.'),
                  action: _copy(context, 'Explore Koulfdar', 'Découvrir Koulfdar', 'بدا التصفح'),
                  onTap: () => _chooseBuyer(context, ref),
                ),
                const SizedBox(height: 14),
                _ChoiceCard(
                  icon: Icons.soup_kitchen_outlined,
                  title: _copy(context, 'I cook and want to share', 'Je cuisine et je veux partager', 'كنطيب وبغيت نشارك الماكلة'),
                  description: _copy(context, 'Present your kitchen, publish your dishes after approval and manage orders in your own Cook Studio.', 'Présentez votre cuisine, publiez vos plats après validation et gérez vos commandes dans votre espace.', 'عرف الناس بالمطبخ ديالك، ومن بعد الموافقة نشر الأطباق وسير الطلبات من فضاء الطباخ.'),
                  action: _copy(context, 'Discover the cook experience', 'Découvrir l’espace cuisinier', 'اكتشف فضاء الطباخ'),
                  highlighted: true,
                  onTap: () => _chooseCook(context, ref),
                ),
                const SizedBox(height: 22),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: Text(_copy(context, 'I already have an account · Sign in', 'J’ai déjà un compte · Se connecter', 'عندي حساب · تسجيل الدخول')),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: () => context.go('/onboarding'),
                    child: Text(_copy(context, 'See how Koulfdar works', 'Voir comment fonctionne Koulfdar', 'شوف كيفاش كاتخدم كولفدار')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.icon, required this.title, required this.description, required this.action, required this.onTap, this.highlighted = false});
  final IconData icon;
  final String title, description, action;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: highlighted ? theme.colorScheme.primaryContainer.withValues(alpha: .48) : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: highlighted ? theme.colorScheme.primary.withValues(alpha: .55) : theme.colorScheme.outlineVariant),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, size: 30, color: theme.colorScheme.primary),
            const SizedBox(height: 14),
            Text(title, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            Text(description, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 16),
            Row(children: [
              Text(action, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w800)),
              const SizedBox(width: 7),
              Icon(Icons.arrow_forward_rounded, size: 18, color: theme.colorScheme.primary),
            ]),
          ]),
        ),
      ),
    );
  }
}
