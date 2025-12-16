import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';

class VillageMap extends StatefulWidget {
  final bool isDialog; // Flag to change behavior if inside the popup

  const VillageMap({super.key, this.isDialog = false});

  @override
  State<VillageMap> createState() => _VillageMapState();
}

class _VillageMapState extends State<VillageMap> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late final MapController _mapController;

  // VILLAGE BOUNDARIES (The "Parameter" user cannot leave)
  // We define a box around the center point.
  final LatLng _villageCenter = const LatLng(31.723, 35.955);
  late final LatLngBounds _villageBounds;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    // Define the square boundary of the village
    _villageBounds = LatLngBounds(
      LatLng(_villageCenter.latitude - 0.003, _villageCenter.longitude - 0.003),
      LatLng(_villageCenter.latitude + 0.003, _villageCenter.longitude + 0.003),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _launchGoogleMaps() async {
    final Uri googleMapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=${_villageCenter.latitude},${_villageCenter.longitude}",
    );
    if (!await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication)) {
      debugPrint('Could not launch maps');
    }
  }

  void _openBigMapDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Village Map",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkBlue,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Map Body
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                  child: const VillageMap(isDialog: true), // Reuse this widget!
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // Dialog gets full height, Home screen gets fixed height
      height: widget.isDialog ? double.infinity : 240,
      margin: widget.isDialog
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: widget.isDialog
            ? [] // No shadow inside dialog
            : [
                BoxShadow(
                  color: AppColors.primaryBlue.withOpacity(0.15),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            // 1. THE MAP
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _villageCenter,
                initialZoom: widget.isDialog
                    ? 17.5
                    : 16.0, // Zoom in more on dialog
                minZoom: 15.5, // Prevent zooming out too far
                maxZoom: 18.5,
                // CONSTRAINT: Keeps user inside the village bounds
                cameraConstraint: CameraConstraint.contain(
                  bounds: _villageBounds,
                ),
                // Allow interaction ONLY if it's the dialog OR if explicitly allowed
                // For the home screen, we might want to allow basic pan if requested
                interactionOptions: const InteractionOptions(
                  flags:
                      InteractiveFlag.all &
                      ~InteractiveFlag.rotate, // No rotation
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c', 'd'],
                ),

                // MARKERS LAYER
                MarkerLayer(
                  markers: [
                    // A. USER LOCATION (Entrance) - Pulsing
                    Marker(
                      point: _villageCenter,
                      width: 80,
                      height: 80,
                      child: _buildUserMarker(),
                    ),

                    // B. VENUES (Scattered around)
                    _buildVenueMarker(
                      31.7235,
                      35.9560,
                      Icons.restaurant,
                      AppColors.primaryOrange,
                    ), // Food
                    _buildVenueMarker(
                      31.7225,
                      35.9545,
                      Icons.child_care,
                      AppColors.primaryPink,
                    ), // Kids
                    _buildVenueMarker(
                      31.7240,
                      35.9540,
                      Icons.shopping_bag,
                      AppColors.primaryBlue,
                    ), // Retail
                  ],
                ),
              ],
            ),

            // 2. CONTROLS OVERLAY (Only on Home Screen version)
            if (!widget.isDialog)
              Positioned(
                top: 15,
                right: 15,
                child: GestureDetector(
                  onTap: _openBigMapDialog,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 4),
                      ],
                    ),
                    child: const Icon(
                      Icons.fullscreen,
                      color: AppColors.darkBlue,
                    ),
                  ),
                ),
              ),

            // 3. BOTTOM INFO (Only on Home Screen version)
            if (!widget.isDialog)
              Positioned(
                bottom: 20,
                left: 20,
                right: 20,
                child: GestureDetector(
                  onTap: _launchGoogleMaps,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 10),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "You are here",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                            Text(
                              "Main Entrance",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkBlue,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.directions,
                            color: AppColors.primaryBlue,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // --- MARKER BUILDERS ---

  Widget _buildUserMarker() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Pulse
            Container(
              width: 50 + (_pulseController.value * 20),
              height: 50 + (_pulseController.value * 20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primaryBlue.withOpacity(
                  0.3 - (_pulseController.value * 0.3),
                ),
              ),
            ),
            // User Dot
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 4),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Marker _buildVenueMarker(double lat, double lng, IconData icon, Color color) {
    return Marker(
      point: LatLng(lat, lng),
      width: 30,
      height: 30,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 2)],
        ),
        child: Icon(icon, color: color, size: 16),
      ),
    );
  }
}
