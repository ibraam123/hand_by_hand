import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'package:hand_by_hand/core/config/app_config.dart';
import 'package:hand_by_hand/features/map/domain/entities/failures.dart';
import 'package:hand_by_hand/features/map/domain/entities/route_info.dart';

/// Parses an OpenRouteService directions/geojson response body.
/// Public and pure so it is directly unit-testable.
RouteInfo parseOrsGeojson(String body) {
  final dynamic decoded = jsonDecode(body);
  if (decoded is! Map<String, dynamic>) {
    throw const RouteParsingFailure();
  }
  final features = decoded['features'];
  if (features is! List || features.isEmpty) {
    throw const NoRouteFailure();
  }
  final feature = features.first;
  if (feature is! Map<String, dynamic>) {
    throw const RouteParsingFailure();
  }

  final geometry = feature['geometry'];
  final coordinates = geometry is Map<String, dynamic>
      ? geometry['coordinates']
      : null;
  if (coordinates is! List || coordinates.isEmpty) {
    throw const RouteParsingFailure();
  }

  final points = <LatLng>[];
  for (final coord in coordinates) {
    if (coord is List && coord.length >= 2) {
      final lon = (coord[0] as num).toDouble();
      final lat = (coord[1] as num).toDouble();
      points.add(LatLng(lat, lon));
    }
  }
  if (points.length < 2) {
    throw const RouteParsingFailure();
  }

  double distance = 0;
  double duration = 0;
  final properties = feature['properties'];
  if (properties is Map<String, dynamic>) {
    final summary = properties['summary'];
    if (summary is Map<String, dynamic>) {
      distance = (summary['distance'] as num?)?.toDouble() ?? 0;
      duration = (summary['duration'] as num?)?.toDouble() ?? 0;
    } else {
      final segments = properties['segments'];
      if (segments is List) {
        for (final seg in segments) {
          if (seg is Map<String, dynamic>) {
            distance += (seg['distance'] as num?)?.toDouble() ?? 0;
            duration += (seg['duration'] as num?)?.toDouble() ?? 0;
          }
        }
      }
    }
  }

  return RouteInfo(
    points: points,
    distanceMeters: distance,
    durationSeconds: duration,
  );
}

/// OpenRouteService directions client (driving-car profile).
class OrsRoutingRemote {
  static const String _endpoint =
      'https://api.openrouteservice.org/v2/directions/driving-car';

  static const Duration _timeout = Duration(seconds: 15);

  final String _apiKey;
  final http.Client Function() _clientFactory;
  http.Client _client;

  /// [clientFactory] is injectable for tests; defaults to a real client.
  OrsRoutingRemote({
    String? apiKey,
    http.Client Function()? clientFactory,
  })  : _apiKey = apiKey ?? AppConfig.openRouteServiceApiKey,
        _clientFactory = clientFactory ?? http.Client.new,
        _client = (clientFactory ?? http.Client.new)();

  /// Computes a driving route. [start]/[end] are WGS84 positions.
  Future<RouteInfo> getDrivingRoute({
    required LatLng start,
    required LatLng end,
  }) async {
    final client = _client;
    final uri = Uri.parse(_endpoint).replace(
      queryParameters: {
        'start': start.toOrsString(),
        'end': end.toOrsString(),
      },
    );

    final http.Response response;
    try {
      response = await client
          .get(
            uri,
            headers: {
              'Authorization': _apiKey,
              'Accept': 'application/geo+json',
            },
          )
          .timeout(_timeout);
    } on TimeoutException {
      throw const RouteNetworkFailure();
    } on http.ClientException {
      // Network error or the client was closed to cancel the request.
      throw const RouteNetworkFailure();
    }

    if (response.statusCode == 200) {
      return parseOrsGeojson(response.body);
    }

    if (response.statusCode == 404) {
      throw const NoRouteFailure();
    }
    throw RouteApiFailure(statusCode: response.statusCode);
  }

  /// Closes the underlying client, aborting any in-flight request. A fresh
  /// client is created for the next call.
  void cancelInFlight() {
    try {
      _client.close();
    } finally {
      _client = _clientFactory();
    }
  }
}
