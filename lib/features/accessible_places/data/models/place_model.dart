import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hand_by_hand/features/accessible_places/domain/entities/place_entitiy.dart';

/// Firestore document shape (collection "places"):
///   name: string
///   description: string (optional)
///   location: GeoPoint
///   category: string (optional)
///
/// Legacy documents (collection "accessible_location") used flat
/// lat/lng/type fields; [fromFirestore] still understands them so a
/// staggered migration does not break the app.
class PlaceModel extends PlaceEntitiy {
  final DocumentSnapshot? snapshot;

  PlaceModel({
    required super.id,
    required super.name,
    required super.lat,
    required super.lng,
    super.description,
    super.category,
    this.snapshot,
  });

  factory PlaceModel.fromFirestore(
    Map<String, dynamic> data, {
    DocumentSnapshot? snapshot,
  }) {
    final dynamic location = data['location'];
    final double lat;
    final double lng;
    if (location is GeoPoint) {
      lat = location.latitude;
      lng = location.longitude;
    } else {
      // Legacy flat fields.
      lat = (data['lat'] as num?)?.toDouble() ?? 0;
      lng = (data['lng'] as num?)?.toDouble() ?? 0;
    }

    return PlaceModel(
      id: snapshot?.id ?? (data['id'] as String?) ?? '',
      name: data['name'] as String? ?? '',
      lat: lat,
      lng: lng,
      description: data['description'] as String?,
      category: (data['category'] as String?) ?? (data['type'] as String?),
      snapshot: snapshot,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      if (description != null && description!.isNotEmpty)
        'description': description,
      'location': GeoPoint(lat, lng),
      if (category != null && category!.isNotEmpty) 'category': category,
    };
  }
}
