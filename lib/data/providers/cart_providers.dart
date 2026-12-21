import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/dish.dart';
import '../models/order.dart';

@immutable
class CartLine {
  const CartLine({required this.dish, required this.qty, this.portionKey = 'regular', this.unitPrice});

  final Dish dish;
  final int qty;
  final String portionKey;
  final int? unitPrice;
  int get price => unitPrice ?? dish.price;
  int get total => price * qty;
}

enum CartAddResult { added, differentCook }

@immutable
class Cart {
  const Cart({
    this.cookId,
    this.lines = const <CartLine>[],
    this.fulfillment = Fulfillment.pickup,
    this.time,
    this.note = '',
    this.address = '',
    this.promoCode = '',
    this.discountPercent = 0,
  });

  final String? cookId;
  final List<CartLine> lines;
  final Fulfillment fulfillment;
  final DateTime? time;
  final String note;
  final String address;
  final String promoCode;
  final double discountPercent;

  bool get isEmpty => lines.isEmpty;

  int get itemCount =>
      lines.fold<int>(0, (int sum, CartLine l) => sum + l.qty);

  int get subtotal => lines.fold<int>(0, (int sum, CartLine l) => sum + l.total);
  int get discountAmount => (subtotal * discountPercent / 100).round();

  Cart copyWith({
    String? cookId,
    List<CartLine>? lines,
    Fulfillment? fulfillment,
    DateTime? time,
    String? note,
    String? address,
    String? promoCode,
    double? discountPercent,
  }) {
    return Cart(
      cookId: cookId ?? this.cookId,
      lines: lines ?? this.lines,
      fulfillment: fulfillment ?? this.fulfillment,
      time: time ?? this.time,
      note: note ?? this.note,
      address: address ?? this.address,
      promoCode: promoCode ?? this.promoCode,
      discountPercent: discountPercent ?? this.discountPercent,
    );
  }
}

final NotifierProvider<CartController, Cart> cartProvider =
    NotifierProvider<CartController, Cart>(CartController.new);

class CartController extends Notifier<Cart> {
  @override
  Cart build() => const Cart();

  /// A cart holds dishes from one cook only. Returns
  /// [CartAddResult.differentCook] without changing anything when the dish
  /// belongs to another cook; call [replaceWith] after the user confirms.
  CartAddResult add(Dish dish, int qty, {String portionKey = 'regular', int? unitPrice}) {
    if (state.cookId != null && state.cookId != dish.cookId && !state.isEmpty) {
      return CartAddResult.differentCook;
    }
    final List<CartLine> lines = <CartLine>[...state.lines];
    final int index = lines.indexWhere((CartLine l) => l.dish.id == dish.id && l.portionKey == portionKey);
    if (index >= 0) {
      final int next = (lines[index].qty + qty).clamp(1, 20).toInt();
      lines[index] = CartLine(dish: dish, qty: next, portionKey: portionKey, unitPrice: unitPrice);
    } else {
      lines.add(CartLine(dish: dish, qty: qty.clamp(1, 20).toInt(), portionKey: portionKey, unitPrice: unitPrice));
    }
    state = state.copyWith(cookId: dish.cookId, lines: lines);
    return CartAddResult.added;
  }

  void replaceWith(Dish dish, int qty, {String portionKey = 'regular', int? unitPrice}) {
    state = Cart(
      cookId: dish.cookId,
      lines: <CartLine>[CartLine(dish: dish, qty: qty.clamp(1, 20).toInt(), portionKey: portionKey, unitPrice: unitPrice)],
    );
  }

  void setQty(String dishId, int qty, {String? portionKey}) {
    final List<CartLine> lines = <CartLine>[];
    for (final CartLine l in state.lines) {
      if (l.dish.id == dishId && (portionKey == null || l.portionKey == portionKey)) {
        if (qty > 0) {
          lines.add(CartLine(dish: l.dish, qty: qty.clamp(1, 20).toInt(), portionKey: l.portionKey, unitPrice: l.unitPrice));
        }
      } else {
        lines.add(l);
      }
    }
    state = lines.isEmpty ? const Cart() : state.copyWith(lines: lines);
  }

  void setFulfillment(Fulfillment f) => state = state.copyWith(fulfillment: f);
  void setTime(DateTime t) => state = state.copyWith(time: t);
  void setNote(String v) => state = state.copyWith(note: v);
  void setAddress(String v) => state = state.copyWith(address: v);
  void setPromotion(String code, double percent) => state = state.copyWith(promoCode: code, discountPercent: percent);
  void clear() => state = const Cart();
}
