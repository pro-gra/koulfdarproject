import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class IdSetController extends Notifier<Set<String>> {
  IdSetController(this.collectionName);

  final String collectionName;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  @override
  Set<String> build() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _subscription = FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection(collectionName)
          .snapshots()
          .listen((snapshot) {
        state = snapshot.docs.map((doc) => doc.id).toSet();
      });
    }
    ref.onDispose(() => _subscription?.cancel());
    return <String>{};
  }

  bool contains(String id) => state.contains(id);

  Future<void> toggle(String id) async {
    final next = <String>{...state};
    final shouldAdd = !next.remove(id);
    if (shouldAdd) next.add(id);
    state = next;

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return; // Guest favorites are temporary for this session.
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection(collectionName)
        .doc(id);
    if (shouldAdd) {
      await ref.set({'createdAt': FieldValue.serverTimestamp()});
    } else {
      await ref.delete();
    }
  }

  Future<void> remove(String id) async {
    if (!state.contains(id)) return;
    state = <String>{...state}..remove(id);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection(collectionName)
          .doc(id)
          .delete();
    }
  }
}

final NotifierProvider<IdSetController, Set<String>> favoriteDishesProvider =
    NotifierProvider<IdSetController, Set<String>>(
  () => IdSetController('favorites'),
);

final NotifierProvider<IdSetController, Set<String>> favoriteCooksProvider =
    NotifierProvider<IdSetController, Set<String>>(
  () => IdSetController('favoriteCooks'),
);
