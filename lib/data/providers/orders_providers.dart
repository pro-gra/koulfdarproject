import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/localized_text.dart';
import '../models/order.dart';
import '../models/cook.dart';
import '../repositories/firestore_order_repository.dart';
import 'cart_providers.dart';

final NotifierProvider<OrdersController, List<Order>> ordersProvider =
    NotifierProvider<OrdersController, List<Order>>(OrdersController.new);

final Provider<List<Order>> buyerOrdersProvider = Provider<List<Order>>((Ref ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final orders = ref.watch(ordersProvider)
      .where((order) => uid != null && order.buyerId == uid)
      .toList();
  orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return orders;
});

final Provider<List<Order>> cookOrdersProvider = Provider<List<Order>>((Ref ref) {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  final orders = ref.watch(ordersProvider)
      .where((order) => uid != null && order.cookId == uid)
      .toList();
  orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return orders;
});

final ProviderFamily<Order?, String> orderByIdProvider =
    Provider.family<Order?, String>((Ref ref, String id) {
  for (final order in ref.watch(ordersProvider)) {
    if (order.id == id) return order;
  }
  return null;
});

class OrdersController extends Notifier<List<Order>> {
  final FirestoreOrderRepository _repository = FirestoreOrderRepository();
  List<Order> _buyerOrders = [];
  List<Order> _cookOrders = [];
  StreamSubscription<List<Order>>? _buyerSubscription;
  StreamSubscription<List<Order>>? _cookSubscription;

  @override
  List<Order> build() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      _buyerSubscription = _repository.watchBuyer(uid).listen((orders) {
        _buyerOrders = orders;
        _publish();
      });
      _cookSubscription = _repository.watchCook(uid).listen((orders) {
        _cookOrders = orders;
        _publish();
      });
    }
    ref.onDispose(() {
      _buyerSubscription?.cancel();
      _cookSubscription?.cancel();
    });
    return const <Order>[];
  }

  void _publish() {
    final merged = <String, Order>{};
    for (final order in [..._buyerOrders, ..._cookOrders]) {
      merged[order.id] = order;
    }
    state = merged.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<Order> place({
    required Cart cart,
    required Cook cook,
    required String buyerName,
  }) {
    return _repository.place(cart: cart, cook: cook, buyerName: buyerName);
  }

  Future<void> cancelByBuyer(String id) =>
      _repository.setStatus(id, OrderStatus.cancelledByBuyer);

  Future<void> advance(String id) async {
    Order? order;
    for (final item in state) { if (item.id == id) { order = item; break; } }
    final next = order?.status.nextForCook;
    if (next != null) await _repository.setStatus(id, next);
  }

  Future<void> decline(String id) =>
      _repository.setStatus(id, OrderStatus.declined);

  Future<void> rate(String id, int stars, {String comment = ''}) =>
      _repository.rate(id, stars, comment: comment);
}

const LocalizedText kMeCookName = LocalizedText('Me', 'Moi', 'أنا');
