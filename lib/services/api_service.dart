import '../models/flight.dart';
import '../models/hotel.dart';
import '../models/place.dart';
import '../models/restaurant.dart';

class ApiService {
  double _getPriceMultiplier(String city) {
    String c = city.toLowerCase();
    if (c == 'tokyo') return 1200.0;
    if (c == 'paris') return 950.0;
    if (c == 'new york') return 800.0;
    if (c == 'singapore') return 700.0;
    if (c == 'south korea') return 750.0;
    return (city.length * 60.0) + 100.0;
  }

  Future<List<Flight>> searchFlights(String from, String to) async {
    await Future.delayed(const Duration(milliseconds: 600));
    double basePrice = _getPriceMultiplier(to);
    return [
      Flight(
        id: 'f1',
        airline: 'Emirates',
        departureCity: from,
        arrivalCity: to,
        departureTime: DateTime.now().add(const Duration(days: 2)),
        arrivalTime: DateTime.now().add(const Duration(days: 2, hours: 12)),
        price: basePrice,
      ),
      Flight(
        id: 'f2',
        airline: 'Qatar Airways',
        departureCity: from,
        arrivalCity: to,
        departureTime: DateTime.now().add(const Duration(days: 3, hours: 2)),
        arrivalTime: DateTime.now().add(const Duration(days: 3, hours: 14)),
        price: basePrice * 0.92,
      ),
    ];
  }

