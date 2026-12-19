import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/localized_text.dart';
import '../mock/mock_data.dart';
import '../models/cook.dart';
import '../models/order.dart';
import 'cart_providers.dart';

final NotifierProvider<OrdersController, List<Order>> ordersProvider =
    NotifierProvider<OrdersController, List<Order>>(OrdersController.new);

/// Orders the signed-in person placed as a buyer, newest first.
final Provider<List<Order>> buyerOrdersProvider = Provider<List<Order>>((Ref ref) {
  final List<Order> all = ref.watch(ordersProvider);
  return all.where((Order o) => o.buyerId == kMeBuyerId).toList()
    ..sort((Order a, Order b) => b.createdAt.compareTo(a.createdAt));
});

/// Orders the signed-in person received as a cook, newest first.
final Provider<List<Order>> cookOrdersProvider = Provider<List<Order>>((Ref ref) {
  final List<Order> all = ref.watch(ordersProvider);
  return all.where((Order o) => o.cookId == kMeCookId).toList()
    ..sort((Order a, Order b) => b.createdAt.compareTo(a.createdAt));
});

final ProviderFamily<Order?, String> orderByIdProvider =
    Provider.family<Order?, String>((Ref ref, String id) {
  for (final Order o in ref.watch(ordersProvider)) {
    if (o.id == id) {
      return o;
    }
  }
  return null;
});

class OrdersController extends Notifier<List<Order>> {
  int _seq = 2049;

  @override
  List<Order> build() => buildMockOrders(buildMockDishes(), buildMockCooks());

  /// Turns the cart into a new "requested" order and returns it.
  Order place({
    required Cart cart,
    required Cook cook,
    required String buyerName,
  }) {
    _seq++;
    final DateTime now = DateTime.now();
    final Order order = Order(
      id: 'K-$_seq',
      buyerId: kMeBuyerId,
      buyerName: buyerName,
      cookId: cook.id,
      cookName: cook.name,
      cookAvatar: cook.avatarUrl,
      items: <OrderItem>[
        for (final CartLine l in cart.lines)
          OrderItem(
            dishId: l.dish.id,
            title: l.dish.title,
            price: l.dish.price,
            qty: l.qty,
            photo: l.dish.cover,
          ),
      ],
      fulfillment: cart.fulfillment,
      requestedTime: cart.time ?? now.add(const Duration(hours: 1)),
      status: OrderStatus.requested,
      createdAt: now,
      history: <OrderEvent>[OrderEvent(status: OrderStatus.requested, at: now)],
      addressNote: cart.address,
      note: cart.note,
      deliveryFee: cook.deliveryFee,
    );
    state = <Order>[order, ...state];
    return order;
  }

  void _update(String id, Order Function(Order) change) {
    state = <Order>[
      for (final Order o in state)
        if (o.id == id) change(o) else o,
    ];
  }

  void _moveTo(String id, OrderStatus status) {
    _update(id, (Order o) {
      return o.copyWith(
        status: status,
        history: <OrderEvent>[
          ...o.history,
          OrderEvent(status: status, at: DateTime.now()),
        ],
      );
    });
  }

  /// Buyer cancels while the cook has not answered yet.
  void cancelByBuyer(String id) => _moveTo(id, OrderStatus.cancelledByBuyer);

  /// Cook moves the order along the happy path.
  void advance(String id) {
    final Order? o = state.cast<Order?>().firstWhere(
          (Order? x) => x?.id == id,
          orElse: () => null,
        );
    final OrderStatus? next = o?.status.nextForCook;
    if (next != null) {
      _moveTo(id, next);
    }
  }

  void decline(String id) => _moveTo(id, OrderStatus.declined);

  void rate(String id, int stars) {
    _update(id, (Order o) => o.copyWith(rating: stars.clamp(1, 5).toInt()));
  }
}

/// Name shown on orders the signed-in person receives as a cook.
const LocalizedText kMeCookName = LocalizedText('Me', 'Moi', 'أنا');
