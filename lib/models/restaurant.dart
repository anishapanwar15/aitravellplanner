class Restaurant {
  final String id;
  final String name;
  final String cuisine;
  final double rating;
  final String imageUrl;
  final String priceRange;
  final String address;
  final String description;
  final List<String> menuItems;
  final double lat;
  final double lng;

  Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.rating,
    required this.imageUrl,
    required this.priceRange,
    required this.address,
    this.description = 'A perfect place to enjoy authentic local and international cuisines.',
    this.menuItems = const ['Signature Dish', 'Classic Appetizer', 'Chef\'s Special Dessert'],
    this.lat = 0.0,
    this.lng = 0.0,
  });
}
