class Place {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double rating;
  final String address;
  final double lat;
  final double lng;
  final String? mapImageUrl;

  Place({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.address,
    this.lat = 0.0,
    this.lng = 0.0,
    this.mapImageUrl,
  });
}
