import 'package:flutter/foundation.dart';

enum EarningsRange { week, month, year }

@immutable
class EarningsPoint {
  const EarningsPoint({
    required this.date,
    required this.amount,
    required this.orders,
  });

  /// Start of the day / week / month this bar represents.
  final DateTime date;
  final int amount;
  final int orders;
}

@immutable
class EarningsSummary {
  const EarningsSummary({required this.range, required this.points});

  final EarningsRange range;
  final List<EarningsPoint> points;

  int get totalAmount =>
      points.fold<int>(0, (int s, EarningsPoint p) => s + p.amount);

  int get totalOrders =>
      points.fold<int>(0, (int s, EarningsPoint p) => s + p.orders);

  int get averageOrder =>
      totalOrders == 0 ? 0 : (totalAmount / totalOrders).round();

  int get best => points.isEmpty
      ? 0
      : points.map((EarningsPoint p) => p.amount).reduce(
            (int a, int b) => a > b ? a : b,
          );
}
