import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:hand_by_hand/core/config/app_keys_localization.dart';
import '../../logic/map_cubit.dart';
import '../../logic/map_state.dart';
import '../widgets/map_status_views.dart';
import '../widgets/permission_dialogs.dart';
import '../widgets/place_marker.dart';
import '../widgets/route_bottom_sheet.dart';

/// Full-screen map: OSM tiles, one marker per Firestore place, route line
/// and distance/ETA bottom sheet on marker tap.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with WidgetsBindingObserver {
  final MapController _mapController = MapController();

  /// Fallback center (Cairo) until a position fix or a place is available.
  static const LatLng _fallbackCenter = LatLng(30.0444, 31.2357);

  /// Id of the place whose route bottom sheet is currently shown.
  String? _shownSheetForPlace;

  MapCubit get _cubit => context.read<MapCubit>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _mapController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check services/permission when the user returns from settings.
    if (state == AppLifecycleState.resumed) {
      final locStatus = _cubit.state.locationStatus;
      if (locStatus != LocationStatus.granted) {
        _cubit.retryLocation();
      }
    }
  }

  void _centerOn(LatLng center, {double zoom = 15}) {
    _mapController.move(center, zoom);
  }

  void _fitRoute(MapState state) {
    final route = state.route;
    final position = state.position;
    if (route == null || position == null) return;

    final start = LatLng(position.latitude, position.longitude);
    final destination =
        LatLng(state.selectedPlace!.lat, state.selectedPlace!.lng);
    _mapController.fitCamera(
      CameraFit.coordinates(
        coordinates: [start, ...route.points, destination],
        padding: const EdgeInsets.all(80),
      ),
    );
  }

  void _showRouteSheet(MapState state) {
    final place = state.selectedPlace;
    final route = state.route;
    if (place == null || route == null) return;
    if (_shownSheetForPlace == place.id) return;
    _shownSheetForPlace = place.id;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => RouteBottomSheet(
        place: place,
        route: route,
        onClear: () => _cubit.clearRoute(),
      ),
    ).whenComplete(() {
      if (mounted && _cubit.state.routeStatus != RouteStatus.loaded) {
        _shownSheetForPlace = null;
      }
    });
  }

  void _showRouteError(RouteStatus status) {
    final message = switch (status) {
      RouteStatus.noRoute => MapKeys.noRoute.tr(),
      RouteStatus.networkError => MapKeys.routeError.tr(),
      RouteStatus.apiError => MapKeys.routeApiError.tr(),
      RouteStatus.locationUnavailable => MapKeys.locationUnavailable.tr(),
      _ => MapKeys.routeError.tr(),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: MapKeys.retry.tr(),
            onPressed: () => _cubit.retryRoute(),
          ),
        ),
      );
  }

  void _handleLocationStatus(MapState state) {
    switch (state.locationStatus) {
      case LocationStatus.servicesDisabled:
        showLocationServicesDialog(context);
      case LocationStatus.permissionDenied:
        showPermissionDeniedDialog(context, permanentlyDenied: false);
      case LocationStatus.permissionDeniedForever:
        showPermissionDeniedDialog(context, permanentlyDenied: true);
      case LocationStatus.unknown:
      case LocationStatus.granted:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(MapKeys.title.tr()),
        centerTitle: true,
      ),
      floatingActionButton: Semantics(
        label: MapKeys.myLocation.tr(),
        button: true,
        child: FloatingActionButton(
          tooltip: MapKeys.myLocation.tr(),
          onPressed: () async {
            await _cubit.centerOnMyLocation();
            final position = _cubit.state.position;
            if (mounted && position != null) {
              _centerOn(LatLng(position.latitude, position.longitude));
            }
          },
          child: const Icon(Icons.my_location),
        ),
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<MapCubit, MapState>(
            listenWhen: (previous, current) =>
                previous.locationStatus != current.locationStatus,
            listener: (context, state) => _handleLocationStatus(state),
          ),
          BlocListener<MapCubit, MapState>(
            listenWhen: (previous, current) =>
                previous.position != current.position,
            listener: (context, state) {
              // Center on the user as soon as the first fix arrives and no
              // route is currently being displayed.
              if (state.routeStatus != RouteStatus.loaded &&
                  state.position != null) {
                _centerOn(
                  LatLng(state.position!.latitude, state.position!.longitude),
                );
              }
            },
          ),
          BlocListener<MapCubit, MapState>(
            listenWhen: (previous, current) =>
                previous.routeStatus != current.routeStatus,
            listener: (context, state) {
              switch (state.routeStatus) {
                case RouteStatus.loaded:
                  _fitRoute(state);
                  _showRouteSheet(state);
                case RouteStatus.noRoute:
                case RouteStatus.networkError:
                case RouteStatus.apiError:
                case RouteStatus.locationUnavailable:
                  _shownSheetForPlace = null;
                  _showRouteError(state.routeStatus);
                case RouteStatus.idle:
                case RouteStatus.loading:
                  break;
              }
            },
          ),
        ],
        child: BlocBuilder<MapCubit, MapState>(
          builder: (context, state) {
            return Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: state.position != null
                        ? LatLng(
                            state.position!.latitude,
                            state.position!.longitude,
                          )
                        : _fallbackCenter,
                    onTap: (_, _) => _cubit.clearRoute(),
                    onMapReady: () {
                      final position = state.position;
                      if (position != null) {
                        _centerOn(
                          LatLng(position.latitude, position.longitude),
                        );
                      }
                    },
                  ),
                  children: [
                    TileLayer(
                      // OpenStreetMap tiles — see the OSM tile usage
                      // policy: https://operations.osmfoundation.org/policies/tiles/
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.hand_by_hand',
                    ),
                    if (state.route != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: state.route!.points,
                            color: theme.colorScheme.primary,
                            strokeWidth: 5,
                          ),
                        ],
                      ),
                    if (state.position != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(
                              state.position!.latitude,
                              state.position!.longitude,
                            ),
                            width: 24,
                            height: 24,
                            child: Semantics(
                              label: MapKeys.myLocation.tr(),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 6,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        for (final place in state.places)
                          Marker(
                            point: LatLng(place.lat, place.lng),
                            width: 44,
                            height: 44,
                            child: PlaceMarker(
                              place: place,
                              selected:
                                  state.selectedPlace?.id == place.id,
                              onTap: () => _cubit.selectPlace(place),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),

                // ---- Overlays ----
                if (state.routeStatus == RouteStatus.loading)
                  const Align(
                    alignment: Alignment.topCenter,
                    child: SafeArea(
                      child: Padding(
                        padding: EdgeInsets.only(top: 12),
                        child: RouteCalculatingChip(),
                      ),
                    ),
                  ),
                if (state.routeStatus == RouteStatus.idle &&
                    state.placesStatus == PlacesStatus.loaded)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _HintChip(
                          label: MapKeys.tapMarkerHint.tr(),
                        ),
                      ),
                    ),
                  ),
                switch (state.placesStatus) {
                  PlacesStatus.loading => const PlacesLoadingView(),
                  PlacesStatus.empty => const PlacesEmptyView(),
                  PlacesStatus.error => const PlacesErrorView(),
                  PlacesStatus.loaded => const SizedBox.shrink(),
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HintChip extends StatelessWidget {
  final String label;

  const _HintChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.15), blurRadius: 8),
        ],
      ),
      child: Text(
        label,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface,
        ),
      ),
    );
  }
}
