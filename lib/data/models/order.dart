import 'package:flutter/foundation.dart';

import '../../core/utils/localized_text.dart';

enum Fulfillment { pickup, delivery }

enum OrderStatus {
  requested,
  accepted,
  declined,
  preparing,
  ready,
  completed,
  cancelledByBuyer,
  cancelledByCook,
}

extension OrderStatusX on OrderStatus {
  /// Still in progress (not finished, declined or cancelled).
  bool get isActive =>
      this == OrderStatus.requested ||
      this == OrderStatus.accepted ||
      this == OrderStatus.preparing ||
      this == OrderStatus.ready;

  bool get isCancelledOrDeclined =>
      this == OrderStatus.declined ||
      this == OrderStatus.cancelledByBuyer ||
      this == OrderStatus.cancelledByCook;

  /// The happy-path statuses in order.
  static const List<OrderStatus> happyPath = <OrderStatus>[
    OrderStatus.requested,
    OrderStatus.accepted,
    OrderStatus.preparing,
    OrderStatus.ready,
    OrderStatus.completed,
  ];

  /// Next status a cook can move the order to, or null when finished.
  OrderStatus? get nextForCook {
    switch (this) {
      case OrderStatus.requested:
        return OrderStatus.accepted;
      case OrderStatus.accepted:
        return OrderStatus.preparing;
      case OrderStatus.preparing:
        return OrderStatus.ready;
      case OrderStatus.ready:
        return OrderStatus.completed;
      default:
        return null;
    }
  }
}

@immutable
class OrderItem {
  const OrderItem({
    required this.dishId,
    required this.title,
    required this.price,
    required this.qty,
    required this.photo,
    this.portionKey = 'regular',
  });

  final String dishId;
  final LocalizedText title;
  final int price;
  final int qty;
  final String photo;
  final String portionKey;

  int get lineTotal => price * qty;
}

@immutable
class OrderEvent {
  const OrderEvent({required this.status, required this.at});

  final OrderStatus status;
  final DateTime at;
}

@immutable
class Order {
  const Order({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.cookId,
    required this.cookName,
    required this.cookAvatar,
    required this.items,
    required this.fulfillment,
    required this.requestedTime,
    required this.status,
    required this.createdAt,
    required this.history,
    this.addressNote = '',
    this.note = '',
    this.deliveryFee = 0,
    this.rating,
    this.paymentMethod = 'cashOnDelivery',
    this.promoCode = '',
    this.discountAmount = 0,
    this.commissionPercent = 0,
    this.commissionAmount = 0,
  });

  final String id;
  final String buyerId;
  final String buyerName;
  final String cookId;
  final LocalizedText cookName;
  final String cookAvatar;
  final List<OrderItem> items;
  final Fulfillment fulfillment;
  final DateTime requestedTime;
  final OrderStatus status;
  final DateTime createdAt;
  final List<OrderEvent> history;
  final String addressNote;
  final String note;
  final int deliveryFee;

  /// 1..5 once the buyer has rated the order.
  final int? rating;

  /// Koulfdar currently supports cash on delivery only.
  final String paymentMethod;
  final String promoCode;
  final int discountAmount;
  final double commissionPercent;
  final int commissionAmount;

  int get subtotal =>
      items.fold<int>(0, (int sum, OrderItem i) => sum + i.lineTotal);

  int get total =>
      (subtotal + (fulfillment == Fulfillment.delivery ? deliveryFee : 0) - discountAmount).clamp(0, 1<<31).toInt();


  int get chefNet => total - commissionAmount;

  int get itemCount =>
      items.fold<int>(0, (int sum, OrderItem i) => sum + i.qty);

  /// Short code shown to people, e.g. "2041".
  String get code => id.replaceAll(RegExp(r'[^0-9]'), '');

  Order copyWith({
    OrderStatus? status,
    List<OrderEvent>? history,
    int? rating,
  }) {
    return Order(
      id: id,
      buyerId: buyerId,
      buyerName: buyerName,
      cookId: cookId,
      cookName: cookName,
      cookAvatar: cookAvatar,
      items: items,
      fulfillment: fulfillment,
      requestedTime: requestedTime,
      status: status ?? this.status,
      createdAt: createdAt,
      history: history ?? this.history,
      addressNote: addressNote,
      note: note,
      deliveryFee: deliveryFee,
      rating: rating ?? this.rating,
      paymentMethod: paymentMethod,
      promoCode: promoCode,
      discountAmount: discountAmount,
      commissionPercent: commissionPercent,
      commissionAmount: commissionAmount,
    );
  }
}
