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
          'activeRole': 'buyer',
          'cookStatus': 'none',
          'createdAt': now,
          'updatedAt': now,
        });
      } else {
        final updates = <String, dynamic>{'updatedAt': now};
        if (user.phoneNumber != null) updates['phoneNumber'] = user.phoneNumber;
        if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
          updates['displayName'] = user.displayName;
        }
        if (user.photoURL != null) updates['photoUrl'] = user.photoURL;
        transaction.set(ref, updates, SetOptions(merge: true));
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

  Future<Map<String, dynamic>?> getCookProfile(String uid) async {
    final snapshot = await _firestore.collection('cooks').doc(uid).get();
    return snapshot.data();
  }

  Future<Map<String, dynamic>?> getCookApplication(String uid) async {
    final snapshot = await _firestore.collection('cookApplications').doc(uid).get();
    return snapshot.data();
  }

  Future<void> submitCookApplication({
    required User user,
    required String name,
    required String neighborhood,
    required String bio,
    required String cuisine,
    required String exactAddress,
    required double latitude,
    required double longitude,
  }) async {
    final ref = _firestore.collection('cookApplications').doc(user.uid);
    final existing = await ref.get();
    final applicationData = <String, dynamic>{
      'userId': user.uid,
      'phoneNumber': user.phoneNumber,
      'name': name.trim(),
      'neighborhood': neighborhood.trim(),
      'bio': bio.trim(),
      'cuisine': cuisine.trim(),
      'exactAddress': exactAddress.trim(),
      'latitude': latitude,
      'longitude': longitude,
      'status': 'pending',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (existing.exists) {
      final status = existing.data()?['status'];
      if (status == 'approved') {
        throw StateError('Your kitchen is already approved. Open Chef Studio instead of applying again.');
      }
      if (status == 'pending') {
        throw StateError('Your kitchen application is already under review. Please wait for the administrator decision.');
      }
      if (status != 'rejected') {
        throw StateError('An existing kitchen application was found. Please contact support.');
      }
      await ref.update(applicationData);
    } else {
      applicationData['createdAt'] = FieldValue.serverTimestamp();
      await ref.set(applicationData);
    }
    await _users.doc(user.uid).set(<String, dynamic>{
      'displayName': name.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> setActiveRole(String role) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('Sign in is required.');
    if (role == 'cook') {
      final application = await getCookApplication(user.uid);
      final cook = await getCookProfile(user.uid);
      if (application?['status'] != 'approved' ||
          cook?['isApproved'] != true ||
          cook?['isPublished'] != true) {
        throw StateError('Your cook profile is still being reviewed or published.');
      }
    }
    await _users.doc(user.uid).set(<String, dynamic>{
      'activeRole': role,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> signOut() => _auth.signOut();
}
