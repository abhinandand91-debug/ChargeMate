// lib/presentation/screens/session/charging_session_screen.dart
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/booking_model.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/gradient_button.dart';

class ChargingSessionScreen extends ConsumerStatefulWidget {
  final BookingModel booking;
  const ChargingSessionScreen({super.key, required this.booking});

  @override
  ConsumerState<ChargingSessionScreen> createState() =>
      _ChargingSessionScreenState();
}

class _ChargingSessionScreenState extends ConsumerState<ChargingSessionScreen>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Timer _timer;

  int _elapsedSeconds = 0;
  double _chargePercent = 22.0; // start at 22%
  bool _isCompleted = false;

  static const _targetSeconds = 120; // 2 min demo session

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: _targetSeconds),
    )..forward();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _elapsedSeconds++;
        _chargePercent = min(
          100,
          22.0 + (_elapsedSeconds / _targetSeconds) * 78,
        );
        if (_elapsedSeconds >= _targetSeconds) {
          _isCompleted = true;
          _timer.cancel();
          _rotationController.stop();
        }
      });
    });

    // Mark booking active
    ref.read(bookingNotifierProvider.notifier).startCharging(widget.booking.id);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _progressController.dispose();
    _pulseController.dispose();
    _timer.cancel();
    super.dispose();
  }

  String get _elapsedFormatted {
    final m = _elapsedSeconds ~/ 60;
    final s = _elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _estimatedCostSoFar {
    final fraction = _elapsedSeconds / (_targetSeconds * 1.0);
    return widget.booking.totalAmount * fraction;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Charging Session'),
        actions: [
          TextButton(
            onPressed: () => _showStopDialog(context),
            child: const Text('Stop',
                style: TextStyle(color: AppColors.error, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 8),
              _buildChargerInfo(),
              const Spacer(),
              _buildChargingVisual(),
              const Spacer(),
              _buildStatsGrid(),
              const SizedBox(height: 24),
              _buildLiveBar(),
              const SizedBox(height: 32),
              if (_isCompleted) _buildCompleteButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChargerInfo() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _isCompleted
                ? AppColors.success.withOpacity(0.12)
                : AppColors.primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (_, __) => Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _isCompleted ? AppColors.success : AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: _isCompleted
                        ? []
                        : [
                            BoxShadow(
                              color: AppColors.primary.withOpacity(
                                  0.4 + _pulseController.value * 0.4),
                              blurRadius: 6,
                              spreadRadius: 2,
                            ),
                          ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _isCompleted ? 'Session Complete' : 'Charging Active',
                style: TextStyle(
                  color: _isCompleted ? AppColors.success : AppColors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        Text(
          widget.booking.chargerName,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 13),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildChargingVisual() {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer glow ring
        AnimatedBuilder(
          animation: _pulseController,
          builder: (_, __) {
            return Container(
              width: 260 + _pulseController.value * 10,
              height: 260 + _pulseController.value * 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    (_isCompleted ? AppColors.success : AppColors.primary)
                        .withOpacity(0.06 + _pulseController.value * 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            );
          },
        ),

        // Rotating ring
        if (!_isCompleted)
          AnimatedBuilder(
            animation: _rotationController,
            builder: (_, child) {
              return Transform.rotate(
                angle: _rotationController.value * 2 * pi,
                child: child,
              );
            },
            child: SizedBox(
              width: 240,
              height: 240,
              child: CustomPaint(painter: _ArcPainter()),
            ),
          ),

        // Progress circle
        SizedBox(
          width: 220,
          height: 220,
          child: CircularProgressIndicator(
            value: _chargePercent / 100,
            strokeWidth: 8,
            backgroundColor: AppColors.bgSurface,
            valueColor: AlwaysStoppedAnimation(
              _isCompleted ? AppColors.success : AppColors.primary,
            ),
            strokeCap: StrokeCap.round,
          ),
        ),

        // Center content
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isCompleted ? Icons.check_circle : Icons.bolt,
              color: _isCompleted ? AppColors.success : AppColors.primary,
              size: 48,
            ).animate(onPlay: (c) => c.repeat()).shimmer(
                duration: 2000.ms,
                color: Colors.white24,
              ),
            const SizedBox(height: 8),
            Text(
              '${_chargePercent.toStringAsFixed(0)}%',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 48,
                fontWeight: FontWeight.w800,
                letterSpacing: -2,
              ),
            ),
            const Text(
              'Battery Level',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return Row(
      children: [
        _StatTile(
          label: 'Time Elapsed',
          value: _elapsedFormatted,
          icon: Icons.timer_outlined,
          color: AppColors.accent,
        ),
        const SizedBox(width: 12),
        _StatTile(
          label: 'Energy Added',
          value: '${((_chargePercent - 22) * 0.5).toStringAsFixed(1)} kWh',
          icon: Icons.electric_bolt_outlined,
          color: AppColors.warning,
        ),
        const SizedBox(width: 12),
        _StatTile(
          label: 'Cost So Far',
          value: '₹${_estimatedCostSoFar.toStringAsFixed(0)}',
          icon: Icons.currency_rupee,
          color: AppColors.primary,
        ),
      ],
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildLiveBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.bgSurface),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Charging Speed',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
              Row(
                children: [
                  const Icon(Icons.bolt, color: AppColors.warning, size: 14),
                  const SizedBox(width: 4),
                  const Text('7.4 kW AC',
                      style: TextStyle(
                          color: AppColors.warning,
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 8,
              child: LinearProgressIndicator(
                value: _chargePercent / 100,
                backgroundColor: AppColors.bgSurface,
                valueColor: AlwaysStoppedAnimation(
                  _isCompleted ? AppColors.success : AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Started: ${DateFormat('h:mm a').format(widget.booking.startTime)}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              Text(
                'Ends: ${DateFormat('h:mm a').format(widget.booking.endTime)}',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildCompleteButton(BuildContext context) {
    return GradientButton(
      onPressed: () async {
        await ref
            .read(bookingNotifierProvider.notifier)
            .completeCharging(widget.booking.id);
        if (mounted) context.go('/history');
      },
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline, size: 20),
          SizedBox(width: 8),
          Text('Complete Session'),
        ],
      ),
    ).animate().fadeIn().scale(begin: const Offset(0.9, 0.9));
  }

  void _showStopDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Stop Charging?',
            style: TextStyle(color: AppColors.textPrimary)),
        content: const Text(
          'Are you sure you want to stop the charging session early?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Continue',
                style: TextStyle(color: AppColors.primary)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.go('/history');
            },
            child: const Text('Stop',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatTile(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.bgSurface),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                style: const TextStyle(
                    color: AppColors.textMuted, fontSize: 10),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const dashCount = 20;
    const gapRatio = 0.4;
    final totalAngle = 2 * pi;
    final dashAngle = totalAngle / dashCount * (1 - gapRatio);
    final gapAngle = totalAngle / dashCount * gapRatio;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = i * (dashAngle + gapAngle);
      canvas.drawArc(
        Rect.fromLTWH(0, 0, size.width, size.height),
        startAngle,
        dashAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}
