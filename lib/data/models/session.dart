import 'package:flutter/foundation.dart';

enum CookStatus { none, pending, approved }

enum AppRole { buyer, cook }

/// Identity of the person using the app (mock until Firebase is wired in).
@immutable
class Session {
  const Session({
    this.signedIn = false,
    this.phone = '',
    this.name = '',
    this.cookStatus = CookStatus.none,
    this.role = AppRole.buyer,
    this.cookNeighborhood = '',
  });

  final bool signedIn;
  final String phone;
  final String name;
  final CookStatus cookStatus;
  final AppRole role;
  final String cookNeighborhood;

  bool get isCookApproved => cookStatus == CookStatus.approved;

  Session copyWith({
    bool? signedIn,
    String? phone,
    String? name,
    CookStatus? cookStatus,
    AppRole? role,
    String? cookNeighborhood,
  }) {
    return Session(
      signedIn: signedIn ?? this.signedIn,
      phone: phone ?? this.phone,
      name: name ?? this.name,
      cookStatus: cookStatus ?? this.cookStatus,
      role: role ?? this.role,
      cookNeighborhood: cookNeighborhood ?? this.cookNeighborhood,
    );
  }
}
