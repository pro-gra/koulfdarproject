import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/catalog_repository.dart';

final Provider<CatalogRepository> catalogRepositoryProvider =
    Provider<CatalogRepository>((Ref ref) => const MockCatalogRepository());

/// Loads once per session. `ref.invalidate(catalogProvider)` retries.
final FutureProvider<Catalog> catalogProvider = FutureProvider<Catalog>(
  (Ref ref) => ref.watch(catalogRepositoryProvider).load(),
);
