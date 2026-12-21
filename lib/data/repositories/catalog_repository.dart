import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/utils/localized_text.dart';
import '../models/cook.dart';
import '../models/dish.dart';
import '../models/review.dart';

class Catalog {
  Catalog({
    required this.cooks,
    required this.dishes,
    required this.reviews,
  })  : _cooksById = <String, Cook>{for (final Cook c in cooks) c.id: c},
        _dishesById = <String, Dish>{for (final Dish d in dishes) d.id: d};

  final List<Cook> cooks;
  final List<Dish> dishes;
  final List<Review> reviews;
  final Map<String, Cook> _cooksById;
  final Map<String, Dish> _dishesById;

  Cook? cook(String id) => _cooksById[id];
  Dish? dish(String id) => _dishesById[id];

  List<Dish> dishesOf(String cookId) =>
      dishes.where((Dish d) => d.cookId == cookId && d.isActive).toList();

  List<Review> reviewsOf(String cookId) =>
      reviews.where((Review r) => r.cookId == cookId).toList();
}

abstract class CatalogRepository {
  Future<Catalog> load({
    double? latitude,
    double? longitude,
    double radiusKm = 50,
  });
}

/// Public marketplace records come only from published Firestore documents.
/// Empty collections intentionally produce an empty marketplace, never demos.
class FirestoreCatalogRepository implements CatalogRepository {
  FirestoreCatalogRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<Catalog> load({
    double? latitude,
    double? longitude,
    double radiusKm = 50,
  }) async {
    final cookQuery = await _firestore
        .collection('cooks')
        .where('isPublished', isEqualTo: true)
        .get();
    final cooks = <Cook>[];
    for (final doc in cookQuery.docs) {
      final cook = _cookFromDoc(doc);
      if (cook.isPaused) continue;
      final distance = _distanceKm(latitude, longitude, cook.latitude, cook.longitude);
      if (latitude != null && longitude != null) {
        if (distance == null || distance > radiusKm) continue;
        cooks.add(cook.copyWith(distanceKm: distance));
      } else {
        cooks.add(cook.copyWith(distanceKm: double.infinity));
      }
    }

    final cookIds = cooks.map((c) => c.id).toSet();
    // Query dishes per published cook. Firestore security rules evaluate
    // every possible result of a collection query; a global status-only query
    // can be rejected when it could include a dish belonging to an unpublished
    // cook, even though we filter those dishes locally afterwards.
    final dishes = <Dish>[];
    for (final cookId in cookIds) {
      final dishQuery = await _firestore
          .collection('dishes')
          .where('cookId', isEqualTo: cookId)
          .where('status', isEqualTo: 'available')
          .get();
      dishes.addAll(dishQuery.docs.map(_dishFromDoc));
    }

    final reviews = <Review>[];
    for (final cookId in cookIds) {
      final reviewQuery = await _firestore
          .collection('reviews')
          .where('cookId', isEqualTo: cookId)
          .where('isPublic', isEqualTo: true)
          .get();
      reviews.addAll(reviewQuery.docs.map(_reviewFromDoc));
    }

    cooks.sort((a,b)=>b.isFeatured.toString().compareTo(a.isFeatured.toString()));
    return Catalog(cooks: cooks, dishes: dishes, reviews: reviews);
  }

