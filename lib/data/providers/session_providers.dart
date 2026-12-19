import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/session.dart';

final NotifierProvider<SessionController, Session> sessionProvider =
    NotifierProvider<SessionController, Session>(SessionController.new);

class SessionController extends Notifier<Session> {
  @override
  Session build() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Session();
    return Session(
      signedIn: true,
      phone: user.phoneNumber ?? '',
      name: user.displayName ?? '',
    );
  }

  void signIn(String phone) {
    state = state.copyWith(
      signedIn: true,
      phone: phone,
      name: state.name.isEmpty ? 'Salma' : state.name,
    );
  }

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
    state = const Session();
  }

  void submitCookApplication({
    required String name,
    required String neighborhood,
  }) {
    state = state.copyWith(
      name: name.isEmpty ? state.name : name,
      cookNeighborhood: neighborhood,
      cookStatus: CookStatus.pending,
    );
  }

  /// Mock for the admin approving the application.
  void approveCook() {
    state = state.copyWith(cookStatus: CookStatus.approved, role: AppRole.cook);
  }

  void switchRole(AppRole role) {
    if (role == AppRole.cook && !state.isCookApproved) {
      return;
    }
    state = state.copyWith(role: role);
  }
}

final NotifierProvider<FlagController, bool> onboardingSeenProvider =
    NotifierProvider<FlagController, bool>(FlagController.new);

class FlagController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}
