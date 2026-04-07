// lib/presentation/screens/map/map_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/charger_model.dart';
import '../../providers/charger_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/charger_bottom_sheet.dart';
import '../../widgets/charger_type_badge.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  GoogleMapController? _mapController;
  ChargerModel? _selectedCharger;
  Set<Marker> _markers = {};
  bool _showList = false;

  static const _initialCamera = CameraPosition(
    target: LatLng(AppConstants.defaultLat, AppConstants.defaultLng),
    zoom: AppConstants.defaultZoom,
  );

  @override
  Widget build(BuildContext context) {
    final chargersAsync = ref.watch(chargersProvider);
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: Stack(
        children: [
          // Map
          chargersAsync.when(
            loading: () => const _MapLoadingPlaceholder(),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (chargers) {
              _buildMarkers(chargers);
              return GoogleMap(
                initialCameraPosition: _initialCamera,
                markers: _markers,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: false,
                onMapCreated: (controller) {
                  _mapController = controller;
                  _setMapStyle(controller);
                },
                onTap: (_) => setState(() => _selectedCharger = null),
              );
            },
          ),

          // Top bar
          _buildTopBar(user?.name ?? 'User'),

          // Filter chips
          Positioned(
            top: 120,
            left: 0,
            right: 0,
            child: _buildFilterChips(),
          ),

          // Selected charger bottom sheet
          if (_selectedCharger != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: ChargerBottomSheet(
                charger: _selectedCharger!,
                onBookTap: () {
                  context.push('/charger/${_selectedCharger!.id}',
                      extra: _selectedCharger);
                },
                onClose: () => setState(() => _selectedCharger = null),
              ).animate().slideY(begin: 1, duration: 300.ms, curve: Curves.easeOut),
            ),

          // FABs
          Positioned(
            bottom: _selectedCharger != null ? 300 : 24,
            right: 16,
            child: _buildFabColumn(),
          ),

          // List toggle
          if (_showList)
            chargersAsync.when(
              loading: () => const SizedBox(),
              error: (_, __) => const SizedBox(),
              data: (chargers) => _buildListOverlay(chargers),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar(String userName) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          right: 16,
          bottom: 12,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.bgDark,
              AppColors.bgDark.withOpacity(0),
            ],
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.bgSurface),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppColors.textMuted, size: 20),
                      SizedBox(width: 10),
                      Text(
                        'Search chargers near you...',
                        style: TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => setState(() => _showList = !_showList),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _showList ? AppColors.primary : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.bgSurface),
                ),
                child: Icon(
                  _showList ? Icons.map_outlined : Icons.list,
                  color: _showList ? AppColors.secondary : AppColors.textPrimary,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms),
    );
  }

  Widget _buildFilterChips() {
    final filters = ['All', 'AC', 'DC', 'Fast DC', 'Available'];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final isSelected = i == 0;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.bgCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.bgSurface,
              ),
            ),
            child: Text(
              filters[i],
              style: TextStyle(
                color: isSelected ? AppColors.secondary : AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildFabColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _MapFab(
          icon: Icons.my_location,
          onTap: () {
            _mapController?.animateCamera(
              CameraUpdate.newCameraPosition(_initialCamera),
            );
          },
        ),
        const SizedBox(height: 12),
        _MapFab(
          icon: Icons.refresh,
          onTap: () => ref.refresh(chargersProvider),
        ),
      ],
    );
  }

  Widget _buildListOverlay(List<ChargerModel> chargers) {
    return Positioned(
      top: 170,
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        color: AppColors.bgDark,
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
          itemCount: chargers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final charger = chargers[i];
            return _ChargerListTile(
              charger: charger,
              onTap: () {
                setState(() {
                  _selectedCharger = charger;
                  _showList = false;
                });
                _mapController?.animateCamera(
                  CameraUpdate.newLatLng(charger.latLng),
                );
              },
            ).animate().fadeIn(delay: Duration(milliseconds: i * 80));
          },
        ),
      ).animate().fadeIn(duration: 200.ms),
    );
  }

  void _buildMarkers(List<ChargerModel> chargers) {
    _markers = chargers.map((charger) {
      return Marker(
        markerId: MarkerId(charger.id),
        position: charger.latLng,
        onTap: () => setState(() => _selectedCharger = charger),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          charger.isAvailable
              ? BitmapDescriptor.hueGreen
              : BitmapDescriptor.hueRed,
        ),
        infoWindow: InfoWindow(title: charger.name),
      );
    }).toSet();
  }

  void _setMapStyle(GoogleMapController controller) async {
    controller.setMapStyle(_darkMapStyle);
  }
}

class _MapFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapFab({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.bgSurface),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.textPrimary, size: 20),
      ),
    );
  }
}

class _MapLoadingPlaceholder extends StatelessWidget {
  const _MapLoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.bgDark,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 16),
            Text(
              'Finding chargers near you...',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChargerListTile extends StatelessWidget {
  final ChargerModel charger;
  final VoidCallback onTap;

  const _ChargerListTile({required this.charger, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                color: charger.isAvailable
                    ? AppColors.primary.withOpacity(0.15)
                    : AppColors.bgSurface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.ev_station,
                color: charger.isAvailable
                    ? AppColors.primary
                    : AppColors.textMuted,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          charger.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (charger.isVerified)
                        const Icon(Icons.verified,
                            color: AppColors.accent, size: 16),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    charger.address,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${charger.pricePerHour.toInt()}/hr',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                ChargerTypeBadge(type: charger.type),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

const _darkMapStyle = '''
[
  {"elementType": "geometry", "stylers": [{"color": "#0d1f35"}]},
  {"elementType": "labels.text.fill", "stylers": [{"color": "#7a9cbb"}]},
  {"elementType": "labels.text.stroke", "stylers": [{"color": "#060d1a"}]},
  {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#122540"}]},
  {"featureType": "road.arterial", "elementType": "geometry", "stylers": [{"color": "#1a3050"}]},
  {"featureType": "road.highway", "elementType": "geometry", "stylers": [{"color": "#1a3050"}]},
  {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#060d1a"}]},
  {"featureType": "poi", "elementType": "geometry", "stylers": [{"color": "#0d1f35"}]},
  {"featureType": "poi", "elementType": "labels.text.fill", "stylers": [{"color": "#3d5a73"}]},
  {"featureType": "transit", "elementType": "geometry", "stylers": [{"color": "#0d1f35"}]}
]
''';
