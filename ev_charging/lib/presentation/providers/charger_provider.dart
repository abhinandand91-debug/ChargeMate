// lib/presentation/providers/charger_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/charger_model.dart';
import '../../data/repositories/charger_repository.dart';
import '../../core/constants/app_constants.dart';

final chargerRepositoryProvider =
    Provider<ChargerRepository>((ref) => ChargerRepository());

final nearbyChargersProvider =
    FutureProvider.family<List<ChargerModel>, LatLngArgs>(
  (ref, args) async {
    final repo = ref.watch(chargerRepositoryProvider);
    return repo.getNearbyChargers(lat: args.lat, lng: args.lng);
  },
);

// Default to Pune center
final chargersProvider = FutureProvider<List<ChargerModel>>((ref) async {
  final repo = ref.watch(chargerRepositoryProvider);
  return repo.getNearbyChargers(
    lat: AppConstants.defaultLat,
    lng: AppConstants.defaultLng,
  );
});

class LatLngArgs {
  final double lat;
  final double lng;
  const LatLngArgs(this.lat, this.lng);
}


// lib/presentation/providers/booking_provider.dart
