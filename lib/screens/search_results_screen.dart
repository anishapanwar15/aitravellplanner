import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/flight.dart';
import '../models/hotel.dart';
import '../models/place.dart';
import '../models/restaurant.dart';
import '../services/api_service.dart';
import '../services/weather_service.dart';
import '../widgets/custom_card.dart';
import '../widgets/map_view.dart';
import 'hotel_details_screen.dart';
import 'restaurant_details_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  final String destination;
  const SearchResultsScreen({super.key, required this.destination});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ApiService _apiService = ApiService();
  final WeatherService _weatherService = WeatherService();

  late Future<List<Flight>> _flightsFuture;
  late Future<List<Hotel>> _hotelsFuture;
  late Future<List<Place>> _placesFuture;
  late Future<List<Restaurant>> _restaurantsFuture;
  late Future<Map<String, dynamic>> _weatherFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _flightsFuture = _apiService.searchFlights('Home', widget.destination);
    _hotelsFuture = _apiService.searchHotels(widget.destination);
    _placesFuture = _apiService.searchPlaces(widget.destination);
    _restaurantsFuture = _apiService.searchRestaurants(widget.destination);
    _weatherFuture = _weatherService.getWeather(widget.destination);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _openMap(double lat, double lng, String title) {
    if (lat == 0.0 && lng == 0.0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location coordinates not available.')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MapView(
          position: LatLng(lat, lng),
          title: title,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.destination, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
            FutureBuilder<Map<String, dynamic>>(
              future: _weatherFuture,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  return Text(
                    '${snapshot.data!['condition']}, ${snapshot.data!['temp']}°C',
                    style: const TextStyle(fontSize: 14, color: Colors.indigo, fontWeight: FontWeight.w500),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: theme.colorScheme.primary,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Flights', icon: Icon(Icons.flight)),
            Tab(text: 'Hotels', icon: Icon(Icons.hotel)),
            Tab(text: 'Places', icon: Icon(Icons.place)),
            Tab(text: 'Food Courts', icon: Icon(Icons.restaurant)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFlightsList(),
          _buildHotelsList(),
          _buildPlacesList(),
          _buildFoodList(),
        ],
      ),
    );
  }

  Widget _buildFlightsList() {
    return FutureBuilder<List<Flight>>(
      future: _flightsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No flights found'));
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final flight = snapshot.data![index];
            return Container(
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.blueAccent.withAlpha(20),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.airplanemode_active, color: Colors.blueAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(flight.airline, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                          ],
                        ),
                        Text('\$${flight.price.toStringAsFixed(0)}', style: const TextStyle(fontSize: 18, color: Colors.black87, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _flightStop('HOME', '10:00 AM'),
                            const Column(
                              children: [
                                Text('8h 30m', style: TextStyle(color: Colors.grey, fontSize: 10)),
                                SizedBox(height: 5),
                                Icon(Icons.swap_horiz, color: Colors.blueAccent),
                                SizedBox(height: 5),
                                Text('Non-stop', style: TextStyle(color: Colors.green, fontSize: 10, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            _flightStop(widget.destination.toUpperCase(), '06:30 PM'),
                          ],
                        ),
                        const SizedBox(height: 25),
                        ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/seats', arguments: flight.airline),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blueAccent,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(double.infinity, 45),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: const Text('View Available Seats', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _flightStop(String code, String time) {
    return Column(
      children: [
        Text(code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(time, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildHotelsList() {
    return FutureBuilder<List<Hotel>>(
      future: _hotelsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No hotels found'));
        return ListView.builder(
          padding: const EdgeInsets.only(top: 10),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final hotel = snapshot.data![index];
            return CustomCard(
              padding: EdgeInsets.zero,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HotelDetailsScreen(hotel: hotel))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: CachedNetworkImage(
                          imageUrl: hotel.imageUrl,
                          height: 180,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(color: Colors.grey[200], height: 180, width: double.infinity),
                          errorWidget: (context, url, error) => Container(color: Colors.grey[200], height: 180, width: double.infinity, child: const Icon(Icons.error)),
                        ),
                      ),
                      Positioned(
                        top: 10, right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.orange, size: 16),
                              Text(' ${hotel.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(hotel.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            const Icon(Icons.location_on, size: 14, color: Colors.grey),
                            const SizedBox(width: 4),
                            Expanded(child: Text(hotel.address, style: const TextStyle(color: Colors.grey))),
                          ],
                        ),
                        const Divider(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('\$${hotel.pricePerNight.toStringAsFixed(0)}/night', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo)),
                            IconButton(icon: const Icon(Icons.map_outlined, color: Colors.indigo), onPressed: () => _openMap(hotel.lat, hotel.lng, hotel.name)),
                            ElevatedButton(
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => HotelDetailsScreen(hotel: hotel))),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              child: const Text('View Rooms'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildPlacesList() {
    return FutureBuilder<List<Place>>(
      future: _placesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No places found'));
        return ListView.builder(
          padding: const EdgeInsets.only(top: 10),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final place = snapshot.data![index];
            return CustomCard(
              padding: EdgeInsets.zero,
              onTap: () => _openMap(place.lat, place.lng, place.name),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: place.imageUrl,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: Colors.grey[200], height: 200, width: double.infinity),
                      errorWidget: (context, url, error) => Container(color: Colors.grey[200], height: 200, width: double.infinity, child: const Icon(Icons.error)),
                    ),
                  ),
                  if (place.mapImageUrl != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Location Map', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                            const SizedBox(height: 5),
                            CachedNetworkImage(
                              imageUrl: place.mapImageUrl!,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ],
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(place.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                            const Icon(Icons.map_outlined, color: Colors.indigo),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(place.description, style: TextStyle(color: Colors.grey[700], height: 1.4)),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.indigo[50], borderRadius: BorderRadius.circular(8)),
                                child: Row(
                                  children: [
                                    const Icon(Icons.location_on, size: 16, color: Colors.indigo),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(place.address, style: const TextStyle(fontSize: 12, color: Colors.indigo))),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            ElevatedButton.icon(
                              onPressed: () => _openMap(place.lat, place.lng, place.name),
                              icon: const Icon(Icons.map, size: 16),
                              label: const Text('Map'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, padding: const EdgeInsets.symmetric(horizontal: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFoodList() {
    return FutureBuilder<List<Restaurant>>(
      future: _restaurantsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No restaurants found'));
        return ListView.builder(
          padding: const EdgeInsets.only(top: 10),
          itemCount: snapshot.data!.length,
          itemBuilder: (context, index) {
            final restaurant = snapshot.data![index];
            return CustomCard(
              padding: EdgeInsets.zero,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantDetailsScreen(restaurant: restaurant))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: restaurant.imageUrl,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: Colors.grey[200], height: 180, width: double.infinity),
                      errorWidget: (context, url, error) => Container(color: Colors.grey[200], height: 180, width: double.infinity, child: const Icon(Icons.error)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(15.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(restaurant.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis)),
                            Text(restaurant.priceRange, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                          ],
                        ),
                        Text(restaurant.cuisine, style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.orange, size: 20),
                            Text(' ${restaurant.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            const Spacer(),
                            IconButton(icon: const Icon(Icons.map_outlined, color: Colors.indigo), onPressed: () => _openMap(restaurant.lat, restaurant.lng, restaurant.name)),
                            ElevatedButton(
                              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => RestaurantDetailsScreen(restaurant: restaurant))),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              child: const Text('Menu'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
