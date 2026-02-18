import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreenCustom extends StatefulWidget {
  const MapScreenCustom({super.key});

  @override
  State<MapScreenCustom> createState() => _MapScreenCustomState();
}

class _MapScreenCustomState extends State<MapScreenCustom> {
  final MapController _mapController = MapController();
  final LatLng _center = LatLng(32.2432, 76.3257); // Dharamshala
  LatLng? _userLocation;
  int? _selectedPinIndex;

  final List<Map<String, dynamic>> _pins = [
    {
      'type': 'help',
      'color': Colors.red,
      'location': LatLng(32.2432, 76.3257),
      'name': 'Anup',
      'title': 'Grocery Shopping',
      'image': 'assets/images/image.jpg',
    },
    {
      'type': 'volunteer',
      'color': Colors.green,
      'location': LatLng(32.2500, 76.3300),
      'name': 'Amit',
      'title': 'Volunteer Available',
      'image': 'assets/images/user.jpg',
    },
    {
      'type': 'skill',
      'color': Colors.blue,
      'location': LatLng(32.2400, 76.3200),
      'name': 'Robert',
      'title': 'Skill Offers',
      'image': 'assets/images/name.jpg',
    },
    // Add more pins as needed
  ];

  void _onPinTap(int index) {
    setState(() {
      _selectedPinIndex = index;
    });
  }

  void _closePopup() {
    setState(() {
      _selectedPinIndex = null;
    });
  }

  void _goToCurrentLocation() {
    // For demo, just center on Dharamshala
    _mapController.move(_center, 13);
  }

  Widget _buildFilterBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildFilterPill('Help Needed', Colors.red),
          const SizedBox(width: 8),
          _buildFilterPill('Volunteer Available', Colors.green),
          const SizedBox(width: 8),
          _buildFilterPill('Skill Offers', Colors.blue),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(Icons.circle, color: color, size: 14),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildPopupCard(Map<String, dynamic> pin) {
    return Align(
      alignment: Alignment.center,
      child: Container(
        margin: const EdgeInsets.only(top: 40),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        width: 260,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: pin['image'] != null ? AssetImage(pin['image']) : null,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(pin['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text(pin['title'], style: const TextStyle(fontSize: 13, color: Colors.black54)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      '/chat-detail',
                      arguments: {
                        'userName': pin['name'],
                        'userAvatar': pin['image'],
                      },
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('Chat'),
                ),
                OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  ),
                  child: const Text('View Full Post'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: 13,
              onTap: (_, __) => _closePopup(),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.careconnect.app',
              ),
              MarkerLayer(
                markers: [
                  for (int i = 0; i < _pins.length; i++)
                    Marker(
                      width: 40,
                      height: 40,
                      point: _pins[i]['location'],
                      child: GestureDetector(
                        onTap: () => _onPinTap(i),
                        child: Icon(Icons.location_on, color: _pins[i]['color'], size: 36),
                      ),
                    ),
                ],
              ),
            ],
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildFilterBar(),
          ),
          if (_selectedPinIndex != null)
            _buildPopupCard(_pins[_selectedPinIndex!]),
          Positioned(
            bottom: 32,
            right: 24,
            child: Column(
              children: [
                FloatingActionButton(
                  onPressed: _goToCurrentLocation,
                  backgroundColor: Colors.white,
                  elevation: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.my_location, color: Colors.teal, size: 28),
                      const SizedBox(height: 2),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const Text('My Location', style: TextStyle(color: Colors.black54, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
