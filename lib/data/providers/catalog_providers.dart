import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'delivery_address_provider.dart';
import '../repositories/catalog_repository.dart';

final Provider<CatalogRepository> catalogRepositoryProvider =
    Provider<CatalogRepository>((Ref ref) => FirestoreCatalogRepository());

final FutureProvider<Catalog> catalogProvider = FutureProvider<Catalog>(
  (Ref ref) {
    final address = ref.watch(deliveryAddressProvider);
    return ref.watch(catalogRepositoryProvider).load(
      latitude: address.latitude,
      longitude: address.longitude,
      radiusKm: address.radiusKm,
    );
  },
);
