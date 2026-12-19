import '../mock/mock_data.dart';
import '../models/cook.dart';
import '../models/dish.dart';
import '../models/review.dart';

/// Everything a buyer can browse, with fast lookups.
class Catalog {
  Catalog({
    required this.cooks,
    required this.dishes,
    required this.reviews,
  })  : _cooksById = <String, Cook>{for (final Cook c in cooks) c.id: c},
        _dishesById = <String, Dish>{for (final Dish d in dishes) d.id: d};

  final List<Cook> cooks;
  final List<Dish> dishes;
  final List<Review> reviews;
  final Map<String, Cook> _cooksById;
  final Map<String, Dish> _dishesById;

  Cook? cook(String id) => _cooksById[id];
  Dish? dish(String id) => _dishesById[id];

  List<Dish> dishesOf(String cookId) =>
      dishes.where((Dish d) => d.cookId == cookId && d.isActive).toList();

  List<Review> reviewsOf(String cookId) =>
      reviews.where((Review r) => r.cookId == cookId).toList();
}

/// Read side of the marketplace. Replace [MockCatalogRepository] with a
/// Firestore-backed implementation; the UI only depends on this interface.
abstract class CatalogRepository {
  Future<Catalog> load();
}

class MockCatalogRepository implements CatalogRepository {
  const MockCatalogRepository();

  @override
  Future<Catalog> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    return Catalog(
      cooks: buildMockCooks(),
      dishes: buildMockDishes(),
      reviews: buildMockReviews(),
    );
  }
}