  Future<List<Hotel>> searchHotels(String city) async {
    await Future.delayed(const Duration(milliseconds: 600));
    String c = city.toLowerCase();
    
    if (c == 'paris') {
      return [
        Hotel(
          id: 'h1',
          name: 'Hôtel Ritz Paris',
          imageUrl: 'https://images.unsplash.com/photo-1543967354-28511d334863?w=800',
          rating: 5.0,
          pricePerNight: 1200.0,
          address: '15 Place Vendôme, 75001 Paris',
          lat: 48.8681, lng: 2.3294,
          rooms: [
            HotelRoom(name: 'Superior Room', imageUrl: 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=400'),
            HotelRoom(name: 'Deluxe Suite', imageUrl: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=400'),
          ],
        ),
        Hotel(
          id: 'h2',
          name: 'Pullman Paris Tour Eiffel',
          imageUrl: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800',
          rating: 4.5,
          pricePerNight: 450.0,
          address: '18 Avenue De Suffren, 75015 Paris',
          lat: 48.8556, lng: 2.2931,
          rooms: [
            HotelRoom(name: 'Classic Room', imageUrl: 'https://images.unsplash.com/photo-1566665797739-1674de7a421a?w=400'),
            HotelRoom(name: 'Eiffel Tower View Room', imageUrl: 'https://images.unsplash.com/photo-1596394516093-501ba68a0ba6?w=400'),
          ],
        ),
      ];
    } else if (c == 'tokyo') {
      return [
        Hotel(
          id: 'h1',
          name: 'Park Hyatt Tokyo',
          imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=800',
          rating: 4.9,
          pricePerNight: 800.0,
          address: '3-7-1-2 Nishi-Shinjuku, Shinjuku',
          lat: 35.6848, lng: 139.6917,
          rooms: [
            HotelRoom(name: 'Park Double', imageUrl: 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=400'),
            HotelRoom(name: 'Governors Suite', imageUrl: 'https://images.unsplash.com/photo-1591088398332-8a7791972843?w=400'),
          ],
        ),
      ];
    } else if (c == 'singapore') {
      return [
        Hotel(
          id: 's1',
          name: 'Marina Bay Sands',
          imageUrl: 'https://images.unsplash.com/photo-1549294413-26f195200c16?w=1000',
          rating: 5.0,
          pricePerNight: 650.0,
          address: '10 Bayfront Ave, Singapore',
          lat: 1.2847, lng: 103.8610,
          rooms: [
            HotelRoom(name: 'Sands Premier Room', imageUrl: 'https://images.unsplash.com/photo-1596394516093-501ba68a0ba6?w=400'),
          ],
        ),
        Hotel(
          id: 's2',
          name: 'Raffles Hotel Singapore',
          imageUrl: 'https://images.unsplash.com/photo-1596422846543-b5c641617939?w=1000',
          rating: 4.9,
          pricePerNight: 800.0,
          address: '1 Beach Rd, Singapore',
          lat: 1.2949, lng: 103.8543,
          rooms: [
            HotelRoom(name: 'Courtyard Suite', imageUrl: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=400'),
          ],
        ),
      ];
    } else {
      return [
        Hotel(
          id: 'h1',
          name: 'The Plaza New York',
          imageUrl: 'https://images.unsplash.com/photo-1496417263034-38ec4f0b665a?w=800',
          rating: 4.8,
          pricePerNight: 900.0,
          address: '768 5th Ave, New York, NY 10019',
          lat: 40.7644, lng: -73.9744,
          rooms: [
            HotelRoom(name: 'Plaza King Room', imageUrl: 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=400'),
            HotelRoom(name: 'Royal Suite', imageUrl: 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=400'),
          ],
        ),
      ];
    }
  }

  Future<List<Place>> searchPlaces(String city) async {
    await Future.delayed(const Duration(milliseconds: 600));
    String c = city.toLowerCase();

    if (c == 'paris') {
      return [
        Place(
          id: 'p1',
          name: 'Eiffel Tower',
          description: 'Iconic iron tower, the symbol of France.',
          imageUrl: 'https://images.unsplash.com/photo-1511739001486-6bfe10ce785f?w=800',
          rating: 4.8,
          address: 'Champ de Mars, 5 Av. Anatole France',
          lat: 48.8584, lng: 2.2945,
          mapImageUrl: 'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=800',
        ),
        Place(
          id: 'p2',
          name: 'Louvre Museum',
          description: 'The world\'s largest art museum and a historic monument.',
          imageUrl: 'https://images.unsplash.com/photo-1499856871958-5b9627545d1a?w=800',
          rating: 4.7,
          address: 'Rue de Rivoli, 75001 Paris',
          lat: 48.8606, lng: 2.3376,
          mapImageUrl: 'https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?w=800',
        ),
      ];
    } else if (c == 'tokyo') {
      return [
        Place(
          id: 'p1',
          name: 'Senso-ji Temple',
          description: 'Tokyo\'s oldest and most significant Buddhist temple.',
          imageUrl: 'https://images.unsplash.com/photo-1493976040374-85c8e12f0c0e?w=800',
          rating: 4.8,
          address: '2-3-1 Asakusa, Taito City',
          lat: 35.7148, lng: 139.7967,
          mapImageUrl: 'https://images.unsplash.com/photo-1501594907352-04cda38ebc29?w=800',
        ),
      ];
    } else if (c == 'singapore') {
      return [
        Place(
          id: 's1',
          name: 'Gardens by the Bay',
          description: 'Enormous, colorful, futuristic park with huge tree-like structures.',
          imageUrl: 'https://images.unsplash.com/photo-1552518333493-523ac2914101?w=1000',
          rating: 4.8,
          address: '18 Marina Gardens Dr, Singapore',
          lat: 1.2815, lng: 103.8636,
          mapImageUrl: 'https://images.unsplash.com/photo-1524661135-423995f22d0b?w=800',
        ),
        Place(
          id: 's2',
          name: 'Merlion Park',
          description: 'Famous Singapore landmark featuring the Merlion statue.',
          imageUrl: 'https://images.unsplash.com/photo-1563911302283-d2bc129e7570?w=1000',
          rating: 4.6,
          address: 'One Fullerton, Singapore',
          lat: 1.2868, lng: 103.8545,
          mapImageUrl: 'https://images.unsplash.com/photo-1526778548025-fa2f459cd5c1?w=800',
        ),
      ];
    } else {
      return [
        Place(
          id: 'p1',
          name: 'Statue of Liberty',
          description: 'Colossal neoclassical sculpture on Liberty Island.',
          imageUrl: 'https://images.unsplash.com/photo-1508804185872-d7badad00f7d?w=800',
          rating: 4.7,
          address: 'New York, NY 10004',
          lat: 40.6892, lng: -74.0445,
          mapImageUrl: 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?w=800',
        ),
      ];
    }
  }

  Future<List<Restaurant>> searchRestaurants(String city) async {
    await Future.delayed(const Duration(milliseconds: 600));
    String c = city.toLowerCase();
    if (c == 'paris') {
      return [
        Restaurant(
          id: 'r1',
          name: 'Le Jules Verne',
          cuisine: 'French Fine Dining',
          rating: 4.9,
          imageUrl: 'https://images.unsplash.com/photo-1551632436-cbf8dd35adfa?w=800',
          priceRange: '\$\$\$\$',
          address: 'Eiffel Tower, 2nd Floor',
          lat: 48.8584, lng: 2.2945,
        ),
        Restaurant(
          id: 'r2',
          name: 'L\'As du Fallafel',
          cuisine: 'Middle Eastern',
          rating: 4.7,
          imageUrl: 'https://images.unsplash.com/photo-1541544741938-0af808871cc0?w=800',
          priceRange: '\$',
          address: '34 Rue des Rosiers, 75004 Paris',
          lat: 48.8575, lng: 2.3591,
        ),
      ];
    } else if (c == 'tokyo') {
      return [
        Restaurant(
          id: 'r1',
          name: 'Sukiyabashi Jiro',
          cuisine: 'Sushi',
          rating: 5.0,
          imageUrl: 'https://images.unsplash.com/photo-1579871494447-9811cf80d66c?w=800',
          priceRange: '\$\$\$\$',
          address: 'Ginza, Tokyo',
          lat: 35.6722, lng: 139.7633,
        ),
        Restaurant(
          id: 'r2',
          name: 'Ichiran Ramen',
          cuisine: 'Ramen',
          rating: 4.8,
          imageUrl: 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800',
          priceRange: '\$\$',
          address: 'Shibuya, Tokyo',
          lat: 35.6617, lng: 139.7016,
        ),
      ];
    } else if (c == 'singapore') {
      return [
        Restaurant(
          id: 'rs1',
          name: 'Newton Food Centre',
          cuisine: 'Street Food',
          rating: 4.6,
          imageUrl: 'https://images.unsplash.com/photo-1541544741938-0af808871cc0?w=1000',
          priceRange: '\$',
          address: '500 Clemenceau Ave N, Singapore',
          lat: 1.3120, lng: 103.8392,
        ),
        Restaurant(
          id: 'rs2',
          name: 'Jumbo Seafood',
          cuisine: 'Seafood',
          rating: 4.7,
          imageUrl: 'https://images.unsplash.com/photo-1559737558-2f5a35f4523b?w=1000',
          priceRange: '\$\$\$',
          address: '20 Upper Circular Rd, Singapore',
          lat: 1.2891, lng: 103.8471,
        ),
      ];
    } else {
      return [
        Restaurant(
          id: 'r1',
          name: 'Katz\'s Delicatessen',
          cuisine: 'Jewish Deli',
          rating: 4.7,
          imageUrl: 'https://images.unsplash.com/photo-1541544741938-0af808871cc0?w=800',
          priceRange: '\$\$\$',
          address: '205 E Houston St, NY',
          lat: 40.7222, lng: -73.9875,
        ),
        Restaurant(
          id: 'r2',
          name: 'Shake Shack',
          cuisine: 'Burgers',
          rating: 4.5,
          imageUrl: 'https://images.unsplash.com/photo-1550547660-d9450f859349?w=800',
          priceRange: '\$',
          address: 'Madison Square Park, NY',
          lat: 40.7414, lng: -73.9882,
        ),
      ];
    }
  }
}
