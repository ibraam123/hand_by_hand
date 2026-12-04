/// Place entity shared by the list and map features.
class PlaceEntitiy {
  final String id;
  final String name;
  final String? description;
  final String? category;
  final double lat;
  final double lng;

  const PlaceEntitiy({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.description,
    this.category,
  });
}
