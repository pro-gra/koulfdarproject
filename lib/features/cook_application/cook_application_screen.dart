import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/session_providers.dart';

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
        const SnackBar(content: Text('Your application was submitted for review.')),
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
        appBar: AppBar(title: const Text('Become a cook')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline_rounded, size: 48),
                const SizedBox(height: 16),
                const Text('Create an account or sign in before applying to become a cook.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.go('/login'),
                  child: const Text('Sign in / Create account'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Become a Koulfdar cook')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const Icon(Icons.soup_kitchen_rounded, size: 54),
              const SizedBox(height: 14),
              Text('Bring your homemade food to your neighborhood',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text('Tell us a little about your kitchen. Our team will review your application before your cook profile and menu become public.',
                  style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Your name'),
                validator: (v) => v == null || v.trim().length < 2 ? 'Enter your name.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _neighborhood,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Neighborhood / city'),
                validator: (v) => v == null || v.trim().length < 2 ? 'Enter your neighborhood.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _cuisine,
                decoration: const InputDecoration(labelText: 'What do you love cooking?'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Tell us what you cook.' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _bio,
                minLines: 3,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'About your cooking',
                  hintText: 'Your recipes, experience and what makes your food special…',
                  alignLabelWithHint: true,
                ),
                validator: (v) => v == null || v.trim().length < 20 ? 'Please write at least 20 characters.' : null,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Submit cook application'),
              ),
              const SizedBox(height: 10),
              Text('You can keep browsing as a buyer while your application is reviewed.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
