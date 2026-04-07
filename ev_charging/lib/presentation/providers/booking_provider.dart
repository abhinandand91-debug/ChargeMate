// lib/presentation/providers/booking_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/booking_model.dart';
import '../../data/models/charger_model.dart';
import '../../data/repositories/booking_repository.dart';
import '../../data/services/payment_service.dart';
import 'auth_provider.dart';

final bookingRepositoryProvider =
    Provider<BookingRepository>((ref) => BookingRepository());

final paymentServiceProvider =
    Provider<PaymentService>((ref) => PaymentService());

// User's booking history
final userBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getBookingsForUser(user.id);
});

// Host's incoming bookings
final hostBookingsProvider = FutureProvider<List<BookingModel>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return [];
  final repo = ref.watch(bookingRepositoryProvider);
  return repo.getBookingsForHost(user.id);
});

class BookingNotifier extends StateNotifier<AsyncValue<BookingModel?>> {
  final BookingRepository _bookingRepo;
  final PaymentService _paymentService;

  BookingNotifier(this._bookingRepo, this._paymentService)
      : super(const AsyncValue.data(null));

  Future<BookingModel?> createBooking({
    required String userId,
    required ChargerModel charger,
    required DateTime startTime,
    required DateTime endTime,
  }) async {
    state = const AsyncValue.loading();
    try {
      final booking = await _bookingRepo.createBooking(
        userId: userId,
        charger: charger,
        startTime: startTime,
        endTime: endTime,
      );
      state = AsyncValue.data(booking);
      return booking;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<bool> processPayment({
    required BookingModel booking,
    required String userPhone,
  }) async {
    state = const AsyncValue.loading();
    try {
      final result = await _paymentService.initiatePayment(
        amount: booking.totalAmount,
        bookingId: booking.id,
        userPhone: userPhone,
      );

      if (result.isSuccess) {
        final updated = await _bookingRepo.updateBookingStatus(
          bookingId: booking.id,
          status: BookingStatus.confirmed,
          paymentId: result.paymentId,
        );
        state = AsyncValue.data(updated);
        return true;
      } else {
        state = AsyncValue.error(result.error!, StackTrace.current);
        return false;
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return false;
    }
  }

  Future<void> startCharging(String bookingId) async {
    await _bookingRepo.updateBookingStatus(
      bookingId: bookingId,
      status: BookingStatus.active,
    );
  }

  Future<void> completeCharging(String bookingId) async {
    final updated = await _bookingRepo.updateBookingStatus(
      bookingId: bookingId,
      status: BookingStatus.completed,
    );
    state = AsyncValue.data(updated);
  }
}

final bookingNotifierProvider =
    StateNotifierProvider<BookingNotifier, AsyncValue<BookingModel?>>((ref) {
  return BookingNotifier(
    ref.watch(bookingRepositoryProvider),
    ref.watch(paymentServiceProvider),
  );
});
