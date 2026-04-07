// lib/presentation/screens/booking/booking_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/charger_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/gradient_button.dart';

class BookingScreen extends ConsumerStatefulWidget {
  final ChargerModel charger;
  const BookingScreen({super.key, required this.charger});

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  DateTime _selectedDate = DateTime.now();
  int? _selectedStartHour;
  int _durationHours = 1;
  bool _isCreating = false;

  DateTime get _startTime => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedStartHour ?? 9,
      );

  DateTime get _endTime => _startTime.add(Duration(hours: _durationHours));

  double get _totalAmount => _durationHours * widget.charger.pricePerHour;

  // Mock booked slots
  final Set<int> _bookedHours = {11, 14, 17};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Charger'),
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
            _buildChargerSummary(),
            const SizedBox(height: 24),
            _buildDatePicker(),
            const SizedBox(height: 24),
            _buildTimeSlots(),
            const SizedBox(height: 24),
            _buildDurationPicker(),
            const SizedBox(height: 24),
            _buildPriceSummary(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  Widget _buildChargerSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bgSurface),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.gradientStart, AppColors.gradientEnd],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.ev_station,
                color: AppColors.secondary, size: 26),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.charger.name,
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
                Text(widget.charger.address,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(
            '₹${widget.charger.pricePerHour.toInt()}/hr',
            style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }

  Widget _buildDatePicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Date',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 7,
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final date = DateTime.now().add(Duration(days: i));
              final isSelected = _selectedDate.day == date.day;
              return GestureDetector(
                onTap: () => setState(() {
                  _selectedDate = date;
                  _selectedStartHour = null;
                }),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 60,
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [
                              AppColors.gradientStart,
                              AppColors.gradientEnd
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          )
                        : null,
                    color: isSelected ? null : AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color:
                          isSelected ? AppColors.primary : AppColors.bgSurface,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('EEE').format(date),
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.secondary
                              : AppColors.textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.secondary
                              : AppColors.textPrimary,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(date),
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.secondary
                              : AppColors.textMuted,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildTimeSlots() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Select Start Time',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.2,
          ),
          itemCount: 14, // 7am - 9pm
          itemBuilder: (context, i) {
            final hour = 7 + i;
            final isBooked = _bookedHours.contains(hour);
            final isSelected = _selectedStartHour == hour;
            final isPast = DateTime.now().hour >= hour &&
                _selectedDate.day == DateTime.now().day;

            return GestureDetector(
              onTap: (isBooked || isPast)
                  ? null
                  : () => setState(() => _selectedStartHour = hour),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? const LinearGradient(
                          colors: [
                            AppColors.gradientStart,
                            AppColors.gradientEnd
                          ],
                        )
                      : null,
                  color: isSelected
                      ? null
                      : isBooked || isPast
                          ? AppColors.bgSurface
                          : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.bgSurface,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${hour > 12 ? hour - 12 : hour}:00 ${hour >= 12 ? 'PM' : 'AM'}',
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.secondary
                          : isBooked || isPast
                              ? AppColors.textMuted
                              : AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      decoration:
                          isBooked ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _LegendDot(color: AppColors.primary, label: 'Selected'),
            const SizedBox(width: 16),
            _LegendDot(color: AppColors.textMuted, label: 'Booked/Past'),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildDurationPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Duration',
            style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: AppColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.bgSurface),
          ),
          child: Row(
            children: List.generate(4, (i) {
              final hours = i + 1;
              final isSelected = _durationHours == hours;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _durationHours = hours),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [
                                AppColors.gradientStart,
                                AppColors.gradientEnd
                              ],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '$hours hr${hours > 1 ? 's' : ''}',
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '₹${(hours * widget.charger.pricePerHour).toInt()}',
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.secondary.withOpacity(0.7)
                                : AppColors.textMuted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildPriceSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bgSurface),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Price Summary',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          _SummaryRow(
              label: 'Charging (${_durationHours} hr)',
              value:
                  '₹${(widget.charger.pricePerHour * _durationHours).toInt()}'),
          const SizedBox(height: 8),
          _SummaryRow(label: 'Platform fee', value: '₹0'),
          const SizedBox(height: 8),
          _SummaryRow(label: 'GST (18%)', value: 'Included'),
          const Divider(color: AppColors.bgSurface, height: 20),
          _SummaryRow(
            label: 'Total',
            value: '₹${_totalAmount.toInt()}',
            isTotal: true,
          ),
          if (_selectedStartHour != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.schedule, color: AppColors.primary, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    '${DateFormat('EEE, MMM d').format(_selectedDate)} · '
                    '${DateFormat('h:mm a').format(_startTime)} – '
                    '${DateFormat('h:mm a').format(_endTime)}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildBottomBar(BuildContext context) {
    final canProceed = _selectedStartHour != null;
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 16, 20, MediaQuery.of(context).padding.bottom + 16),
      decoration: const BoxDecoration(
        color: AppColors.bgDark,
        border: Border(top: BorderSide(color: AppColors.bgSurface)),
      ),
      child: GradientButton(
        onPressed: canProceed && !_isCreating ? _confirmBooking : null,
        isLoading: _isCreating,
        child: Text('Confirm · ₹${_totalAmount.toInt()}'),
      ),
    );
  }

  Future<void> _confirmBooking() async {
    final user = ref.read(currentUserProvider);
    if (user == null) return;

    setState(() => _isCreating = true);

    final booking = await ref.read(bookingNotifierProvider.notifier).createBooking(
          userId: user.id,
          charger: widget.charger,
          startTime: _startTime,
          endTime: _endTime,
        );

    setState(() => _isCreating = false);

    if (booking != null && mounted) {
      context.push('/payment', extra: booking);
    }
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
      ],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isTotal;
  const _SummaryRow(
      {required this.label, required this.value, this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                color: isTotal
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: isTotal ? 15 : 14,
                fontWeight:
                    isTotal ? FontWeight.w700 : FontWeight.normal)),
        Text(value,
            style: TextStyle(
                color: isTotal ? AppColors.primary : AppColors.textPrimary,
                fontSize: isTotal ? 18 : 14,
                fontWeight:
                    isTotal ? FontWeight.w800 : FontWeight.w500)),
      ],
    );
  }
}
