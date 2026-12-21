import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'marketplace_tools_screen.dart';

/// Private marketplace back office. Access is enforced by Firebase custom
/// claims and Firestore rules; hiding this route is not the security boundary.
class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  int _tab = 0;
  bool _checking = true;
  bool _isAdmin = false;
  String? _error;

  static const _sections = <String>[
    'Overview', 'Chef applications', 'Chefs', 'Dishes', 'Orders', 'Users', 'Marketplace'
  ];
  static const _icons = <IconData>[
    Icons.dashboard_outlined, Icons.fact_check_outlined,
    Icons.restaurant_outlined, Icons.restaurant_menu_outlined,
    Icons.receipt_long_outlined, Icons.people_outline, Icons.settings_suggest_outlined
  ];

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() { _checking = false; _error = 'Sign in with an administrator account.'; });
        return;
      }
      final token = await user.getIdTokenResult(true);
      if (!mounted) return;
      setState(() {
        _isAdmin = token.claims?['admin'] == true;
        _checking = false;
        if (!_isAdmin) _error = 'This account does not have administrator access.';
      });
    } catch (e) {
      if (mounted) setState(() { _checking = false; _error = e.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Koulfdar Admin')),
        body: Center(child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.lock_outline, size: 48),
            const SizedBox(height: 16),
            Text(_error ?? 'Access denied', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: _checkAccess, icon: const Icon(Icons.refresh), label: const Text('Check access again')),
          ]),
        )),
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= 900;
    final body = _buildSection();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Koulfdar Admin'),
        actions: [
          IconButton(tooltip: 'Refresh permissions', onPressed: _checkAccess, icon: const Icon(Icons.refresh)),
          const SizedBox(width: 8),
        ],
      ),
      body: wide
          ? Row(children: [
              NavigationRail(
                selectedIndex: _tab,
                onDestinationSelected: (v) => setState(() => _tab = v),
                labelType: NavigationRailLabelType.all,
                destinations: List.generate(_sections.length, (i) =>
                  NavigationRailDestination(icon: Icon(_icons[i]), label: Text(_sections[i]))),
              ),
              const VerticalDivider(width: 1),
              Expanded(child: body),
            ])
          : body,
      bottomNavigationBar: wide ? null : NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (v) => setState(() => _tab = v),
        destinations: List.generate(_sections.length, (i) =>
          NavigationDestination(icon: Icon(_icons[i]), label: _sections[i])),
      ),
    );
  }

  Widget _buildSection() {
    switch (_tab) {
      case 0: return _Overview();
      case 1: return const _Applications();
      case 2: return const _CollectionList(collection: 'cooks', title: 'Chefs');
      case 3: return const _Dishes();
      case 4: return const _CollectionList(collection: 'orders', title: 'Orders');
      case 5: return const _CollectionList(collection: 'users', title: 'Users');
      default: return const MarketplaceToolsScreen();
    }
  }
}

class _Overview extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('cookApplications').where('status', isEqualTo: 'pending').snapshots(),
      builder: (context, applications) {
        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text('Marketplace overview', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            const Text('Live operational snapshot from your Koulfdar database.'),
            const SizedBox(height: 20),
            Wrap(spacing: 12, runSpacing: 12, children: [
              _MetricCard(title: 'Pending chef applications', value: applications.data?.docs.length.toString() ?? '—', icon: Icons.pending_actions),
              _CountCard(collection: 'users', title: 'Accounts', icon: Icons.people_outline),
              _CountCard(collection: 'cooks', title: 'Chef profiles', icon: Icons.restaurant),
              _CountCard(collection: 'dishes', title: 'Dishes', icon: Icons.restaurant_menu),
              _CountCard(collection: 'orders', title: 'Orders', icon: Icons.receipt_long),
            ]),
            const SizedBox(height: 24),
            Card(child: ListTile(
              leading: const Icon(Icons.verified_user_outlined),
              title: const Text('Approval is mandatory'),
              subtitle: const Text('Chef applications and dishes remain out of public discovery until an administrator approves them.'),
            )),
          ],
        );
      },
    );
  }
}

