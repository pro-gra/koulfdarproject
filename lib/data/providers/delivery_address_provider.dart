import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

class DeliveryAddress {
  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.details,
    this.isCurrentLocation = false,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String label;
  final String details;
  final bool isCurrentLocation;
  final double? latitude;
  final double? longitude;

  Map<String, dynamic> toMap() => <String, dynamic>{
    'label': label,
    'details': details,
    'isCurrentLocation': isCurrentLocation,
    if (latitude != null && longitude != null)
      'location': GeoPoint(latitude!, longitude!),
    'updatedAt': FieldValue.serverTimestamp(),
  };

  factory DeliveryAddress.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final point = data['location'];
    final geo = point is GeoPoint ? point : null;
    return DeliveryAddress(
      id: doc.id,
      label: data['label'] is String ? data['label'] as String : 'Saved address',
      details: data['details'] is String ? data['details'] as String : '',
      isCurrentLocation: data['isCurrentLocation'] == true,
      latitude: geo?.latitude,
      longitude: geo?.longitude,
    );
  }
}

class DeliveryAddressState {
  const DeliveryAddressState({
    this.addresses = const <DeliveryAddress>[
      DeliveryAddress(
        id: 'unset',
        label: 'Choose your location',
        details: 'Set your current location or add a delivery address.',
      ),
    ],
    this.selectedId = 'unset',
    this.radiusKm = 5,
    this.loading = false,
  });

  final List<DeliveryAddress> addresses;
  final String selectedId;
  final double radiusKm;
  final bool loading;

  DeliveryAddress get selected => addresses.firstWhere(
    (address) => address.id == selectedId,
    orElse: () => addresses.first,
  );

  double? get latitude => selected.latitude;
  double? get longitude => selected.longitude;

  DeliveryAddressState copyWith({
    List<DeliveryAddress>? addresses,
    String? selectedId,
    double? radiusKm,
    bool? loading,
  }) => DeliveryAddressState(
    addresses: addresses ?? this.addresses,
    selectedId: selectedId ?? this.selectedId,
    radiusKm: radiusKm ?? this.radiusKm,
    loading: loading ?? this.loading,
  );
}

final NotifierProvider<DeliveryAddressController, DeliveryAddressState>
    deliveryAddressProvider =
    NotifierProvider<DeliveryAddressController, DeliveryAddressState>(
  DeliveryAddressController.new,
);

class DeliveryAddressController extends Notifier<DeliveryAddressState> {
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  DeliveryAddressState build() => const DeliveryAddressState();

  Future<void> loadSaved() async {
    final user = _user;
    if (user == null) return;
    state = state.copyWith(loading: true);
    try {
      final results = await Future.wait([
        _db.collection('users').doc(user.uid).collection('addresses').get(),
        _db.collection('users').doc(user.uid).get(),
      ]);
      final addressDocs = results[0] as QuerySnapshot<Map<String, dynamic>>;
      final profileDoc = results[1] as DocumentSnapshot<Map<String, dynamic>>;
      final addresses = addressDocs.docs.map(DeliveryAddress.fromDoc).toList();
      final profile = profileDoc.data() ?? <String, dynamic>{};
      final savedRadius = profile['radiusKm'];
      final radius = savedRadius is num ? savedRadius.toDouble().clamp(1, 50).toDouble() : 5.0;
      final selectedId = profile['defaultAddress'] is String
          ? profile['defaultAddress'] as String
          : (addresses.isNotEmpty ? addresses.first.id : 'unset');
      state = DeliveryAddressState(
        addresses: addresses.isEmpty ? const DeliveryAddressState().addresses : addresses,
        selectedId: addresses.any((a) => a.id == selectedId)
            ? selectedId
            : (addresses.isNotEmpty ? addresses.first.id : 'unset'),
        radiusKm: radius,
      );
    } catch (_) {
      // Keep the guest/default address state if profile data is unavailable.
    } finally {
      state = state.copyWith(loading: false);
    }
  }

  Future<void> select(String id) async {
    if (!state.addresses.any((address) => address.id == id)) return;
    state = state.copyWith(selectedId: id);
    final user = _user;
    if (user != null) {
      await _db.collection('users').doc(user.uid).set(
        <String, dynamic>{
          'defaultAddress': id,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
  }

  Future<void> setRadius(double value) async {
    final radius = value.clamp(1, 50).toDouble();
    state = state.copyWith(radiusKm: radius);
    final user = _user;
    if (user != null) {
      await _db.collection('users').doc(user.uid).set(
        <String, dynamic>{
          'radiusKm': radius,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
  }

  Future<void> add({required String label, required String details}) async {
    final user = _user;
    final id = user == null
        ? 'guest_${DateTime.now().microsecondsSinceEpoch}'
        : _db.collection('users').doc(user.uid).collection('addresses').doc().id;
    final address = DeliveryAddress(id: id, label: label, details: details);
    state = state.copyWith(
      addresses: <DeliveryAddress>[
        ...state.addresses.where((a) => a.id != 'unset'),
        address,
      ],
      selectedId: id,
    );
    if (user != null) {
      await _db.collection('users').doc(user.uid).collection('addresses').doc(id).set(address.toMap());
      await _db.collection('users').doc(user.uid).set(
        <String, dynamic>{
          'defaultAddress': id,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
  }

  Future<void> useCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) throw StateError('Enable location services and try again.');
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw StateError('Location permission was not granted.');
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    final user = _user;
    final id = 'current_location';
    final address = DeliveryAddress(
      id: id,
      label: 'Current location',
      details: 'Your device location',
      isCurrentLocation: true,
      latitude: position.latitude,
      longitude: position.longitude,
    );
    state = state.copyWith(
      addresses: <DeliveryAddress>[
        ...state.addresses.where((a) => a.id != 'unset' && a.id != id),
        address,
      ],
      selectedId: id,
    );
    if (user != null) {
      await _db.collection('users').doc(user.uid).collection('addresses').doc(id).set(address.toMap());
      await _db.collection('users').doc(user.uid).set(
        <String, dynamic>{
          'defaultAddress': id,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    }
  }
}
