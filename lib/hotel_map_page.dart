import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import 'services/hotel_service.dart';

class HotelMapPage extends StatefulWidget {
  const HotelMapPage({super.key, this.hotelService});

  final HotelRepository? hotelService;

  @override
  State<HotelMapPage> createState() => _HotelMapPageState();
}

class _HotelMapPageState extends State<HotelMapPage> {
  static const LatLng _fcsitLocation = LatLng(1.46829, 110.42905);

  final MapController _mapController = MapController();
  late final HotelRepository _hotelService;

  List<Hotel> _hotels = [];
  bool _isLoading = true;
  bool _isLocating = false;
  String? _statusMessage;

  late final String _mapTilerKey;

  @override
  void initState() {
    super.initState();

    _hotelService = widget.hotelService ?? HotelService();
    _mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';

    _loadHotels();
  }

  @override
  Widget build(BuildContext context) {
    final tileUrl = _mapTilerKey.isEmpty
        ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
        : 'https://api.maptiler.com/maps/streets-v4/256/{z}/{x}/{y}.png?key=$_mapTilerKey';

    final markers = _hotels.map((hotel) {
      return Marker(
        point: LatLng(hotel.latitude, hotel.longitude),
        width: 45,
        height: 55,
        child: Tooltip(
          message: hotel.name,
          child: const Icon(Icons.location_on, color: Colors.red, size: 40),
        ),
      );
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Map'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: const MapOptions(
              initialCenter: _fcsitLocation,
              initialZoom: 16,
              minZoom: 3,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate: tileUrl,
                userAgentPackageName: 'com.example.hotel_reservation_app',
              ),
              MarkerLayer(markers: markers),
            ],
          ),
          Positioned(
            bottom: 20,
            right: 16,
            child: Column(
              children: [
                FloatingActionButton.small(
                  heroTag: 'zoom_in',
                  tooltip: 'Zoom in',
                  onPressed: () {
                    _mapController.move(
                      _mapController.camera.center,
                      _mapController.camera.zoom + 1,
                    );
                  },
                  child: const Icon(Icons.add),
                ),
                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'zoom_out',
                  tooltip: 'Zoom out',
                  onPressed: () {
                    _mapController.move(
                      _mapController.camera.center,
                      _mapController.camera.zoom - 1,
                    );
                  },
                  child: const Icon(Icons.remove),
                ),

                const SizedBox(height: 8),
                FloatingActionButton.small(
                  heroTag: 'locate_me',
                  tooltip: 'Locate me',
                  onPressed: _isLocating ? null : _locateMe,
                  child: _isLocating
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.my_location),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 12,
            left: 8,
            child: Container(
              color: Colors.white70,
              padding: const EdgeInsets.all(4),
              child: const Text(
                '© MapTiler | © OpenStreetMap contributors',
                style: TextStyle(fontSize: 10),
              ),
            ),
          ),
          if (_isLoading) const Center(child: CircularProgressIndicator()),
          if (_statusMessage != null)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(_statusMessage!),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _loadHotels() async {
    try {
      final hotels = await _hotelService.getHotels();

      if (!mounted) return;

      setState(() {
        _hotels = hotels;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _statusMessage = 'Unable to load hotels. Please try again.';
      });
    }
  }

  Future<void> _locateMe() async {
    setState(() {
      _isLocating = true;
      _statusMessage = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _statusMessage = 'Please enable your device location service.';
          _isLocating = false;
        });
        return;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _statusMessage = 'Location permission denied.';
          _isLocating = false;
        });
        return;
      }

      final position = await Geolocator.getCurrentPosition();

      if (!mounted) return;

      final userLocation = LatLng(position.latitude, position.longitude);

      _mapController.move(userLocation, 16);

      if (_hotels.isEmpty) {
        setState(() {
          _statusMessage =
              'Your location was found, but no hotels are available.';
          _isLocating = false;
        });
        return;
      }

      final nearestHotel = _hotels.reduce((a, b) {
        final distanceA = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          a.latitude,
          a.longitude,
        );

        final distanceB = Geolocator.distanceBetween(
          position.latitude,
          position.longitude,
          b.latitude,
          b.longitude,
        );

        return distanceA <= distanceB ? a : b;
      });

      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        nearestHotel.latitude,
        nearestHotel.longitude,
      );

      setState(() {
        _statusMessage =
            'Nearest hotel: ${nearestHotel.name} '
            '(${distance.toStringAsFixed(0)} metres away).';
        _isLocating = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _statusMessage = 'Unable to determine your location. Please try again.';
        _isLocating = false;
      });
    }
  }
}
