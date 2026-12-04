import 'package:latlong2/latlong.dart';

/// Failures raised by the routing and location services.
sealed class MapFailure {
  const MapFailure();
}

/// No network / timeout while calling the routing API.
class RouteNetworkFailure extends MapFailure {
  const RouteNetworkFailure();
}

/// Routing API responded with an error (rate limit, bad request...).
class RouteApiFailure extends MapFailure {
  final int? statusCode;
  const RouteApiFailure({this.statusCode});
}

/// The routing API knows no path between the two points.
class NoRouteFailure extends MapFailure {
  const NoRouteFailure();
}

/// A malformed response body that could not be parsed.
class RouteParsingFailure extends MapFailure {
  const RouteParsingFailure();
}

/// The user is at an unknown location (no GPS fix / no permission).
class LocationUnavailableFailure extends MapFailure {
  const LocationUnavailableFailure();
}

/// Utility shared by the routing services.
extension LatLngToOrs on LatLng {
  /// ORS expects "lon,lat" pairs.
  String toOrsString() => '$longitude,$latitude';
}
