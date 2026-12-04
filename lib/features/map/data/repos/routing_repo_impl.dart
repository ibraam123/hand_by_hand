import 'package:latlong2/latlong.dart';

import '../../domain/entities/route_info.dart';
import '../../domain/repos/routing_repo.dart';
import '../data_sources/remote/ors_routing_remote.dart';

class RoutingRepositoryImpl implements RoutingRepository {
  final OrsRoutingRemote _remote;

  RoutingRepositoryImpl(this._remote);

  @override
  Future<RouteInfo> getDrivingRoute({
    required LatLng start,
    required LatLng end,
  }) {
    return _remote.getDrivingRoute(start: start, end: end);
  }

  @override
  void cancelInFlight() => _remote.cancelInFlight();
}
