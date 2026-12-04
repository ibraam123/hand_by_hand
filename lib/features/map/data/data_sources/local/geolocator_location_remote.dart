import 'package:geolocator/geolocator.dart';

import 'package:hand_by_hand/features/map/domain/repos/location_repo.dart';

/// Geolocator-backed implementation of [LocationRepository].
class GeolocatorLocationRemote implements LocationRepository {
  const GeolocatorLocationRemote();

  @override
  Future<bool> isServiceEnabled() => Geolocator.isLocationServiceEnabled();

  @override
  Future<LocationPermission> checkPermission() =>
      Geolocator.checkPermission();

  @override
  Future<LocationPermission> requestPermission() =>
      Geolocator.requestPermission();

  @override
  Future<Position> getCurrentPosition() {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  @override
  Future<bool> openLocationSettings() =>
      Geolocator.openLocationSettings();

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();
}
