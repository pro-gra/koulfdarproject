import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

String _chefCopy(BuildContext context, String en, String fr, String ar) {
  switch (Localizations.localeOf(context).languageCode) {
    case 'fr': return fr;
    case 'ar': return ar;
    default: return en;
  }
}

/// A friendly introduction before asking someone to complete a cook application.
class ChefIntroScreen extends StatelessWidget {
  const ChefIntroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final signedIn = FirebaseAuth.instance.currentUser != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(_chefCopy(context, 'Cook with Koulfdar', 'Cuisiner avec Koulfdar', 'الطبخ مع كولفدار')),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
              children: [
                Container(
                  height: 190,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(Icons.soup_kitchen_rounded, size: 88, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 24),
                Text(
                  _chefCopy(context, 'Your kitchen has a place here.', 'Votre cuisine a sa place ici.', 'بلاصتك ومطبخك كاينين هنا.'),
                  style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                Text(
                  _chefCopy(context, 'Turn the food you love making into a neighborhood kitchen. Start with a short introduction. Our team will help keep the marketplace trusted for everyone.', 'Faites de votre passion pour la cuisine une petite adresse de quartier. Commencez par nous présenter votre cuisine. Notre équipe veille à la confiance sur la plateforme.', 'حول الماكلة اللي كتعجبك تطيب لمطبخ معروف فالحومة. غير عرفنا بالمطبخ ديالك، والفريق ديالنا كيراجع الطلب باش تبقى الثقة فالتطبيق.'),
                  style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 24),
                _Step(icon: Icons.edit_note_rounded, title: _chefCopy(context, '1. Tell us about your kitchen', '1. Présentez votre cuisine', '1. عرفنا بالمطبخ ديالك'), body: _chefCopy(context, 'Your name, neighborhood, specialties and a little story about your food.', 'Votre nom, votre quartier, vos spécialités et quelques mots sur votre cuisine.', 'الاسم، الحي، التخصصات وشوية على الماكلة ديالك.')),
                _Step(icon: Icons.verified_user_outlined, title: _chefCopy(context, '2. We review your application', '2. Nous examinons votre demande', '2. كنراجعو الطلب ديالك'), body: _chefCopy(context, 'Your profile stays private while our team reviews it. Nothing is listed publicly yet.', 'Votre profil reste privé pendant la vérification. Rien n’est encore visible publiquement.', 'الملف ديالك كيبقى خاص حتى نراجعوه. ما كاين حتى طبق منشور دابا.')),
                _Step(icon: Icons.storefront_outlined, title: _chefCopy(context, '3. Set up your kitchen', '3. Préparez votre espace', '3. وجد فضاء المطبخ'), body: _chefCopy(context, 'Once approved, open Cook Studio to add dishes, prices, availability and photos.', 'Après validation, ouvrez votre espace pour ajouter plats, prix, disponibilités et photos.', 'من بعد الموافقة، دخل لفضاء الطباخ وزيد الأطباق والثمن والتوفر والتصاور.')),
                _Step(icon: Icons.receipt_long_outlined, title: _chefCopy(context, '4. Manage orders', '4. Gérez les commandes', '4. سير الطلبات'), body: _chefCopy(context, 'Receive orders and manage preparation from your own five-section Cook Studio.', 'Recevez les commandes et gérez la préparation depuis votre espace cuisinier.', 'توصل بالطلبات وسير التحضير من فضاء الطباخ ديالك.')),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => context.go(signedIn ? '/cook/apply' : '/login?next=/cook/apply'),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(_chefCopy(context, 'I’m ready — introduce my kitchen', 'Je me lance — présenter ma cuisine', 'يلا نبدا — عرف بالمطبخ ديالي')),
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 17)),
                ),
                const SizedBox(height: 10),
                Center(child: TextButton(onPressed: () => context.go('/b/home'), child: Text(_chefCopy(context, 'Maybe later', 'Peut-être plus tard', 'من بعد')))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title, body;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: theme.colorScheme.primaryContainer, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: theme.colorScheme.primary)),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(body, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        ])),
      ]),
    );
  }
}