class _CountCard extends StatelessWidget {
  const _CountCard({required this.collection, required this.title, required this.icon});
  final String collection, title;
  final IconData icon;
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection(collection).snapshots(),
    builder: (context, snapshot) => _MetricCard(title: title, value: snapshot.data?.docs.length.toString() ?? '—', icon: icon),
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, required this.icon});
  final String title, value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 220,
    child: Card(child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 12),
        Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
        Text(title, style: Theme.of(context).textTheme.bodyMedium),
      ]),
    )),
  );
}

class _Applications extends StatelessWidget {
  const _Applications();
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('cookApplications').snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) return _ErrorState(error: snapshot.error.toString());
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final docs = snapshot.data!.docs;
      if (docs.isEmpty) return const _EmptyState(message: 'No chef applications yet.');
      return ListView(padding: const EdgeInsets.all(18), children: [
        Text('Chef applications', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (final doc in docs)
          Card(child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text((doc.data()['name'] ?? 'Unnamed applicant').toString(), style: Theme.of(context).textTheme.titleMedium)),
                Chip(label: Text((doc.data()['status'] ?? 'unknown').toString())),
              ]),
              Text('UID: ${doc.id}', style: Theme.of(context).textTheme.bodySmall),
              Text('Phone: ${doc.data()['phoneNumber'] ?? 'Not provided'}'),
              Text('Area: ${doc.data()['neighborhood'] ?? 'Not provided'}'),
              Text('Private kitchen address: ${doc.data()['exactAddress'] ?? 'Not provided'}'),
              Text('GPS: ${doc.data()['latitude'] ?? '—'}, ${doc.data()['longitude'] ?? '—'}'),
              Text('Cuisine: ${doc.data()['cuisine'] ?? 'Not provided'}'),
              if ((doc.data()['bio'] ?? '').toString().isNotEmpty) Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(doc.data()['bio'].toString()),
              ),
              const SizedBox(height: 10),
              if (doc.data()['status'] == 'pending') Wrap(spacing: 8, children: [
                FilledButton.icon(
                  onPressed: () => _approve(context, doc.id, doc.data()),
                  icon: const Icon(Icons.check),
                  label: const Text('Approve & publish chef'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _reject(context, doc.reference),
                  icon: const Icon(Icons.close),
                  label: const Text('Reject'),
                ),
              ]),
            ]),
          )),
      ]);
    },
  );

  Future<void> _approve(BuildContext context, String uid, Map<String, dynamic> data) async {
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();
      final now = FieldValue.serverTimestamp();
      batch.set(db.collection('cooks').doc(uid), {
        'userId': uid,
        'name': {'en': data['name'] ?? '', 'fr': data['name'] ?? '', 'ar': data['name'] ?? ''},
        'neighborhood': {'en': data['neighborhood'] ?? '', 'fr': data['neighborhood'] ?? '', 'ar': data['neighborhood'] ?? ''},
        'bio': {'en': data['bio'] ?? '', 'fr': data['bio'] ?? '', 'ar': data['bio'] ?? ''},
        'cuisine': data['cuisine'] ?? '',
        'latitude': data['latitude'],
        'longitude': data['longitude'],
        'avatarUrl': '',
        'isApproved': true,
        'isPublished': true,
        'isPaused': false,
        'isFeatured': false,
        'maxDailyOrders': 20,
        'dailyOrderCount': 0,
        'dailyOrderDate': '',
        'lastOrderId': '',
        'offersDelivery': false,
        'deliveryFee': 0,
        'createdAt': now,
        'updatedAt': now,
      }, SetOptions(merge: true));
      batch.update(db.collection('cookApplications').doc(uid), {'status': 'approved', 'reviewedAt': now, 'reviewedBy': FirebaseAuth.instance.currentUser?.uid});
      batch.set(db.collection('users').doc(uid), {'cookStatus': 'approved', 'updatedAt': now}, SetOptions(merge: true));
      await batch.commit();
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Chef approved. Their kitchen is now published.')));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Approval failed: $e')));
    }
  }

  Future<void> _reject(BuildContext context, DocumentReference<Map<String, dynamic>> ref) async {
    final reason = TextEditingController();
    final accepted = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Reject application'),
      content: TextField(controller: reason, maxLines: 3, decoration: const InputDecoration(labelText: 'Reason for applicant')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Reject')),
      ],
    ));
    if (accepted != true) { reason.dispose(); return; }
    try {
      await ref.update({'status': 'rejected', 'reviewReason': reason.text.trim(), 'reviewedAt': FieldValue.serverTimestamp(), 'reviewedBy': FirebaseAuth.instance.currentUser?.uid});
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application rejected.')));
    } catch (e) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Rejection failed: $e')));
    } finally { reason.dispose(); }
  }
}

