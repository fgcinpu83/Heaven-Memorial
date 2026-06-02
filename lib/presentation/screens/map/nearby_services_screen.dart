import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

class NearbyServicesScreen extends ConsumerStatefulWidget {
  const NearbyServicesScreen({super.key});

  @override
  ConsumerState<NearbyServicesScreen> createState() =>
      _NearbyServicesScreenState();
}

class _NearbyServicesScreenState
    extends ConsumerState<NearbyServicesScreen> {
  GoogleMapController? _mapCtrl;
  LatLng? _currentLatLng;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _getUserLocation();
  }

  Future<void> _getUserLocation() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever ||
          permission == LocationPermission.denied) {
        setState(() {
          _loading = false;
          _error = 'Location permission denied. '
              'Please enable in app settings.';
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.medium,
      );
      setState(() {
        _currentLatLng = LatLng(pos.latitude, pos.longitude);
        _loading = false;
      });
      _mapCtrl?.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLatLng!, 14),
      );
    } catch (e) {
      setState(() {
        _loading = false;
        _error = 'Could not get location: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Support'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            onPressed: _getUserLocation,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.location_off_outlined,
                            size: 56, color: AppColors.textHint),
                        const SizedBox(height: 16),
                        Text(_error!, textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _getUserLocation,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                )
              : Stack(
                  children: [
                    GoogleMap(
                      onMapCreated: (c) => _mapCtrl = c,
                      initialCameraPosition: CameraPosition(
                        target: _currentLatLng ??
                            const LatLng(-6.2088, 106.8456),
                        zoom: 14,
                      ),
                      myLocationEnabled: true,
                      myLocationButtonEnabled: false,
                      markers: _currentLatLng != null
                          ? {
                              Marker(
                                markerId:
                                    const MarkerId('current'),
                                position: _currentLatLng!,
                                infoWindow: const InfoWindow(
                                    title: 'You are here'),
                              ),
                            }
                          : {},
                    ),
                    Positioned(
                      top: 12,
                      left: 16,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.shadow,
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline_rounded,
                                size: 18, color: AppColors.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Search "grief counselor" or "support group" in your maps app for nearby services.',
                                style: AppTextStyles.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  @override
  void dispose() {
    _mapCtrl?.dispose();
    super.dispose();
  }
}
