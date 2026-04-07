// lib/data/repositories/booking_repository.dart
//
// MVP: Mock-only. No Firebase / Firestore imports at all.
// To add Firestore later see README § Firebase Integration.
//
import 'package:logger/logger.dart';
import 'package:uuid/uuid.dart';
import '../models/booking_model.dart';
import '../models/charger_model.dart';
import '../services/mock_data_service.dart';

class BookingRepository {
  final _logger = Logger();
  final _uuid = const Uuid();

  // In-memory store for this session
  final List<BookingModel> _bookings = [];

  Future<BookingModel> createBooking({
    required String userId,
    required ChargerModel charger,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final durationHours = endTime.difference(startTime).inHours;
    final booking = BookingModel(
      id: _uuid.v4(),
      userId: userId,
      chargerId: charger.id,
      chargerName: charger.name,
      chargerAddress: charger.address,
      hostId: charger.hostId,
      startTime: startTime,
      endTime: endTime,
      pricePerHour: charger.pricePerHour,
      totalAmount: durationHours * charger.pricePerHour,
      status: BookingStatus.pending,
    );

    _bookings.add(booking);
    _logger.i('Booking created: ${booking.id}');
    return booking;
  }

  Future<BookingModel> updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    String? paymentId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));

    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx != -1) {
      final updated = _bookings[idx].copyWith(
        status: status,
        paymentId: paymentId,
      );
      _bookings[idx] = updated;
      _logger.i('Booking $bookingId → ${status.name}');
      return updated;
    }

    // booking was from mock history — return a synthesised one
    return BookingModel(
      id: bookingId,
      userId: 'mock_user_001',
      chargerId: 'c001',
      chargerName: 'Mock Charger',
      chargerAddress: 'Pune',
      hostId: 'host_001',
      startTime: DateTime.now(),
      endTime: DateTime.now().add(const Duration(hours: 2)),
      pricePerHour: 80,
      totalAmount: 160,
      status: status,
      paymentId: paymentId,
    );
  }

  Future<List<BookingModel>> getBookingsForUser(String userId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    final history = MockDataService.getBookingsForUser(userId);
    final session = _bookings.where((b) => b.userId == userId).toList();
    return [...history, ...session];
  }

  Future<List<BookingModel>> getBookingsForHost(String hostId) async {
    await Future.delayed(const Duration(milliseconds: 600));
    return MockDataService.getBookingsForHost(hostId);
  }
}
