import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/location_service.dart';
import '../theme/key_club_theme.dart';

/// Result returned from [MapPickerScreen].
class PickedPlace {
  const PickedPlace({required this.latitude, required this.longitude});
  final double latitude;
  final double longitude;

  String get label =>
      '${latitude.toStringAsFixed(5)}, ${longitude.toStringAsFixed(5)}';
}

/// A full-screen Google Map where the user taps to drop a pin (the geofence
/// center for a service project). Requires a Maps SDK API key in the native
/// config; the picker still works (tap-to-pin) even before tiles load.
class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key, this.initial});

  final PickedPlace? initial;

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  GoogleMapController? _controller;
  LatLng? _picked;

  // Default camera (roughly the continental US) until we have a real fix.
  static const _fallback = CameraPosition(
    target: LatLng(39.8283, -98.5795),
    zoom: 3.5,
  );

  @override
  void initState() {
    super.initState();
    if (widget.initial != null) {
      _picked = LatLng(widget.initial!.latitude, widget.initial!.longitude);
    } else {
      _goToCurrentLocation(animate: false);
    }
  }

  Future<void> _goToCurrentLocation({bool animate = true}) async {
    final pos = await LocationService.instance.currentPosition();
    if (pos == null || !mounted) return;
    final target = LatLng(pos.latitude, pos.longitude);
    setState(() => _picked ??= target);
    if (animate) {
      await _controller?.animateCamera(
        CameraUpdate.newLatLngZoom(target, 16),
      );
    }
  }

  void _confirm() {
    if (_picked == null) return;
    Navigator.of(context).pop(
      PickedPlace(latitude: _picked!.latitude, longitude: _picked!.longitude),
    );
  }

  @override
  Widget build(BuildContext context) {
    final initialCamera = _picked != null
        ? CameraPosition(target: _picked!, zoom: 16)
        : _fallback;

    return Scaffold(
      appBar: AppBar(title: const Text('Drop a Pin')),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: initialCamera,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            onMapCreated: (c) => _controller = c,
            onTap: (latLng) => setState(() => _picked = latLng),
            markers: {
              if (_picked != null)
                Marker(
                  markerId: const MarkerId('picked'),
                  position: _picked!,
                ),
            },
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  _picked == null
                      ? 'Tap the map to drop a pin for this project.'
                      : 'Pinned: ${_picked!.latitude.toStringAsFixed(5)}, '
                          '${_picked!.longitude.toStringAsFixed(5)}',
                  style: const TextStyle(
                    color: KeyClubColors.blue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'locate',
            backgroundColor: KeyClubColors.brightBlue,
            onPressed: () => _goToCurrentLocation(),
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: 12),
          FloatingActionButton.extended(
            heroTag: 'confirm',
            backgroundColor:
                _picked == null ? Colors.grey : KeyClubColors.gold,
            foregroundColor: KeyClubColors.blue,
            onPressed: _picked == null ? null : _confirm,
            icon: const Icon(Icons.check),
            label: const Text('Use This Pin'),
          ),
        ],
      ),
    );
  }
}
