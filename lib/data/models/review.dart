import 'package:flutter/foundation.dart';

@immutable
class Review {
  const Review({
    required this.id,
    required this.cookId,
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
  });

  final String id;
  final String cookId;
  final String author;

  /// 1..5
  final int rating;
  final String comment;
  final DateTime date;
}
