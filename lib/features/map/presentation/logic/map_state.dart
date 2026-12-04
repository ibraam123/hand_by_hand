import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

import '../../../accessible_places/domain/entities/place_entitiy.dart';
import '../../domain/entities/route_info.dart';

enum PlacesStatus { loading, loaded, empty, error }

enum LocationStatus {
  unknown,
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
  granted,
}

enum RouteStatus {
  idle,
  loading,
  loaded,
  noRoute,
  networkError,
  apiError,
  locationUnavailable,
}

class MapState extends Equatable {
  final PlacesStatus placesStatus;
  final List<PlaceEntitiy> places;

  final LocationStatus locationStatus;
  final Position? position;

  final PlaceEntitiy? selectedPlace;
  final RouteStatus routeStatus;
  final RouteInfo? route;

  const MapState({
    this.placesStatus = PlacesStatus.loading,
    this.places = const [],
    this.locationStatus = LocationStatus.unknown,
    this.position,
    this.selectedPlace,
    this.routeStatus = RouteStatus.idle,
    this.route,
  });

  MapState copyWith({
    PlacesStatus? placesStatus,
    List<PlaceEntitiy>? places,
    LocationStatus? locationStatus,
    Position? position,
    PlaceEntitiy? selectedPlace,
    bool clearSelectedPlace = false,
    RouteStatus? routeStatus,
    RouteInfo? route,
    bool clearRoute = false,
  }) {
    return MapState(
      placesStatus: placesStatus ?? this.placesStatus,
      places: places ?? this.places,
      locationStatus: locationStatus ?? this.locationStatus,
      position: position ?? this.position,
      selectedPlace:
          clearSelectedPlace ? null : (selectedPlace ?? this.selectedPlace),
      routeStatus: routeStatus ?? this.routeStatus,
      route: clearRoute ? null : (route ?? this.route),
    );
  }

  @override
  List<Object?> get props => [
        placesStatus,
        places,
        locationStatus,
        position,
        selectedPlace,
        routeStatus,
        route,
      ];
}
