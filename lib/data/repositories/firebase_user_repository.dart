import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Persists the account profile separately from Firebase Authentication.
/// Client writes are intentionally limited to user-owned profile fields;
/// Firestore security rules must enforce ownership and role restrictions.
class FirebaseUserRepository {
  FirebaseUserRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> ensureProfile(User user) async {
    final ref = _users.doc(user.uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(ref);
      final now = FieldValue.serverTimestamp();
      if (!snapshot.exists) {
        transaction.set(ref, <String, dynamic>{
          'uid': user.uid,
          'phoneNumber': user.phoneNumber,
          'displayName': user.displayName ?? '',
          'photoUrl': user.photoURL,
          'role': 'buyer',
          'cookStatus': 'none',
          'createdAt': now,
          'updatedAt': now,
        });
      } else {
        transaction.set(ref, <String, dynamic>{
          'phoneNumber': user.phoneNumber,
          'updatedAt': now,
        }, SetOptions(merge: true));
      }
    });
  }

  Future<Map<String, dynamic>?> getProfile(String uid) async {
    final snapshot = await _users.doc(uid).get();
    return snapshot.data();
  }

  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in is required.');
    await user.updateDisplayName(name);
    await _users.doc(user.uid).set(<String, dynamic>{
      'displayName': name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();
}
