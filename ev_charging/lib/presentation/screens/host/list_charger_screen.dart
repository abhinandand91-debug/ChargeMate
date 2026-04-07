// lib/presentation/screens/host/list_charger_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/charger_model.dart';
import '../../../data/repositories/charger_repository.dart';
import '../../widgets/gradient_button.dart';
import 'package:uuid/uuid.dart';

class ListChargerScreen extends ConsumerStatefulWidget {
  const ListChargerScreen({super.key});

  @override
  ConsumerState<ListChargerScreen> createState() => _ListChargerScreenState();
}

class _ListChargerScreenState extends ConsumerState<ListChargerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _priceController = TextEditingController(text: '80');

  ChargerType _selectedType = ChargerType.ac;
  double _powerKw = 7.4;
  bool _isSubmitting = false;
  final Set<String> _selectedAmenities = {'Parking'};

  final _amenityOptions = ['Parking', 'WiFi', 'Covered', 'Cafe', 'Restroom', 'CCTV', '24/7'];

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('List Your Charger'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEarningsBanner(),
              const SizedBox(height: 24),
              _buildBasicInfo(),
              const SizedBox(height: 24),
              _buildChargerType(),
              const SizedBox(height: 24),
              _buildPricing(),
              const SizedBox(height: 24),
              _buildAmenities(),
              const SizedBox(height: 24),
              _buildAvailabilityHours(),
              const SizedBox(height: 32),
              GradientButton(
                onPressed: _isSubmitting ? null : _submit,
                isLoading: _isSubmitting,
                child: const Text('List My Charger'),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEarningsBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withOpacity(0.12),
            AppColors.accent.withOpacity(0.06),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const Text('⚡', style: TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Earn ₹80–₹150/hr',
                    style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 16)),
                Text('Turn your home charger into income',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildBasicInfo() {
    return _Section(
      title: 'Basic Info',
      child: Column(
        children: [
          _buildField(
            controller: _nameController,
            label: 'Charger Name',
            hint: 'e.g. Priya\'s Home Charger',
            icon: Icons.ev_station_outlined,
            validator: (v) =>
                v!.isEmpty ? 'Please enter a name' : null,
          ),
          const SizedBox(height: 14),
          _buildField(
            controller: _addressController,
            label: 'Address',
            hint: 'e.g. Flat 12, Park Street, Pune',
            icon: Icons.location_on_outlined,
            validator: (v) =>
                v!.isEmpty ? 'Please enter an address' : null,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms);
  }

  Widget _buildChargerType() {
    return _Section(
      title: 'Charger Type',
      child: Column(
        children: [
          Row(
            children: ChargerType.values.map((type) {
              final isSelected = _selectedType == type;
              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedType = type;
                      _powerKw = type == ChargerType.fastDc
                          ? 50.0
                          : type == ChargerType.dc
                              ? 22.0
                              : 7.4;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              colors: [
                                AppColors.gradientStart,
                                AppColors.gradientEnd
                              ],
                            )
                          : null,
                      color: isSelected ? null : AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.bgSurface,
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.electrical_services,
                            color: isSelected
                                ? AppColors.secondary
                                : AppColors.textSecondary,
                            size: 20),
                        const SizedBox(height: 4),
                        Text(type.label,
                            style: TextStyle(
                                color: isSelected
                                    ? AppColors.secondary
                                    : AppColors.textSecondary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Power Output: ${_powerKw} kW',
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 13)),
              Text('~${(_powerKw * 10).toInt()} km/hr range',
                  style: const TextStyle(
                      color: AppColors.textMuted, fontSize: 12)),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildPricing() {
    return _Section(
      title: 'Pricing',
      child: Column(
        children: [
          _buildField(
            controller: _priceController,
            label: 'Price per Hour (₹)',
            hint: '80',
            icon: Icons.currency_rupee,
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v!.isEmpty) return 'Enter price';
              if (double.tryParse(v) == null) return 'Invalid amount';
              return null;
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    color: AppColors.primary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Hosts near you charge ₹60–₹150/hr. We suggest ₹80/hr for AC.',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 250.ms);
  }

  Widget _buildAmenities() {
    return _Section(
      title: 'Amenities',
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _amenityOptions.map((a) {
          final isSelected = _selectedAmenities.contains(a);
          return GestureDetector(
            onTap: () {
              setState(() {
                if (isSelected) {
                  _selectedAmenities.remove(a);
                } else {
                  _selectedAmenities.add(a);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.bgSurface,
                ),
              ),
              child: Text(
                a,
                style: TextStyle(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ).animate().fadeIn(delay: 300.ms);
  }

  Widget _buildAvailabilityHours() {
    return _Section(
      title: 'Availability Hours',
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.bgSurface),
        ),
        child: Row(
          children: ['7AM–10PM', '24/7', 'Custom'].asMap().entries.map((e) {
            final isSelected = e.key == 0;
            return Expanded(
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
                child: Center(
                  child: Text(
                    e.value,
                    style: TextStyle(
                      color: isSelected
                          ? AppColors.secondary
                          : AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    ).animate().fadeIn(delay: 350.ms);
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.textPrimary),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);

    final charger = ChargerModel(
      id: const Uuid().v4(),
      hostId: 'mock_host_001',
      hostName: 'Host User',
      name: _nameController.text,
      address: _addressController.text,
      latitude: 18.5204 + (0.01 * (DateTime.now().millisecond % 10)),
      longitude: 73.8567 + (0.01 * (DateTime.now().millisecond % 10)),
      pricePerHour: double.parse(_priceController.text),
      rating: 0,
      type: _selectedType,
      powerKw: _powerKw,
      isAvailable: true,
      isVerified: false,
      amenities: _selectedAmenities.toList(),
    );

    await ChargerRepository().addCharger(charger);
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() => _isSubmitting = false);

    if (mounted) {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.gradientStart, AppColors.gradientEnd],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: AppColors.secondary, size: 36),
            )
                .animate()
                .scale(duration: 500.ms, curve: Curves.elasticOut),
            const SizedBox(height: 16),
            const Text('Charger Listed!',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text(
              'Your charger is pending verification. You\'ll start receiving bookings within 24 hours.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            GradientButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/host');
              },
              height: 48,
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
