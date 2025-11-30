import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:geocoding/geocoding.dart';
import '../controllers/location_controller.dart';

class LiveLocationView extends StatefulWidget {
  const LiveLocationView({super.key});

  @override
  State<LiveLocationView> createState() => _LiveLocationViewState();
}

class _LiveLocationViewState extends State<LiveLocationView> {
  String _address = 'Memuat alamat...';
  bool _isLoadingAddress = false;

  @override
  void initState() {
    super.initState();
    _loadAddress();
  }

  Future<void> _loadAddress() async {
    final controller = Get.find<LocationController>();
    final pos = controller.currentPosition;
    
    if (pos == null) return;

    setState(() {
      _isLoadingAddress = true;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        pos.latitude,
        pos.longitude,
      );

      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        setState(() {
          _address = _formatAddress(place);
          _isLoadingAddress = false;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error getting address: $e');
      }
      setState(() {
        _address = 'Alamat tidak tersedia';
        _isLoadingAddress = false;
      });
    }
  }

  String _formatAddress(Placemark place) {
    List<String> addressParts = [];
    
    if (place.street != null && place.street!.isNotEmpty) {
      addressParts.add(place.street!);
    }
    if (place.subLocality != null && place.subLocality!.isNotEmpty) {
      addressParts.add(place.subLocality!);
    }
    if (place.locality != null && place.locality!.isNotEmpty) {
      addressParts.add(place.locality!);
    }
    if (place.subAdministrativeArea != null && place.subAdministrativeArea!.isNotEmpty) {
      addressParts.add(place.subAdministrativeArea!);
    }
    if (place.administrativeArea != null && place.administrativeArea!.isNotEmpty) {
      addressParts.add(place.administrativeArea!);
    }
    if (place.postalCode != null && place.postalCode!.isNotEmpty) {
      addressParts.add(place.postalCode!);
    }

    return addressParts.isEmpty ? 'Alamat tidak ditemukan' : addressParts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LocationController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0A0E27) : const Color(0xFFEAF0FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark
                  ? [Color(0xFF1E3A8A), Color(0xFF3B82F6)]
                  : [Color(0xFF3B82F6), Color(0xFF60A5FA)],
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Live Location Tracking',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Real-time movement tracking',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withOpacity(0.8),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _loadAddress,
              tooltip: 'Refresh Address',
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.white),
              onPressed: () {
                if (controller.currentLatLng != null) {
                  controller.routePoints.clear();
                  controller.routePoints.add(controller.currentLatLng!);
                  Get.snackbar(
                    'Route Cleared',
                    'Tracking route has been reset',
                    snackPosition: SnackPosition.BOTTOM,
                    duration: const Duration(seconds: 2),
                    backgroundColor: Color(0xFF1E3A8A).withOpacity(0.9),
                    colorText: Colors.white,
                    borderRadius: 12,
                    margin: const EdgeInsets.all(16),
                  );
                }
              },
              tooltip: 'Clear Route',
            ),
          ),
        ],
      ),
      body: Obx(() {
        final pos = controller.currentPosition;
        if (pos == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [Color(0xFF1E3A8A), Color(0xFF3B82F6)]
                          : [Color(0xFF3B82F6), Color(0xFF60A5FA)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFF3B82F6).withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Mengambil lokasi...',
                  style: TextStyle(
                    fontSize: 16,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ],
            ),
          );
        }

        final LatLng userLatLng =
            controller.currentLatLng ?? LatLng(pos.latitude, pos.longitude);

        return Stack(
          children: [
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isDark ? Colors.black.withOpacity(0.3) : Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                  ),
                ],
              ),
              clipBehavior: Clip.antiAlias,
              child: FlutterMap(
                mapController: controller.mapController,
                options: MapOptions(
                  initialCenter: userLatLng,
                  initialZoom: 17,
                  minZoom: 3.0,
                  maxZoom: 18.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    userAgentPackageName: "com.toko.rianfarah",
                    additionalOptions: {
                      "User-Agent": "TokoRianFarahApp/1.0 (rianfarah@email.com)",
                    },
                    maxZoom: 19,
                    retinaMode: MediaQuery.of(context).devicePixelRatio > 1.0,
                  ),
                  PolylineLayer(
                    polylines: [
                      Polyline(
                        points: controller.routePoints.isEmpty
                            ? [LatLng(pos.latitude, pos.longitude)]
                            : controller.routePoints,
                        strokeWidth: 5,
                        color: Color(0xFF3B82F6),
                        borderColor: Colors.white,
                        borderStrokeWidth: 2,
                      ),
                    ],
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: userLatLng,
                        width: 50,
                        height: 50,
                        alignment: Alignment.center,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF3B82F6).withOpacity(0.5),
                                blurRadius: 15,
                                spreadRadius: 3,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.navigation,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ],
                  ),
                  RichAttributionWidget(
                    alignment: AttributionAlignment.bottomLeft,
                    popupBackgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
                    attributions: [
                      TextSourceAttribution('OpenStreetMap', onTap: () => {}),
                      TextSourceAttribution('Contributors', onTap: () => {}),
                    ],
                  ),
                ],
              ),
            ),
            // Info Panel
            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [Color(0xFF1E3A8A).withOpacity(0.95), Color(0xFF3B82F6).withOpacity(0.95)]
                        : [Colors.white.withOpacity(0.95), Colors.white.withOpacity(0.9)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isDark ? Colors.black.withOpacity(0.4) : Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: Color(0xFF3B82F6).withOpacity(0.3),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                          child: const Icon(Icons.place, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Lokasi Saat Ini',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? Colors.white54 : Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              _isLoadingAddress
                                  ? Row(
                                      children: [
                                        SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: isDark ? Colors.white54 : Colors.grey[600],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Memuat alamat...',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: isDark ? Colors.white70 : Colors.black87,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Text(
                                      _address,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 1,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color(0xFF1E3A8A).withOpacity(0.3),
                            Color(0xFF3B82F6).withOpacity(0.1),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatItem(
                            'Points',
                            '${controller.routePoints.length}',
                            Icons.route,
                            isDark,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 30,
                          color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                        ),
                        Expanded(
                          child: _buildStatItem(
                            'Accuracy',
                            '${pos.accuracy.toStringAsFixed(0)}m',
                            Icons.gps_fixed,
                            isDark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Zoom Controls
            Positioned(
              right: 16,
              bottom: 80,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildZoomButton(
                    icon: Icons.add,
                    onPressed: () {
                      try {
                        final currentZoom = controller.mapController.camera.zoom;
                        controller.mapController.move(
                          controller.mapController.camera.center,
                          (currentZoom + 1).clamp(3.0, 18.0),
                        );
                      } catch (e) {
                        if (kDebugMode) print('Error zoom in: $e');
                      }
                    },
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _buildZoomButton(
                    icon: Icons.remove,
                    onPressed: () {
                      try {
                        final currentZoom = controller.mapController.camera.zoom;
                        controller.mapController.move(
                          controller.mapController.camera.center,
                          (currentZoom - 1).clamp(3.0, 18.0),
                        );
                      } catch (e) {
                        if (kDebugMode) print('Error zoom out: $e');
                      }
                    },
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _buildZoomButton(
                    icon: Icons.my_location,
                    onPressed: () {
                      try {
                        controller.mapController.move(
                          userLatLng,
                          controller.mapController.camera.zoom,
                        );
                      } catch (e) {
                        if (kDebugMode) print('Error center: $e');
                      }
                    },
                    isDark: isDark,
                    isSpecial: true,
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 16,
          color: Color(0xFF3B82F6),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white38 : Colors.grey[600],
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required VoidCallback onPressed,
    required bool isDark,
    bool isSpecial = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: isSpecial
            ? LinearGradient(
                colors: isDark
                    ? [Color(0xFF1E3A8A), Color(0xFF3B82F6)]
                    : [Color(0xFF3B82F6), Color(0xFF60A5FA)],
              )
            : null,
        color: isSpecial ? null : (isDark ? Color(0xFF1E293B) : Colors.white),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isSpecial
                ? Color(0xFF3B82F6).withOpacity(0.3)
                : Colors.black.withOpacity(isDark ? 0.3 : 0.1),
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(
          color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            child: Icon(
              icon,
              color: isSpecial
                  ? Colors.white
                  : (isDark ? Colors.white70 : Color(0xFF3B82F6)),
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
