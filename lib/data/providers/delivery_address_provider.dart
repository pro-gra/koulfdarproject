import 'package:flutter_riverpod/flutter_riverpod.dart';

class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.details,
    this.isCurrentLocation = false,
  });

  final String id;
  final String label;
  final String details;
  final bool isCurrentLocation;
}

class DeliveryAddressState {
  const DeliveryAddressState({
    required this.addresses,
    required this.selectedId,
    this.radiusKm = 5,
  });

  final List<DeliveryAddress> addresses;
  final String selectedId;
  final double radiusKm;

  DeliveryAddress get selected =>
      addresses.firstWhere((address) => address.id == selectedId,
          orElse: () => addresses.first);

  DeliveryAddressState copyWith({
    List<DeliveryAddress>? addresses,
    String? selectedId,
    double? radiusKm,
  }) => DeliveryAddressState(
    addresses: addresses ?? this.addresses,
    selectedId: selectedId ?? this.selectedId,
    radiusKm: radiusKm ?? this.radiusKm,
  );
}

final NotifierProvider<DeliveryAddressController, DeliveryAddressState>
    deliveryAddressProvider =
    NotifierProvider<DeliveryAddressController, DeliveryAddressState>(
  DeliveryAddressController.new,
);

class DeliveryAddressController extends Notifier<DeliveryAddressState> {
  @override
  DeliveryAddressState build() => const DeliveryAddressState(
    addresses: <DeliveryAddress>[
      DeliveryAddress(
        id: 'current',
        label: 'Current location',
        details: 'Location not connected yet — choose or enter an address',
        isCurrentLocation: true,
      ),
      DeliveryAddress(
        id: 'home',
        label: 'Home',
        details: 'Maarif, Casablanca',
      ),
    ],
    selectedId: 'home',
    radiusKm: 5,
  );

  void select(String id) {
    if (state.addresses.any((address) => address.id == id)) {
      state = state.copyWith(selectedId: id);
    }
  }

  void setRadius(double value) {
    state = state.copyWith(radiusKm: value.clamp(1, 10).toDouble());
  }

  void add({required String label, required String details}) {
    final id = 'address_${DateTime.now().microsecondsSinceEpoch}';
    final address = DeliveryAddress(id: id, label: label, details: details);
    state = state.copyWith(
      addresses: <DeliveryAddress>[...state.addresses, address],
      selectedId: id,
    );
  }
}
