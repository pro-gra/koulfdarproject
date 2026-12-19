import 'package:flutter_riverpod/flutter_riverpod.dart';

class IdSetController extends Notifier<Set<String>> {
  IdSetController(this._initial);

  final Set<String> _initial;

  @override
  Set<String> build() => <String>{..._initial};

  bool contains(String id) => state.contains(id);

  void toggle(String id) {
    final Set<String> next = <String>{...state};
    if (!next.remove(id)) {
      next.add(id);
    }
    state = next;
  }

  void remove(String id) {
    if (state.contains(id)) {
      state = <String>{...state}..remove(id);
    }
  }
}

final NotifierProvider<IdSetController, Set<String>> favoriteDishesProvider =
    NotifierProvider<IdSetController, Set<String>>(
  () => IdSetController(<String>{'d01', 'd05', 'd12'}),
);

final NotifierProvider<IdSetController, Set<String>> favoriteCooksProvider =
    NotifierProvider<IdSetController, Set<String>>(
  () => IdSetController(<String>{'c01', 'c04'}),
);
