import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class SmartGeoAssistPage extends StatefulWidget {
  const SmartGeoAssistPage({super.key});

  @override
  State<SmartGeoAssistPage> createState() => _SmartGeoAssistPageState();
}

class _SmartGeoAssistPageState extends State<SmartGeoAssistPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: Text(
          "Smart geo assitant",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 30,
          ),
        ),
      ),
      body: FlutterMap(
          options: MapOptions(initialCenter: LatLng(33.5731, -7.5898),initialZoom: 12),
          children: [
        TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.example.flutter_smart_application',
        ),
            SimpleAttributionWidget(source: Text("OpenStreetMap Contributors"))
      ]),
    );
  }
}
