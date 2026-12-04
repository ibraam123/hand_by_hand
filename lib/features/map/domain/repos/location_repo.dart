import 'package:geolocator/geolocator.dart';

/// Contract for device location access (permissions + position).
abstract class LocationRepository {
  Future<bool> isServiceEnabled();

  Future<LocationPermission> checkPermission();

  Future<LocationPermission> requestPermission();

  /// Returns the best available position fix.
  Future<Position> getCurrentPosition();

  /// Opens the OS location settings screen.
  Future<bool> openLocationSettings();

  /// Opens the app's own settings screen (for "permanently denied").
  Future<bool> openAppSettings();
}
