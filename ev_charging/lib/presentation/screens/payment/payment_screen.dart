// lib/presentation/screens/payment/payment_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/booking_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/gradient_button.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final BookingModel booking;
  const PaymentScreen({super.key, required this.booking});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen>
    with TickerProviderStateMixin {
  PaymentState _state = PaymentState.idle;
  late AnimationController _pulseController;
  int _selectedMethod = 0;

  final _paymentMethods = [
    _PaymentMethod('UPI', Icons.account_balance_wallet_outlined, 'GPay, PhonePe, Paytm'),
    _PaymentMethod('Card', Icons.credit_card_outlined, 'Visa, Mastercard, RuPay'),
    _PaymentMethod('Wallet', Icons.wallet_outlined, 'Paytm Wallet, Amazon Pay'),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_state == PaymentState.success) return _buildSuccessScreen(context);
    if (_state == PaymentState.processing) return _buildProcessingScreen();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOrderSummary(),
            const SizedBox(height: 24),
            _buildPaymentMethods(),
            const SizedBox(height: 24),
            _buildSecurityNote(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.12),
            AppColors.accent.withOpacity(0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total Amount',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
              Text(
                '₹${widget.booking.totalAmount.toInt()}',
                style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: AppColors.bgSurface),
          const SizedBox(height: 12),
          _SummaryLine(
              label: widget.booking.chargerName,
              value: '${widget.booking.durationHours} hr'),
          const SizedBox(height: 6),
          _SummaryLine(
              label: DateFormat('EEE, MMM d · h:mm a')
                  .format(widget.booking.startTime),
              value: '→ ${DateFormat('h:mm a').format(widget.booking.endTime)}'),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Payment Method',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...List.generate(_paymentMethods.length, (i) {
          final method = _paymentMethods[i];
          final isSelected = _selectedMethod == i;
          return GestureDetector(
            onTap: () => setState(() => _selectedMethod = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.08)
                    : AppColors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.bgSurface,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.15)
                          : AppColors.bgSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(method.icon,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(method.name,
                            style: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 15)),
                        Text(method.subtitle,
                            style: const TextStyle(
                                color: AppColors.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.bgSurface,
                        width: 2,
                      ),
                      color: isSelected ? AppColors.primary : Colors.transparent,
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            color: AppColors.secondary, size: 14)
                        : null,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: Duration(milliseconds: 100 + i * 80)),
          );
        }),
      ],
    );
  }

  Widget _buildSecurityNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.bgSurface),
      ),
      child: const Row(
        children: [
          Icon(Icons.lock_outline, color: AppColors.textMuted, size: 18),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Payments are secured with 256-bit SSL encryption',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        border: Border(top: BorderSide(color: AppColors.bgSurface)),
      ),
      child: GradientButton(
        onPressed: _processPayment,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline, size: 18),
            const SizedBox(width: 8),
            Text('Pay ₹${widget.booking.totalAmount.toInt()} Securely'),
          ],
        ),
      ),
    );
  }

  Widget _buildProcessingScreen() {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Transform.scale(
                  scale: 1.0 + _pulseController.value * 0.15,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.gradientStart, AppColors.gradientEnd],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(
                              0.3 + _pulseController.value * 0.3),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.payment,
                        color: AppColors.secondary, size: 44),
                  ),
                );
              },
            ),
            const SizedBox(height: 32),
            const Text('Processing Payment...',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Please do not close the app',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessScreen(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Success animation
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.gradientStart, AppColors.gradientEnd],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.4),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: const Icon(Icons.check_rounded,
                    color: AppColors.secondary, size: 60),
              )
                  .animate()
                  .scale(
                    begin: const Offset(0, 0),
                    duration: 500.ms,
                    curve: Curves.elasticOut,
                  )
                  .then()
                  .shimmer(duration: 1200.ms),

              const SizedBox(height: 32),

              const Text('Payment Successful!',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 26,
                      fontWeight: FontWeight.w800))
                  .animate()
                  .fadeIn(delay: 300.ms)
                  .slideY(begin: 0.3),

              const SizedBox(height: 8),

              Text(
                'Your slot is confirmed for\n${DateFormat('EEE, MMM d at h:mm a').format(widget.booking.startTime)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 15, height: 1.5),
              ).animate().fadeIn(delay: 450.ms),

              const SizedBox(height: 32),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Column(
                  children: [
                    _SuccessDetail(label: 'Booking ID', value: widget.booking.id.substring(0, 8).toUpperCase()),
                    const SizedBox(height: 10),
                    _SuccessDetail(label: 'Amount Paid', value: '₹${widget.booking.totalAmount.toInt()}'),
                    const SizedBox(height: 10),
                    _SuccessDetail(label: 'Duration', value: '${widget.booking.durationHours} hour(s)'),
                  ],
                ),
              ).animate().fadeIn(delay: 600.ms),

              const Spacer(),

              GradientButton(
                onPressed: () {
                  final updatedBooking = widget.booking.copyWith(
                    status: BookingStatus.confirmed,
                  );
                  context.pushReplacement('/session', extra: updatedBooking);
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bolt, size: 20),
                    SizedBox(width: 8),
                    Text('Start Charging Session'),
                  ],
                ),
              ).animate().fadeIn(delay: 800.ms),

              const SizedBox(height: 12),

              OutlinedButton(
                onPressed: () => context.go('/map'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52),
                  side: const BorderSide(color: AppColors.bgSurface),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text('Back to Map'),
              ).animate().fadeIn(delay: 900.ms),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _processPayment() async {
    setState(() => _state = PaymentState.processing);

    final user = ref.read(currentUserProvider);
    final success = await ref.read(bookingNotifierProvider.notifier).processPayment(
          booking: widget.booking,
          userPhone: user?.phone ?? '',
        );

    if (mounted) {
      setState(() => _state = success ? PaymentState.success : PaymentState.idle);
      if (!success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Payment failed. Please try again.'),
              backgroundColor: AppColors.error),
        );
      }
    }
  }
}

enum PaymentState { idle, processing, success }

class _PaymentMethod {
  final String name;
  final IconData icon;
  final String subtitle;
  const _PaymentMethod(this.name, this.icon, this.subtitle);
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _SuccessDetail extends StatelessWidget {
  final String label;
  final String value;
  const _SuccessDetail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
