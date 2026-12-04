import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../accessible_places/domain/entities/place_entitiy.dart';
import '../../../accessible_places/domain/repos/place_repo.dart';
import '../../domain/entities/failures.dart';
import '../../domain/entities/route_info.dart';
import '../../domain/repos/location_repo.dart';
import '../../domain/repos/routing_repo.dart';
import 'map_state.dart';

class MapCubit extends Cubit<MapState> {
  MapCubit({
    required PlaceRepository placeRepository,
    required RoutingRepository routingRepository,
    required LocationRepository locationRepository,
  })  : _placeRepository = placeRepository,
        _routingRepository = routingRepository,
        _locationRepository = locationRepository,
        super(const MapState());

  final PlaceRepository _placeRepository;
  final RoutingRepository _routingRepository;
  final LocationRepository _locationRepository;

  /// Increments on every new route request; stale async results are
  /// silently dropped.
  int _routeRequestId = 0;

  /// Debounce generation counter: bumping it invalidates pending
  /// debounce waits from earlier taps.
  int _debounceId = 0;

  /// Recently computed routes, keyed by "placeId@rounded start".
  /// Keeps the app within OpenRouteService usage limits on repeated taps.
  static const int _maxCachedRoutes = 20;
  final Map<String, RouteInfo> _routeCache = {};

  /// Entry point, called once when the map screen appears.
  Future<void> start() async {
    unawaited(_loadPlaces());
    unawaited(initLocation());
  }

