import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  LatLng _currentPosition = LatLng(-1.286389, 36.817223);
  final List<Map<String, dynamic>> _markerData = [];

  String apiUrl = "http://192.168.1.2:3000/reports";
  String authToken = "";

  // Icons by disaster type
  final Map<String, IconData> disasterIcons = {
    "Flood": Icons.water,
    "Fire": Icons.local_fire_department,
    "Accident": Icons.traffic,
    "Earthquake": Icons.landscape,
    "Other": Icons.warning,
  };

  final Map<String, Color> disasterColors = {
    "Flood": Colors.blue,
    "Fire": Colors.red,
    "Accident": Colors.orange,
    "Earthquake": Colors.purple,
    "Other": Colors.grey,
  };


  @override
  void initState() {
    super.initState();
    _loadAuthToken();
    _requestLocation();
  }

  Future<void> _loadAuthToken() async {
    final prefs = await SharedPreferences.getInstance();
    authToken = prefs.getString("jwt_token") ?? '';
    await _fetchReports();
  }

  Future<void> _requestLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always) {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);

      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);

        _markerData.add({
          "type": "You",
          "description": "Your current location",
          "latLng": _currentPosition,
          "color": Colors.green,
          "icon": Icons.person_pin_circle,
        });

        _mapController.move(_currentPosition, 15);
      });
    }
  }

  Future<void> _fetchReports() async {
    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {'Authorization': 'Bearer $authToken'},
      );

      if (response.statusCode == 200) {
        final reports = json.decode(response.body)['reports'];
        setState(() {
          for (var report in reports) {
            if (report['latitude'] != null && report['longitude'] != null) {
              _markerData.add({
                "type": report['disaster_type'] ?? "Other",
                "description": report['title'] ?? "No title",
                "latLng": LatLng(
                  double.tryParse(report['latitude'].toString()) ?? 0.0,
                  double.tryParse(report['longitude'].toString()) ?? 0.0,
                ),
                "reportData": report,
                "color": disasterColors[report['disaster_type']] ?? Colors.grey,
                "icon": disasterIcons[report['disaster_type']] ?? Icons.warning,
              });
            }
          }
        });
      } else {
        print("Failed to fetch reports: ${response.statusCode}");
      }
    } catch (e) {
      print("Error fetching reports: $e");
    }
  }

  void _showMarkerInfo(Map<String, dynamic> marker) {
    final report = marker['reportData'];
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              marker['type'],
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: marker['color'],
              ),
            ),
            const SizedBox(height: 8),
            if (report != null) ...[
              Text(
                report['title'] ?? "",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                report['description'] ?? "",
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 4),
              Text(
                "Reported by: ${report['username'] ?? "Anonymous"}",
                style: const TextStyle(color: Colors.white70, fontStyle: FontStyle.italic),
              ),
              const SizedBox(height: 4),
              if (report['photo_url'] != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      "http://192.168.1.2:3000${report['photo_url']}",
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                "Upvotes: ${report['upvotes'] ?? 0}, Downvotes: ${report['downvotes'] ?? 0}",
                style: const TextStyle(color: Colors.white70),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                  backgroundColor: marker['color'],
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
              child: const Text("Close",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Marker> _buildMarkers() {
    return _markerData.map((marker) {
      return Marker(
        point: marker['latLng'],
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showMarkerInfo(marker),
          child: Icon(marker['icon'], color: marker['color'], size: 40),
        ),
      );
    }).toList();
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xAA121212),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: disasterIcons.entries
            .map(
              (e) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(e.value, color: disasterColors[e.key] ?? Colors.grey, size: 20),
              const SizedBox(width: 8),
              Text(e.key, style: const TextStyle(color: Colors.white)),
            ],
          ),
        )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition,
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.crowdguard',
              ),
              MarkerLayer(markers: _buildMarkers()),
            ],
          ),
          Positioned(
            top: 40,
            right: 16,
            child: _buildLegend(),
          ),
        ],
      ),
    );
  }
}
