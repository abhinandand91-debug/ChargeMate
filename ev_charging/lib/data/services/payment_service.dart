// lib/data/services/payment_service.dart
import 'dart:math';
import 'package:logger/logger.dart';

class PaymentService {
  final _logger = Logger();
  final _random = Random();

  // Mock Razorpay payment
  Future<PaymentResult> initiatePayment({
    required double amount,
    required String bookingId,
    required String userPhone,
  }) async {
    _logger.i('Initiating mock payment for ₹$amount, booking: $bookingId');

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // 95% success rate in mock
    final isSuccess = _random.nextDouble() < 0.95;

    if (isSuccess) {
      final paymentId = 'pay_mock_${DateTime.now().millisecondsSinceEpoch}';
      return PaymentResult.success(
        paymentId: paymentId,
        amount: amount,
      );
    } else {
      return PaymentResult.failure(
        error: 'Payment gateway timeout. Please try again.',
      );
    }
  }

  // In production, integrate Razorpay Flutter SDK:
  // Razorpay _razorpay = Razorpay();
  // _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
  // _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
  // _razorpay.open({ 'key': 'rzp_live_xxxxx', 'amount': amount * 100, ... });
}

class PaymentResult {
  final bool isSuccess;
  final String? paymentId;
  final double? amount;
  final String? error;

  const PaymentResult._({
    required this.isSuccess,
    this.paymentId,
    this.amount,
    this.error,
  });

  factory PaymentResult.success({
    required String paymentId,
    required double amount,
  }) =>
      PaymentResult._(
        isSuccess: true,
        paymentId: paymentId,
        amount: amount,
      );

  factory PaymentResult.failure({required String error}) =>
      PaymentResult._(isSuccess: false, error: error);
}
