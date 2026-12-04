import 'package:latlong2/latlong.dart';

/// A computed route between two points (driving-car profile).
class RouteInfo {
  /// Ordered route geometry (polyline points).
  final List<LatLng> points;

  /// Total distance in meters.
  final double distanceMeters;

  /// Total duration in seconds.
  final double durationSeconds;

  const RouteInfo({
    required this.points,
    required this.distanceMeters,
    required this.durationSeconds,
  });
}
