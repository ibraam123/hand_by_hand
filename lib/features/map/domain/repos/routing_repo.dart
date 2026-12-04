import 'package:latlong2/latlong.dart';

import '../entities/route_info.dart';

/// Contract for a driving-directions provider (OpenRouteService).
abstract class RoutingRepository {
  /// Computes a driving route between [start] and [end].
  ///
  /// Throws one of the `MapFailure` subtypes on failure.
  Future<RouteInfo> getDrivingRoute({
    required LatLng start,
    required LatLng end,
  });

  /// Aborts the in-flight request, if any. The pending [getDrivingRoute]
  /// future completes with [RouteNetworkFailure].
  void cancelInFlight();
}