class _Dishes extends StatelessWidget {
  const _Dishes();
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('dishes').snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) return _ErrorState(error: snapshot.error.toString());
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      if (snapshot.data!.docs.isEmpty) return const _EmptyState(message: 'No dishes found.');
      return ListView(padding: const EdgeInsets.all(18), children: [
        Text('Dish moderation', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (final doc in snapshot.data!.docs)
          Card(child: ListTile(
            title: Text((doc.data()['title'] is Map ? (doc.data()['title']['en'] ?? 'Untitled') : doc.data()['title'] ?? 'Untitled').toString()),
            subtitle: Text('Chef: ${doc.data()['cookId'] ?? '—'} · Status: ${doc.data()['status'] ?? 'unknown'}'),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                try {
                  await doc.reference.update({'status': value, 'isActive': value == 'available', 'moderatedAt': FieldValue.serverTimestamp(), 'moderatedBy': FirebaseAuth.instance.currentUser?.uid});
                } catch (e) {
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Update failed: $e')));
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'available', child: Text('Approve & publish')),
                PopupMenuItem(value: 'rejected', child: Text('Reject / hide')),
              ],
            ),
          )),
      ]);
    },
  );
}

class _CollectionList extends StatelessWidget {
  const _CollectionList({required this.collection, required this.title});
  final String collection, title;
  @override
  Widget build(BuildContext context) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection(collection).limit(100).snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) return _ErrorState(error: snapshot.error.toString());
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      if (snapshot.data!.docs.isEmpty) return _EmptyState(message: 'No $title yet.');
      return ListView(padding: const EdgeInsets.all(18), children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        for (final doc in snapshot.data!.docs)
          Card(child: ListTile(
            title: Text((doc.data()['name'] ?? doc.data()['displayName'] ?? doc.data()['title'] ?? doc.id).toString()),
            subtitle: Text('ID: ${doc.id}'),
            trailing: collection == 'cooks'
                ? PopupMenuButton<String>(
                    onSelected: (value) async {
                      final updates = <String, dynamic>{'updatedAt': FieldValue.serverTimestamp()};
                      if (value == 'pause') updates['isPaused'] = true;
                      if (value == 'resume') updates['isPaused'] = false;
                      if (value == 'unpublish') updates['isPublished'] = false;
                      if (value == 'publish') updates['isPublished'] = true;
                      try {
                        await doc.reference.update(updates);
                      } catch (e) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Chef update failed: $e')));
                      }
                    },
                    itemBuilder: (_) => [
                      if (doc.data()['isPaused'] == true)
                        const PopupMenuItem(value: 'resume', child: Text('Resume kitchen'))
                      else
                        const PopupMenuItem(value: 'pause', child: Text('Pause kitchen')),
                      if (doc.data()['isPublished'] == true)
                        const PopupMenuItem(value: 'unpublish', child: Text('Unpublish profile'))
                      else
                        const PopupMenuItem(value: 'publish', child: Text('Publish profile')),
                    ],
                  )
                : collection == 'orders'
                    ? PopupMenuButton<String>(
                        onSelected: (value) async {
                          try {
                            await doc.reference.update({
                              'status': value,
                              'updatedAt': FieldValue.serverTimestamp(),
                              'adminUpdatedBy': FirebaseAuth.instance.currentUser?.uid,
                            });
                          } catch (e) {
                            if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Order update failed: $e')));
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'cancelledByAdmin', child: Text('Cancel order')),
                          PopupMenuItem(value: 'completed', child: Text('Mark completed')),
                        ],
                      )
                    : Text((doc.data()['status'] ?? doc.data()['role'] ?? '').toString()),
          )),
      ]);
    },
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(message)));
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.error});
  final String error;
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(error, textAlign: TextAlign.center)));
}
