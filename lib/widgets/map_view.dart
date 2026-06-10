import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/foundation.dart';

class MapView extends StatelessWidget {
  final LatLng position;
  final String title;

  const MapView({
    super.key,
    required this.position,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Check if running on a platform that supports Google Maps
    final bool isMapSupported = !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: isMapSupported 
        ? GoogleMap(
            initialCameraPosition: CameraPosition(
              target: position,
              zoom: 15.0,
            ),
            markers: {
              Marker(
                markerId: MarkerId(title),
                position: position,
                infoWindow: InfoWindow(title: title),
              ),
            },
          )
        : Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map_outlined, size: 80, color: Colors.indigo),
                  const SizedBox(height: 20),
                  const Text(
                    'Google Maps is not supported on this platform/configuration.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Location: ${position.latitude}, ${position.longitude}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
