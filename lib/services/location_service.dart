import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

/// Handles location permissions and one-shot position pings used by the
/// per-minute geofence checks.
class LocationService {
  LocationService._();
  static final LocationService instance = LocationService._();

  /// Distance (meters) within which a project counts as "on-site".
  static const double geofenceRadiusMeters = 75;

  /// Ensures location services are enabled and permission is granted.
  /// Returns true if we are allowed to read the position.
  Future<bool> ensurePermission() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return false;

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      return permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
    } catch (e) {
      debugPrint('ensurePermission failed: $e');
      return false;
    }
  }

  /// One-shot current position, or null if unavailable.
  Future<Position?> currentPosition() async {
    try {
      if (!await ensurePermission()) return null;
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      debugPrint('currentPosition failed: $e');
      return null;
    }
  }

  /// Meters between two coordinates.
  double distanceMeters(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    return Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
  }
}
