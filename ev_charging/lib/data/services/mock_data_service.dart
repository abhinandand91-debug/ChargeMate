// lib/data/services/mock_data_service.dart
import '../models/charger_model.dart';
import '../models/booking_model.dart';
import '../models/user_model.dart';

class MockDataService {
  static final currentUser = UserModel(
    id: 'user_001',
    name: 'Arjun Sharma',
    phone: '+91 98765 43210',
    role: UserRole.user,
    isVerified: true,
  );

  static final hostUser = UserModel(
    id: 'host_001',
    name: 'Priya Mehta',
    phone: '+91 87654 32109',
    role: UserRole.host,
    isVerified: true,
    totalEarnings: 4820.0,
  );

  static final List<ChargerModel> chargers = [
    ChargerModel(
      id: 'c001',
      hostId: 'host_001',
      hostName: 'Priya Mehta',
      name: 'Priya\'s Home Charger',
      address: 'Koregaon Park, Pune - 411001',
      latitude: 18.5362,
      longitude: 73.8938,
      pricePerHour: 80.0,
      rating: 4.8,
      totalReviews: 34,
      type: ChargerType.ac,
      powerKw: 7.4,
      isAvailable: true,
      isVerified: true,
      amenities: ['Parking', 'WiFi', 'Covered'],
    ),
    ChargerModel(
      id: 'c002',
      hostId: 'host_002',
      hostName: 'Rahul Patil',
      name: 'Rahul\'s Fast Charger',
      address: 'Viman Nagar, Pune - 411014',
      latitude: 18.5642,
      longitude: 73.9144,
      pricePerHour: 150.0,
      rating: 4.5,
      totalReviews: 18,
      type: ChargerType.fastDc,
      powerKw: 50.0,
      isAvailable: true,
      isVerified: true,
      amenities: ['Parking', '24/7'],
    ),
    ChargerModel(
      id: 'c003',
      hostId: 'host_003',
      hostName: 'Sneha Joshi',
      name: 'Sneha\'s EV Point',
      address: 'Baner, Pune - 411045',
      latitude: 18.5590,
      longitude: 73.7868,
      pricePerHour: 60.0,
      rating: 4.2,
      totalReviews: 9,
      type: ChargerType.ac,
      powerKw: 3.3,
      isAvailable: false,
      isVerified: false,
      amenities: ['Parking'],
    ),
    ChargerModel(
      id: 'c004',
      hostId: 'host_004',
      hostName: 'Amit Kulkarni',
      name: 'Green Charge Station',
      address: 'Hinjewadi, Pune - 411057',
      latitude: 18.5916,
      longitude: 73.7381,
      pricePerHour: 90.0,
      rating: 4.6,
      totalReviews: 27,
      type: ChargerType.dc,
      powerKw: 22.0,
      isAvailable: true,
      isVerified: true,
      amenities: ['Parking', 'Cafe', 'Restroom'],
    ),
    ChargerModel(
      id: 'c005',
      hostId: 'host_005',
      hostName: 'Kavita Desai',
      name: 'Kavita\'s Charging Hub',
      address: 'Aundh, Pune - 411007',
      latitude: 18.5582,
      longitude: 73.8083,
      pricePerHour: 70.0,
      rating: 4.9,
      totalReviews: 52,
      type: ChargerType.ac,
      powerKw: 7.4,
      isAvailable: true,
      isVerified: true,
      amenities: ['Parking', 'WiFi', 'Covered', 'CCTV'],
    ),
  ];

  static List<BookingModel> getBookingsForUser(String userId) {
    final now = DateTime.now();
    return [
      BookingModel(
        id: 'b001',
        userId: userId,
        chargerId: 'c001',
        chargerName: 'Priya\'s Home Charger',
        chargerAddress: 'Koregaon Park, Pune',
        hostId: 'host_001',
        startTime: now.subtract(const Duration(days: 2, hours: 10)),
        endTime: now.subtract(const Duration(days: 2, hours: 8)),
        pricePerHour: 80.0,
        totalAmount: 160.0,
        status: BookingStatus.completed,
        paymentId: 'pay_mock_001',
      ),
      BookingModel(
        id: 'b002',
        userId: userId,
        chargerId: 'c004',
        chargerName: 'Green Charge Station',
        chargerAddress: 'Hinjewadi, Pune',
        hostId: 'host_004',
        startTime: now.subtract(const Duration(days: 5, hours: 14)),
        endTime: now.subtract(const Duration(days: 5, hours: 11)),
        pricePerHour: 90.0,
        totalAmount: 270.0,
        status: BookingStatus.completed,
        paymentId: 'pay_mock_002',
      ),
      BookingModel(
        id: 'b003',
        userId: userId,
        chargerId: 'c002',
        chargerName: 'Rahul\'s Fast Charger',
        chargerAddress: 'Viman Nagar, Pune',
        hostId: 'host_002',
        startTime: now.add(const Duration(days: 1, hours: 9)),
        endTime: now.add(const Duration(days: 1, hours: 11)),
        pricePerHour: 150.0,
        totalAmount: 300.0,
        status: BookingStatus.confirmed,
      ),
    ];
  }

  static List<BookingModel> getBookingsForHost(String hostId) {
    final now = DateTime.now();
    return [
      BookingModel(
        id: 'bh001',
        userId: 'user_001',
        chargerId: 'c001',
        chargerName: 'Priya\'s Home Charger',
        chargerAddress: 'Koregaon Park, Pune',
        hostId: hostId,
        startTime: now.subtract(const Duration(hours: 3)),
        endTime: now.subtract(const Duration(hours: 1)),
        pricePerHour: 80.0,
        totalAmount: 160.0,
        status: BookingStatus.completed,
        paymentId: 'pay_mock_host_001',
      ),
      BookingModel(
        id: 'bh002',
        userId: 'user_002',
        chargerId: 'c001',
        chargerName: 'Priya\'s Home Charger',
        chargerAddress: 'Koregaon Park, Pune',
        hostId: hostId,
        startTime: now.add(const Duration(hours: 2)),
        endTime: now.add(const Duration(hours: 4)),
        pricePerHour: 80.0,
        totalAmount: 160.0,
        status: BookingStatus.confirmed,
      ),
    ];
  }

  static Map<String, double> getEarningsData() {
    return {
      'Mon': 160,
      'Tue': 240,
      'Wed': 80,
      'Thu': 320,
      'Fri': 480,
      'Sat': 560,
      'Sun': 400,
    };
  }
}
