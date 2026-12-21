import 'package:flutter/foundation.dart';

import '../../core/utils/localized_text.dart';

@immutable
class Cook {
  const Cook({
    required this.id,
    required this.slug,
    required this.name,
    required this.neighborhood,
    required this.bio,
    required this.avatarUrl,
    this.kitchenPhotos = const <String>[],
    this.verified = false,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.ordersCompleted = 0,
    this.cookingSince = 2020,
    this.offersDelivery = false,
    this.deliveryFee = 10,
    this.responseMinutes = 15,
    this.distanceKm = 1,
    this.latitude,
    this.longitude,
    this.isPaused = false,
    this.isFeatured = false,
  });

  final String id;

  /// URL-safe handle used in the shareable link.
  final String slug;
  final LocalizedText name;
  final LocalizedText neighborhood;
  final LocalizedText bio;
  final String avatarUrl;
  final List<String> kitchenPhotos;
  final bool verified;
  final double ratingAvg;
  final int ratingCount;
  final int ordersCompleted;
  final int cookingSince;
  final bool offersDelivery;
  final int deliveryFee;
  final int responseMinutes;

  /// Approximate distance from the buyer (never an exact address).
  final double distanceKm;
  final double? latitude;
  final double? longitude;
  final bool isPaused;
  final bool isFeatured;

  int get yearsCooking =>
      (DateTime.now().year - cookingSince).clamp(1, 60).toInt();

  Cook copyWith({
    LocalizedText? name,
    LocalizedText? neighborhood,
    LocalizedText? bio,
    String? avatarUrl,
    List<String>? kitchenPhotos,
    bool? verified,
    bool? offersDelivery,
    bool? isPaused,
    bool? isFeatured,
    double? ratingAvg,
    int? ratingCount,
    int? ordersCompleted,
    double? distanceKm,
  }) {
    return Cook(
      id: id,
      slug: slug,
      name: name ?? this.name,
      neighborhood: neighborhood ?? this.neighborhood,
      bio: bio ?? this.bio,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      kitchenPhotos: kitchenPhotos ?? this.kitchenPhotos,
      verified: verified ?? this.verified,
      ratingAvg: ratingAvg ?? this.ratingAvg,
      ratingCount: ratingCount ?? this.ratingCount,
      ordersCompleted: ordersCompleted ?? this.ordersCompleted,
      cookingSince: cookingSince,
      offersDelivery: offersDelivery ?? this.offersDelivery,
      deliveryFee: deliveryFee,
      responseMinutes: responseMinutes,
      distanceKm: distanceKm ?? this.distanceKm,
      latitude: latitude,
      longitude: longitude,
      isPaused: isPaused ?? this.isPaused,
      isFeatured: isFeatured ?? this.isFeatured,
    );
  }
}
