import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/localized_text.dart';
import '../models/dish.dart';
import '../models/earnings.dart';

final NotifierProvider<StudioDishesController, List<Dish>> studioDishesProvider =
    NotifierProvider<StudioDishesController, List<Dish>>(StudioDishesController.new);

class StudioDishesController extends Notifier<List<Dish>> {
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;
  CollectionReference<Map<String, dynamic>> get _dishes =>
      FirebaseFirestore.instance.collection('dishes');

  @override
  List<Dish> build() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _subscription = _dishes.where('cookId', isEqualTo: uid).snapshots().listen((snapshot) {
        state = snapshot.docs.map(_fromDoc).toList();
      });
    }
    ref.onDispose(() => _subscription?.cancel());
    return <Dish>[];
  }

  Dish? byId(String id) {
    for (final dish in state) {
      if (dish.id == id) return dish;
    }
    return null;
  }

  String newId() => _dishes.doc().id;

  Future<void> upsert(Dish dish) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in is required to manage dishes.');
    if (dish.cookId != uid) throw StateError('You can only manage your own dishes.');
    final document = _dishes.doc(dish.id);
    final data = _toMap(dish);
    // Do not read a newly generated document ID: Firestore rules correctly
    // deny reads of documents that do not exist. The live provider already
    // tells us whether this dish belongs to this chef.
    final existingDish = byId(dish.id);
    if (existingDish == null) {
      data['status'] = 'pending';
      data['isActive'] = false;
      data['createdAt'] = FieldValue.serverTimestamp();
      await document.set(data);
      return;
    }
    data['status'] = existingDish.moderationStatus;
    data['isActive'] = existingDish.moderationStatus == 'available' &&
        dish.isActive;
    await document.update(data);
  }

  Future<void> setActive(String id, bool active) async {
    final ref = _dishes.doc(id);
    final current = await ref.get();
    if (current.data()?['status'] != 'available' && current.data()?['status'] != 'paused') {
      throw StateError('This dish is waiting for administrator approval.');
    }
    await ref.update({
      'isActive': active,
      'status': active ? 'available' : 'paused',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> remove(String id) async {
    await _dishes.doc(id).delete();
  }

  Map<String, dynamic> _toMap(Dish dish) => {
    'cookId': dish.cookId,
    'title': _localizedMap(dish.title),
    'description': _localizedMap(dish.description),
    'ingredients': _localizedMap(dish.ingredients),
    'photos': dish.photos,
    'price': dish.price,
    'portions': dish.portions,
    'category': dish.category.name,
    'tags': dish.tags.map((tag) => tag.name).toList(),
    'availableToday': dish.availableToday,
    'quantityLeft': dish.quantityLeft,
    'prepMinutes': dish.prepMinutes,
    'ratingAvg': dish.ratingAvg,
    'ratingCount': dish.ratingCount,
    'isActive': dish.isActive,
    'isNew': dish.isNew,
    'mode': dish.mode.name,
    'days': dish.days.toList(),
    'portionPrices': dish.portionPrices,
    'extras': dish.extras,
    'combos': dish.combos,
    'isRamadanSpecial': dish.isRamadanSpecial,
    'isBreakfast': dish.isBreakfast,
    'familyFriendly': dish.familyFriendly,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Dish _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return Dish(
      id: doc.id,
      cookId: data['cookId'] as String? ?? '',
      title: _localized(data['title']),
      description: _localized(data['description']),
      ingredients: _localized(data['ingredients']),
      photos: (data['photos'] as List? ?? []).whereType<String>().toList(),
      price: (data['price'] as num?)?.round() ?? 0,
      portions: (data['portions'] as num?)?.round() ?? 1,
      category: _enumValue(DishCategory.values, data['category'], DishCategory.ready),
      tags: _enumSet(DietaryTag.values, data['tags']),
      availableToday: data['availableToday'] != false && (data['mode'] != 'weekly' || (data['days'] as List? ?? []).whereType<num>().map((v)=>v.toInt()).contains(DateTime.now().weekday)),
      quantityLeft: (data['quantityLeft'] as num?)?.round() ?? 0,
      prepMinutes: (data['prepMinutes'] as num?)?.round() ?? 45,
      ratingAvg: (data['ratingAvg'] as num?)?.toDouble() ?? 0,
      ratingCount: (data['ratingCount'] as num?)?.round() ?? 0,
      isActive: data['isActive'] == true && data['status'] == 'available',
      moderationStatus: data['status'] as String? ?? 'pending',
      isNew: data['isNew'] == true,
      mode: _enumValue(AvailabilityMode.values, data['mode'], AvailabilityMode.daily),
      days: (data['days'] as List? ?? []).whereType<num>().map((v) => v.toInt()).toSet(),
      portionPrices: _intMap(data['portionPrices']),
      extras: _mapList(data['extras']),
      combos: _mapList(data['combos']),
      isRamadanSpecial: data['isRamadanSpecial'] == true,
      isBreakfast: data['isBreakfast'] == true,
      familyFriendly: data['familyFriendly'] == true,
    );
  }
}

Map<String, int> _intMap(dynamic value) => value is Map ? value.map((k,v)=>MapEntry(k.toString(),v is num?v.round():0)) : <String,int>{};
List<Map<String,dynamic>> _mapList(dynamic value) => value is Iterable ? value.whereType<Map>().map((e)=>Map<String,dynamic>.from(e)).toList() : <Map<String,dynamic>>[];

Map<String, String> _localizedMap(LocalizedText value) => {
  'en': value.en, 'fr': value.fr, 'ar': value.ar,
};
LocalizedText _localized(dynamic value) {
  if (value is Map) {
    return LocalizedText(
      value['en'] as String? ?? '',
      value['fr'] as String? ?? '',
      value['ar'] as String? ?? '',
    );
  }
  return LocalizedText.same(value as String? ?? '');
}
T _enumValue<T extends Enum>(List<T> values, dynamic raw, T fallback) {
  for (final value in values) {
    if (value.name == raw) return value;
  }
  return fallback;
}
Set<T> _enumSet<T extends Enum>(List<T> values, dynamic raw) {
  if (raw is! Iterable) return <T>{};
  return values.where((value) => raw.contains(value.name)).toSet();
}

final NotifierProvider<FlagControllerPaused, bool> cookPausedProvider =
    NotifierProvider<FlagControllerPaused, bool>(FlagControllerPaused.new);

class FlagControllerPaused extends Notifier<bool> {
  @override
  bool build() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      FirebaseFirestore.instance.collection('cooks').doc(uid).get().then((doc) {
        if (doc.exists) state = doc.data()?['isPaused'] == true;
      });
    }
    return false;
  }

  Future<void> set(bool value) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw StateError('Sign in is required.');
    await FirebaseFirestore.instance.collection('cooks').doc(uid).update({
      'isPaused': value,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    state = value;
  }
}

final NotifierProvider<EarningsRangeController, EarningsRange>
    earningsRangeProvider =
    NotifierProvider<EarningsRangeController, EarningsRange>(
  EarningsRangeController.new,
);

class EarningsRangeController extends Notifier<EarningsRange> {
  @override
  EarningsRange build() => EarningsRange.week;
  void set(EarningsRange range) => state = range;
}

final Provider<EarningsSummary> earningsProvider = Provider<EarningsSummary>(
  (Ref ref) => EarningsSummary(
    range: ref.watch(earningsRangeProvider),
    points: const <EarningsPoint>[],
  ),
);
