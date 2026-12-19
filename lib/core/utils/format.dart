import 'package:flutter/widgets.dart';

import '../localization/l10n_ext.dart';

/// "45 MAD" / "45 د.م." with western digits in every language.
String formatPrice(BuildContext context, int amount) =>
    context.l10n.priceMad(amount.toString());

String _two(int n) => n.toString().padLeft(2, '0');

/// 24h clock, western digits: 18:30
String formatClock(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Today, 18:30" / "Tomorrow, 13:00" / "21/12, 19:00"
String formatSlot(BuildContext context, DateTime t, {DateTime? now}) {
  final DateTime ref = now ?? DateTime.now();
  final String time = formatClock(t);
  if (_sameDay(t, ref)) {
    return '${context.l10n.dayToday}, $time';
  }
  if (_sameDay(t, ref.add(const Duration(days: 1)))) {
    return '${context.l10n.dayTomorrow}, $time';
  }
  return '${_two(t.day)}/${_two(t.month)}, $time';
}

/// "21/12" short date.
String formatShortDate(DateTime t) => '${_two(t.day)}/${_two(t.month)}';

String formatRating(double rating) => rating.toStringAsFixed(1);

String formatDistance(BuildContext context, double km) =>
    context.l10n.kmAway(km.toStringAsFixed(1));
