import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_data.dart';
import '../models/dish.dart';
import '../models/earnings.dart';

/// The signed-in cook's own dishes.
final NotifierProvider<StudioDishesController, List<Dish>> studioDishesProvider =
    NotifierProvider<StudioDishesController, List<Dish>>(
  StudioDishesController.new,
);

class StudioDishesController extends Notifier<List<Dish>> {
  int _seq = 10;

  @override
  List<Dish> build() => buildMockStudioDishes();

  Dish? byId(String id) {
    for (final Dish d in state) {
      if (d.id == id) {
        return d;
      }
    }
    return null;
  }

  String newId() {
    _seq++;
    return 'm$_seq';
  }

  void upsert(Dish dish) {
    final int i = state.indexWhere((Dish d) => d.id == dish.id);
    if (i < 0) {
      state = <Dish>[dish, ...state];
    } else {
      state = <Dish>[...state]..[i] = dish;
    }
  }

  void setActive(String id, bool active) {
    state = <Dish>[
      for (final Dish d in state)
        if (d.id == id) d.copyWith(isActive: active) else d,
    ];
  }

  void remove(String id) {
    state = state.where((Dish d) => d.id != id).toList();
  }
}

/// "I'm not cooking today" switch.
final NotifierProvider<FlagControllerPaused, bool> cookPausedProvider =
    NotifierProvider<FlagControllerPaused, bool>(FlagControllerPaused.new);

class FlagControllerPaused extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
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
  (Ref ref) => buildMockEarnings(ref.watch(earningsRangeProvider)),
);