  Cook _cookFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final point = data['location'];
    final geo = point is GeoPoint ? point : null;
    return Cook(
      id: doc.id,
      slug: _string(data['slug'], doc.id),
      name: _localized(data['name'], fallback: 'Home cook'),
      neighborhood: _localized(data['neighborhood']),
      bio: _localized(data['bio']),
      avatarUrl: _string(data['avatarUrl']),
      kitchenPhotos: _strings(data['kitchenPhotos']),
      verified: data['verified'] == true,
      ratingAvg: _double(data['ratingAvg']),
      ratingCount: _int(data['ratingCount']),
      ordersCompleted: _int(data['ordersCompleted']),
      cookingSince: _int(data['cookingSince'], 2020),
      offersDelivery: data['offersDelivery'] == true,
      deliveryFee: _int(data['deliveryFee'], 10),
      responseMinutes: _int(data['responseMinutes'], 15),
      latitude: _double(data['latitude'], geo?.latitude),
      longitude: _double(data['longitude'], geo?.longitude),
      isPaused: data['isPaused'] == true,
      isFeatured: data['isFeatured'] == true,
    );
  }

  Dish _dishFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Dish(
      id: doc.id,
      cookId: _string(data['cookId']),
      title: _localized(data['title'], fallback: 'Dish'),
      description: _localized(data['description']),
      ingredients: _localized(data['ingredients']),
      photos: _strings(data['photos']),
      price: _int(data['price']),
      portions: _int(data['portions'], 1),
      category: _enumValue(DishCategory.values, data['category'], DishCategory.ready),
      tags: _enumSet(DietaryTag.values, data['tags']),
      availableToday: data['availableToday'] != false && (data['mode'] != 'weekly' || _intSet(data['days']).contains(DateTime.now().weekday)),
      quantityLeft: _int(data['quantityLeft']),
      prepMinutes: _int(data['prepMinutes'], 45),
      ratingAvg: _double(data['ratingAvg']),
      ratingCount: _int(data['ratingCount']),
      isActive: data['isActive'] != false && data['status'] == 'available',
      isNew: data['isNew'] == true,
      mode: _enumValue(AvailabilityMode.values, data['mode'], AvailabilityMode.daily),
      days: _intSet(data['days']),
      portionPrices: _intMap(data['portionPrices']),
      extras: _mapList(data['extras']),
      combos: _mapList(data['combos']),
      isRamadanSpecial: data['isRamadanSpecial'] == true,
      isBreakfast: data['isBreakfast'] == true,
      familyFriendly: data['familyFriendly'] == true,
    );
  }

  Review _reviewFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final created = data['createdAt'];
    return Review(
      id: doc.id,
      cookId: _string(data['cookId']),
      author: _string(data['authorName'], 'Koulfdar customer'),
      rating: _int(data['rating']).clamp(1, 5),
      comment: _string(data['comment']),
      date: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }
}

Map<String,int> _intMap(dynamic value) => value is Map ? value.map((k,v)=>MapEntry(k.toString(),v is num?v.round():0)) : <String,int>{};
List<Map<String,dynamic>> _mapList(dynamic value) => value is Iterable ? value.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList() : <Map<String,dynamic>>[];

LocalizedText _localized(dynamic value, {String fallback = ''}) {
  if (value is Map) {
    return LocalizedText(
      _string(value['en'], fallback),
      _string(value['fr'], fallback),
      _string(value['ar'], fallback),
    );
  }
  return LocalizedText.same(_string(value, fallback));
}
String _string(dynamic value, [String fallback = '']) =>
    value is String ? value : fallback;
int _int(dynamic value, [int fallback = 0]) =>
    value is num ? value.round() : fallback;
double _double(dynamic value, [double? fallback]) =>
    value is num ? value.toDouble() : (fallback ?? 0);
List<String> _strings(dynamic value) =>
    value is Iterable ? value.whereType<String>().toList() : <String>[];
Set<int> _intSet(dynamic value) => value is Iterable
    ? value.whereType<num>().map((v) => v.toInt()).toSet()
    : <int>{1, 2, 3, 4, 5, 6, 7};
Set<T> _enumSet<T extends Enum>(List<T> values, dynamic raw) {
  if (raw is! Iterable) return <T>{};
  return values.where((value) => raw.contains(value.name)).toSet();
}
T _enumValue<T extends Enum>(List<T> values, dynamic raw, T fallback) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return fallback;
}

double? _distanceKm(double? lat1, double? lon1, double? lat2, double? lon2) {
  if (lat1 == null || lon1 == null || lat2 == null || lon2 == null) return null;
  const earthRadius = 6371.0;
  final dLat = _radians(lat2 - lat1);
  final dLon = _radians(lon2 - lon1);
  final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_radians(lat1)) * math.cos(_radians(lat2)) *
      math.sin(dLon / 2) * math.sin(dLon / 2);
  return earthRadius * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}
double _radians(double degrees) => degrees * math.pi / 180;
