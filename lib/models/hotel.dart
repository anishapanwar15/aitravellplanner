class HotelRoom {
  final String name;
  final String imageUrl;

  HotelRoom({required this.name, required this.imageUrl});
}

class Hotel {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final double pricePerNight;
  final String address;
  final String description;
  final List<HotelRoom> rooms;
  final double lat;
  final double lng;

  Hotel({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.pricePerNight,
    required this.address,
    this.description = 'Experience luxury and comfort at its finest.',
    required this.rooms,
    this.lat = 0.0,
    this.lng = 0.0,
  });
}