  Future<void> _loadPlaces() async {
    // Paged, bounded query: one page of up to 100 documents.
    try {
      final places = await _placeRepository.getPlaces(
        langCode: 'en',
        limit: 100,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          places: places,
          placesStatus:
              places.isEmpty ? PlacesStatus.empty : PlacesStatus.loaded,
        ),
      );
    } catch (_) {
      if (isClosed) return;
      emit(state.copyWith(placesStatus: PlacesStatus.error));
    }
  }

  Future<void> retryLoadPlaces() => _loadPlaces();

  /// Checks services + permission, then grabs a position fix.
  Future<void> initLocation() async {
    final enabled = await _locationRepository.isServiceEnabled();
    if (!enabled) {
      if (isClosed) return;
      emit(state.copyWith(locationStatus: LocationStatus.servicesDisabled));
      return;
    }

    var permission = await _locationRepository.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _locationRepository.requestPermission();
    }

    if (isClosed) return;
    switch (permission) {
      case LocationPermission.denied:
        emit(state.copyWith(locationStatus: LocationStatus.permissionDenied));
        return;
      case LocationPermission.deniedForever:
        emit(
          state.copyWith(locationStatus: LocationStatus.permissionDeniedForever),
        );
        return;
      case LocationPermission.whileInUse:
      case LocationPermission.always:
        emit(state.copyWith(locationStatus: LocationStatus.granted));
        await _refreshPosition();
        return;
      case LocationPermission.unableToDetermine:
        emit(state.copyWith(locationStatus: LocationStatus.permissionDenied));
        return;
    }
  }

  /// Re-runs the whole location flow (settings return / retry button).
  /// Resets the status first so the UI always sees a fresh transition,
  /// even when the outcome is unchanged.
  Future<void> retryLocation() async {
    if (isClosed) return;
    emit(state.copyWith(locationStatus: LocationStatus.unknown));
    await initLocation();
  }

  /// Opens the device location settings screen.
  Future<bool> openDeviceLocationSettings() =>
      _locationRepository.openLocationSettings();

  /// Opens this app's settings screen (permission permanently denied).
  Future<bool> openTheAppSettings() =>
      _locationRepository.openAppSettings();

  /// Gets a fresh position fix (also used by the "my location" button).
  Future<void> _refreshPosition() async {
    try {
      final position = await _locationRepository.getCurrentPosition();
      if (isClosed) return;
      emit(state.copyWith(position: position));
    } catch (_) {
      // Position fix failed; the map simply keeps the previous state.
    }
  }

  Future<void> centerOnMyLocation() async {
    if (state.locationStatus != LocationStatus.granted) {
      await initLocation();
      if (state.locationStatus != LocationStatus.granted) return;
    }
    await _refreshPosition();
  }

  /// Tapping a place marker: route from the user's position to [place].
  Future<void> selectPlace(PlaceEntitiy place) async {
    // Tapping the already-routed place does nothing (no extra API call).
    if (state.selectedPlace?.id == place.id &&
        state.routeStatus == RouteStatus.loaded) {
      return;
    }

    _debounceId++;
    _routingRepository.cancelInFlight();
    final requestId = ++_routeRequestId;

    if (isClosed) return;
    emit(
      state.copyWith(
        selectedPlace: place,
        routeStatus: RouteStatus.loading,
        clearRoute: true,
      ),
    );

    // Debounce: a rapid tap on a different place within this window
    // never fires a network request for this one.
    final fired = await _debounce(const Duration(milliseconds: 250));
    if (!fired || requestId != _routeRequestId || isClosed) return;

    Position? pos = state.position;
    if (pos == null) {
      if (state.locationStatus != LocationStatus.granted) {
        await initLocation();
        if (isClosed || requestId != _routeRequestId) return;
        if (state.locationStatus != LocationStatus.granted) {
          emit(
            state.copyWith(routeStatus: RouteStatus.locationUnavailable),
          );
          return;
        }
      }
      try {
        pos = await _locationRepository.getCurrentPosition();
        if (isClosed || requestId != _routeRequestId) return;
        emit(state.copyWith(position: pos));
      } catch (_) {
        if (isClosed || requestId != _routeRequestId) return;
        emit(state.copyWith(routeStatus: RouteStatus.locationUnavailable));
        return;
      }
    }

    final start = LatLng(pos.latitude, pos.longitude);
    final end = LatLng(place.lat, place.lng);
    final cacheKey =
        '${place.id}@${start.latitude.toStringAsFixed(3)},'
        '${start.longitude.toStringAsFixed(3)}';
    final cached = _routeCache[cacheKey];
    if (cached != null) {
      if (isClosed || requestId != _routeRequestId) return;
      emit(
        state.copyWith(route: cached, routeStatus: RouteStatus.loaded),
      );
      return;
    }

    try {
      final route = await _routingRepository.getDrivingRoute(
        start: start,
        end: end,
      );
      if (_routeCache.length >= _maxCachedRoutes) _routeCache.clear();
      _routeCache[cacheKey] = route;

      if (isClosed || requestId != _routeRequestId) return;
      emit(state.copyWith(route: route, routeStatus: RouteStatus.loaded));
    } on MapFailure catch (failure) {
      if (isClosed || requestId != _routeRequestId) return;
      emit(state.copyWith(routeStatus: _statusFromFailure(failure)));
    }
  }

  /// Re-runs the routing for the currently selected place.
  Future<void> retryRoute() async {
    final place = state.selectedPlace;
    if (place == null) return;
    _routeCache.clear();
    // Reset selection so [selectPlace] does not short-circuit.
    emit(
      state.copyWith(
        routeStatus: RouteStatus.idle,
        clearRoute: true,
        clearSelectedPlace: true,
      ),
    );
    await selectPlace(place);
  }

  void clearRoute() {
    _debounceId++;
    _routingRepository.cancelInFlight();
    _routeRequestId++;
    emit(
      state.copyWith(
        routeStatus: RouteStatus.idle,
        clearRoute: true,
        clearSelectedPlace: true,
      ),
    );
  }

  Future<bool> _debounce(Duration duration) {
    final id = _debounceId;
    return Future<bool>.delayed(
      duration,
      () => id == _debounceId,
    );
  }

  RouteStatus _statusFromFailure(MapFailure failure) {
    return switch (failure) {
      NoRouteFailure() => RouteStatus.noRoute,
      LocationUnavailableFailure() => RouteStatus.locationUnavailable,
      RouteNetworkFailure() => RouteStatus.networkError,
      RouteApiFailure() || RouteParsingFailure() => RouteStatus.apiError,
    };
  }

  @override
  Future<void> close() {
    _debounceId++;
    _routingRepository.cancelInFlight();
    return super.close();
  }
}
