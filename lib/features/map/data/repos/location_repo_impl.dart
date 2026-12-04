import 'package:geolocator/geolocator.dart';

import '../../domain/repos/location_repo.dart';
import '../data_sources/local/geolocator_location_remote.dart';

class LocationRepositoryImpl implements LocationRepository {
  final GeolocatorLocationRemote _remote;

  const LocationRepositoryImpl(this._remote);

  @override
  Future<bool> isServiceEnabled() => _remote.isServiceEnabled();

  @override
  Future<LocationPermission> checkPermission() => _remote.checkPermission();

  @override
  Future<LocationPermission> requestPermission() =>
      _remote.requestPermission();

  @override
  Future<Position> getCurrentPosition() => _remote.getCurrentPosition();

  @override
  Future<bool> openLocationSettings() => _remote.openLocationSettings();

  @override
  Future<bool> openAppSettings() => _remote.openAppSettings();
}
