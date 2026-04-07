// lib/data/models/charger_model.dart
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ChargerModel {
  final String id;
  final String hostId;
  final String hostName;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double pricePerHour;
  final double rating;
  final int totalReviews;
  final ChargerType type;
  final double powerKw;
  final bool isAvailable;
  final bool isVerified;
  final List<String> amenities;
  final List<AvailabilitySlot> availableSlots;
  final String? imageUrl;

  const ChargerModel({
    required this.id,
    required this.hostId,
    required this.hostName,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.pricePerHour,
    required this.rating,
    this.totalReviews = 0,
    this.type = ChargerType.ac,
    this.powerKw = 7.4,
    this.isAvailable = true,
    this.isVerified = false,
    this.amenities = const [],
    this.availableSlots = const [],
    this.imageUrl,
  });

  LatLng get latLng => LatLng(latitude, longitude);

  factory ChargerModel.fromMap(Map<String, dynamic> map) {
    return ChargerModel(
      id: map['id'] ?? '',
      hostId: map['hostId'] ?? '',
      hostName: map['hostName'] ?? '',
      name: map['name'] ?? '',
      address: map['address'] ?? '',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      pricePerHour: (map['pricePerHour'] as num).toDouble(),
      rating: (map['rating'] as num? ?? 0).toDouble(),
      totalReviews: map['totalReviews'] ?? 0,
      type: ChargerType.values.firstWhere(
        (t) => t.name == (map['type'] ?? 'ac'),
        orElse: () => ChargerType.ac,
      ),
      powerKw: (map['powerKw'] as num? ?? 7.4).toDouble(),
      isAvailable: map['isAvailable'] ?? true,
      isVerified: map['isVerified'] ?? false,
      amenities: List<String>.from(map['amenities'] ?? []),
      imageUrl: map['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'hostId': hostId,
        'hostName': hostName,
        'name': name,
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
        'pricePerHour': pricePerHour,
        'rating': rating,
        'totalReviews': totalReviews,
        'type': type.name,
        'powerKw': powerKw,
        'isAvailable': isAvailable,
        'isVerified': isVerified,
        'amenities': amenities,
        'imageUrl': imageUrl,
      };
}

enum ChargerType { ac, dc, fastDc }

extension ChargerTypeExt on ChargerType {
  String get label {
    switch (this) {
      case ChargerType.ac:
        return 'AC';
      case ChargerType.dc:
        return 'DC';
      case ChargerType.fastDc:
        return 'Fast DC';
    }
  }
}

class AvailabilitySlot {
  final DateTime startTime;
  final DateTime endTime;
  final bool isBooked;

  const AvailabilitySlot({
    required this.startTime,
    required this.endTime,
    this.isBooked = false,
  });
}
