// lib/data/repositories/charger_repository.dart
//
// MVP: Mock-only. No Firebase / Firestore imports at all.
// To add Firestore later see README § Firebase Integration.
//
import 'package:logger/logger.dart';
import '../models/charger_model.dart';
import '../services/mock_data_service.dart';

class ChargerRepository {
  final _logger = Logger();

  Future<List<ChargerModel>> getNearbyChargers({
    required double lat,
    required double lng,
    double radiusKm = 10,
  }) async {
    _logger.i('Fetching nearby chargers (mock)');
    await Future.delayed(const Duration(milliseconds: 800));
    return MockDataService.chargers;
  }

  Future<ChargerModel?> getChargerById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return MockDataService.chargers.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCharger(ChargerModel charger) async {
    await Future.delayed(const Duration(milliseconds: 500));
    MockDataService.chargers.add(charger);
    _logger.i('Charger added: ${charger.name}');
  }
}
