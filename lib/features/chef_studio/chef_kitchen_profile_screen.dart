import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ChefKitchenProfileScreen extends StatefulWidget {
  const ChefKitchenProfileScreen({super.key});
  @override
  State<ChefKitchenProfileScreen> createState() => _ChefKitchenProfileScreenState();
}

class _ChefKitchenProfileScreenState extends State<ChefKitchenProfileScreen> {
  final _kitchen = TextEditingController();
  final _chef = TextEditingController();
  final _bio = TextEditingController();
  final _cuisine = TextEditingController();
  final _city = TextEditingController();
  final _fee = TextEditingController();
  bool _loading = true, _saving = false, _delivery = false;
  String _avatarUrl = '';
  List<String> _kitchenPhotos = const [];

  DocumentReference<Map<String, dynamic>>? get _ref {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null ? null : FirebaseFirestore.instance.collection('cooks').doc(uid);
  }

  String _localized(dynamic value, String fallback) {
    if (value is Map) {
      final locale = Localizations.localeOf(context).languageCode;
      return (value[locale] ?? value['en'] ?? value['fr'] ?? value['ar'] ?? fallback).toString();
    }
    return value?.toString() ?? fallback;
  }

  @override
  void initState() { super.initState(); _load(); }
  @override
  void dispose() {
    _kitchen.dispose(); _chef.dispose(); _bio.dispose();
    _cuisine.dispose(); _city.dispose(); _fee.dispose(); super.dispose();
  }

  Future<void> _load() async {
    try {
      final snapshot = await _ref?.get();
      final data = snapshot?.data() ?? {};
      _kitchen.text = (data['kitchenName'] as String?) ?? _localized(data['name'], '');
      _chef.text = (data['chefName'] as String?) ?? '';
      _bio.text = _localized(data['bio'], '');
      _cuisine.text = (data['cuisine'] as String?) ?? '';
      _city.text = _localized(data['neighborhood'], '');
      _fee.text = ((data['deliveryFee'] as num?) ?? 0).round().toString();
      _delivery = data['offersDelivery'] == true;
      _avatarUrl = data['avatarUrl'] as String? ?? '';
      _kitchenPhotos = (data['kitchenPhotos'] as List? ?? []).whereType<String>().toList();
    } catch (error) {
      if (mounted) _message(error.toString());
    }
    if (mounted) setState(() => _loading = false);
  }

  Map<String, String> _translations(String value) =>
      {'en': value.trim(), 'fr': value.trim(), 'ar': value.trim()};

  void _message(String value) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));

  Future<void> _save() async {
    if (_kitchen.text.trim().length < 2 || _chef.text.trim().length < 2 ||
        _bio.text.trim().length < 10 || _city.text.trim().length < 2) {
      _message('Please complete the kitchen name, chef name, story and city.');
      return;
    }
    final fee = int.tryParse(_fee.text.trim()) ?? 0;
    if (fee < 0 || fee > 500) { _message('Enter a delivery fee between 0 and 500 MAD.'); return; }
    setState(() => _saving = true);
    try {
      await _ref!.update({
        'kitchenName': _kitchen.text.trim(),
        'chefName': _chef.text.trim(),
        'name': _translations(_kitchen.text),
        'bio': _translations(_bio.text),
        'cuisine': _cuisine.text.trim(),
        'neighborhood': _translations(_city.text),
        'offersDelivery': _delivery,
        'deliveryFee': _delivery ? fee : 0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      _message('Kitchen profile updated.');
      Navigator.pop(context);
    } catch (error) {
      if (mounted) _message(error.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kitchen profile')),
    body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(colors: [Color(0xFFE76532), Color(0xFF9C4A2D)],
              begin: Alignment.topLeft, end: Alignment.bottomRight),
          ),
          child: Column(children: [
            CircleAvatar(radius: 42,
              backgroundColor: Colors.white.withValues(alpha: .2),
              backgroundImage: _avatarUrl.isEmpty ? null : NetworkImage(_avatarUrl),
              child: _avatarUrl.isEmpty ? const Icon(Icons.storefront_rounded, color: Colors.white, size: 38) : null),
            const SizedBox(height: 10),
            const Text('Kitchen identity', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5),
            const Text('Your kitchen name and story help neighbors recognize you.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          ]),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16)),
          child: const Row(children: [
            Icon(Icons.info_outline), SizedBox(width: 10),
            Expanded(child: Text('Photo uploads will be enabled after Firebase Storage is activated. Profile details can be edited now.')),
          ]),
        ),
        const SizedBox(height: 20),
        TextField(controller: _kitchen, textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Kitchen / brand name', prefixIcon: Icon(Icons.storefront_outlined))),
        const SizedBox(height: 12),
        TextField(controller: _chef, textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Chef name', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 12),
        TextField(controller: _bio, minLines: 3, maxLines: 5,
          decoration: const InputDecoration(labelText: 'Kitchen story and introduction', alignLabelWithHint: true)),
        const SizedBox(height: 12),
        TextField(controller: _cuisine,
          decoration: const InputDecoration(labelText: 'Specialties / cuisine', prefixIcon: Icon(Icons.restaurant_menu))),
        const SizedBox(height: 12),
        TextField(controller: _city,
          decoration: const InputDecoration(labelText: 'City / neighborhood', prefixIcon: Icon(Icons.location_on_outlined))),
        const SizedBox(height: 20),
        Text('Photos', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Row(children: [
          const Expanded(child: _PhotoPlaceholder(label: 'Chef profile photo')),
          const SizedBox(width: 10),
          const Expanded(child: _PhotoPlaceholder(label: 'Kitchen cover photo')),
        ]),
        const SizedBox(height: 10),
        if (_kitchenPhotos.isNotEmpty) Text(_kitchenPhotos.length.toString() + ' kitchen photo(s) already linked.'),
        const SizedBox(height: 20),
        Text('Delivery', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: _delivery,
          title: const Text('Offer delivery'),
          subtitle: const Text('Let customers know that your kitchen can deliver.'),
          onChanged: (value) => setState(() => _delivery = value)),
        if (_delivery) TextField(controller: _fee, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Delivery fee (MAD)', prefixIcon: Icon(Icons.delivery_dining))),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save_outlined),
          label: const Text('Save kitchen profile')),
      ],
    ),
  );
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    height: 112,
    decoration: BoxDecoration(color: Theme.of(context).colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(15), border: Border.all(color: Theme.of(context).dividerColor)),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const Icon(Icons.add_a_photo_outlined, size: 27), const SizedBox(height: 7),
      Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
      const Text('Storage required', style: TextStyle(fontSize: 10)),
    ]),
  );
}
