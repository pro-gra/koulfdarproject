import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';
import '../repositories/firebase_user_repository.dart';

final NotifierProvider<SessionController, Session> sessionProvider =
    NotifierProvider<SessionController, Session>(SessionController.new);

class SessionController extends Notifier<Session> {
  @override
  Session build() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Session();
    return Session(signedIn: true, phone: user.phoneNumber ?? user.email ?? '', name: user.displayName ?? '');
  }

  void restoreProfile({
    required User user,
    Map<String, dynamic>? profile,
    Map<String, dynamic>? application,
    Map<String, dynamic>? cookProfile,
  }) {
    final applicationStatus = application?['status'] ?? profile?['cookStatus'] ?? 'none';
    final isPublishedCook = cookProfile?['isApproved'] == true &&
        cookProfile?['isPublished'] == true;
    final cookStatus = applicationStatus == 'approved'
        ? (isPublishedCook ? CookStatus.approved : CookStatus.pending)
        : applicationStatus == 'pending'
            ? CookStatus.pending
            : CookStatus.none;
    final role = profile?['activeRole'] == 'cook' && cookStatus == CookStatus.approved
        ? AppRole.cook
        : AppRole.buyer;
    state = Session(
      signedIn: true,
      phone: user.phoneNumber ?? user.email ?? '',
      name: (profile?['displayName'] as String?) ?? user.displayName ?? '',
      cookStatus: cookStatus,
      role: role,
      cookNeighborhood: (application?['neighborhood'] as String?) ?? '',
    );
  }

  void signIn(String phone) {
    state = state.copyWith(signedIn: true, phone: phone);
  }

  Future<void> refreshCookStatus() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final repository = FirebaseUserRepository();
    final profile = await repository.getProfile(user.uid);
    final application = await repository.getCookApplication(user.uid);
    final cookProfile = await repository.getCookProfile(user.uid);
    restoreProfile(
      user: user,
      profile: profile,
      application: application,
      cookProfile: cookProfile,
    );
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    state = const Session();
  }

  Future<void> submitCookApplication({
    required String name,
    required String neighborhood,
    required String bio,
    required String cuisine,
    required String exactAddress,
    required double latitude,
    required double longitude,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in before applying to become a cook.');
    await FirebaseUserRepository().submitCookApplication(
      user: user,
      name: name,
      neighborhood: neighborhood,
      bio: bio,
      cuisine: cuisine,
      exactAddress: exactAddress,
      latitude: latitude,
      longitude: longitude,
    );
    state = state.copyWith(
      name: name,
      cookNeighborhood: neighborhood,
      cookStatus: CookStatus.pending,
      role: AppRole.buyer,
    );
  }

  Future<void> switchRole(AppRole role) async {
    if (role == AppRole.cook && !state.isCookApproved) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseUserRepository().setActiveRole(role.name);
    }
    state = state.copyWith(role: role);
  }
}

final NotifierProvider<FlagController, bool> onboardingSeenProvider =
    NotifierProvider<FlagController, bool>(FlagController.new);

class FlagController extends Notifier<bool> {
  @override
  bool build() {
    SharedPreferences.getInstance().then((prefs) {
      state = prefs.getBool('koulfdar_onboarding_seen') ?? false;
    });
    return false;
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('koulfdar_onboarding_seen', value);
  }
}
