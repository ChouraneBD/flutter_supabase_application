import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/geo_place.dart';

class SmartGeoAssistPage extends StatefulWidget {
  const SmartGeoAssistPage({super.key});

  @override
  State<SmartGeoAssistPage> createState() => _SmartGeoAssistPageState();
}

class _SmartGeoAssistPageState extends State<SmartGeoAssistPage> {
  final List<GeoPlace> places = demoPlaces;
  GeoPlace? selectedPlace;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: const Text(
          "Smart geo assitant",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: FlutterMap(
              options: const MapOptions(
                initialCenter: LatLng(33.5731, -7.5898),
                initialZoom: 12,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.flutter_smart_application',
                ),
                MarkerLayer(
                  markers: places.map((place) {
                    final isSelected = selectedPlace?.id == place.id;
                    return Marker(
                      point: LatLng(place.lat, place.lon),
                      width: 44,
                      height: 44,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedPlace = place;
                          });
                        },
                        child: Icon(
                          Icons.location_pin,
                          size: isSelected ? 44 : 36,
                          color: isSelected ? Colors.purple : Colors.red,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SimpleAttributionWidget(
                  source: Text("OpenStreetMap Contributors"),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: selectedPlace == null
                ? const Text(
              "Sélectionnez un marqueur sur la carte pour voir les détails du lieu.",
              style: TextStyle(fontSize: 15, color: Colors.black54),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      selectedPlace!.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple,
                      ),
                    ),
                    Chip(
                      label: Text(selectedPlace!.type),
                      backgroundColor: Colors.purple.shade50,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  selectedPlace!.description,
                  style: const TextStyle(fontSize: 15),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
