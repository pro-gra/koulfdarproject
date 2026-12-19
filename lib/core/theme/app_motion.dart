import 'package:flutter/material.dart';

abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration standard = Duration(milliseconds: 250);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 600);

  static const Curve emphasized = Curves.easeOutCubic;
  static const Curve enter = Curves.easeOutQuart;
}
