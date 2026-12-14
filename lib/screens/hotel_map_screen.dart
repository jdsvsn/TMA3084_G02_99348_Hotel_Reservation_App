import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/hotel.dart';
import '../services/app_scope.dart';
import '../services/geo.dart';
import '../services/location_service.dart';
import '../theme.dart';

/// OpenStreetMap centred on FCSIT with hotel markers from Firestore.
class HotelMapScreen extends StatefulWidget {
  /// Turn off network tiles in widget tests.
  final bool showTiles;

  const HotelMapScreen({super.key, this.showTiles = true});

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  static const double _startZoom = 14;
  final _map = MapController();
  LatLng? _me;
  String? _message;
  bool _messageIsError = false;

  void _show(String text, {bool error = false}) {
    setState(() {
      _message = text;
      _messageIsError = error;
    });
  }

  Future<LatLng?> _locate() async {
    final location = AppScope.of(context).location;
    final result = await location.currentLocation();
    if (!mounted) return null;
    if (!result.ok) {
      _show(locationProblemMessage(result.problem!), error: true);
      return null;
    }
    setState(() => _me = result.position);
    _map.move(result.position!, 16);
    _show('You are here.');
    return result.position;
  }

  Future<void> _nearest(List<Hotel> hotels) async {
    final me = _me ?? await _locate();
    if (me == null || !mounted) return;
    final best = nearestHotel(me, hotels);
    if (best == null) {
      _show('No hotels loaded yet.', error: true);
      return;
    }
    _map.fitCamera(
      CameraFit.coordinates(
        coordinates: [me, best.hotel.position],
        padding: const EdgeInsets.all(80),
      ),
    );
    _show('Nearest hotel: ${best.hotel.name}, ${best.kmText} away');
  }

  void _zoom(double by) => _map.move(_map.camera.center, _map.camera.zoom + by);

  Widget _hotelMarker(Hotel h) => Tooltip(
    message: '${h.name}\nRM ${h.pricePerNight.toStringAsFixed(0)} / night',
    triggerMode: TooltipTriggerMode.tap,
    child: const Icon(Icons.location_on, color: AppColors.coral, size: 40),
  );

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Hotels near FCSIT')),
      body: StreamBuilder<List<Hotel>>(
        stream: scope.hotels.watchHotels(),
        builder: (context, snap) {
          final hotels = snap.data ?? const <Hotel>[];
          return Stack(
            children: [
              FlutterMap(
                mapController: _map,
                options: const MapOptions(
                  initialCenter: fcsitLocation,
                  initialZoom: _startZoom,
                ),
                children: [
                  if (widget.showTiles)
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.tma3084.hotel_reservation_app',
                    ),
                  MarkerLayer(
                    markers: [
                      const Marker(
                        point: fcsitLocation,
                        width: 44,
                        height: 44,
                        child: Tooltip(
                          message: 'FCSIT, UNIMAS',
                          child: Icon(
                            Icons.school,
                            key: Key('fcsitMarker'),
                            color: AppColors.navy,
                            size: 36,
                          ),
                        ),
                      ),
                      for (final h in hotels)
                        Marker(
                          key: Key('hotel-${h.id}'),
                          point: h.position,
                          width: 44,
                          height: 44,
                          alignment: Alignment.topCenter,
                          child: _hotelMarker(h),
                        ),
                      if (_me != null)
                        Marker(
                          point: _me!,
                          width: 28,
                          height: 28,
                          child: Container(
                            key: const Key('meMarker'),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                          ),
                        ),
                    ],
                  ),
                  SimpleAttributionLayer.singleLink(
                    text: '© OpenStreetMap contributors',
                  ),
                ],
              ),
              if (_message != null)
                Positioned(
                  left: 12,
                  right: 76,
                  top: 12,
                  child: Card(
                    color: _messageIsError ? Colors.red.shade50 : Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _message!,
                        key: const Key('mapMessage'),
                        style: TextStyle(
                          color: _messageIsError
                              ? Colors.red.shade800
                              : AppColors.navy,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              Positioned(
                right: 12,
                top: 12,
                child: Column(
                  children: [
                    _MapButton(
                      key: const Key('locateButton'),
                      icon: Icons.my_location,
                      tooltip: 'Locate me',
                      onPressed: _locate,
                    ),
                    _MapButton(
                      key: const Key('nearestButton'),
                      icon: Icons.near_me,
                      tooltip: 'Nearest hotel',
                      onPressed: () => _nearest(hotels),
                    ),
                    _MapButton(
                      key: const Key('fcsitButton'),
                      icon: Icons.school,
                      tooltip: 'Back to FCSIT',
                      onPressed: () {
                        _map.move(fcsitLocation, _startZoom);
                        _show('Centred on FCSIT, UNIMAS');
                      },
                    ),
                    _MapButton(
                      key: const Key('zoomInButton'),
                      icon: Icons.add,
                      tooltip: 'Zoom in',
                      onPressed: () => _zoom(1),
                    ),
                    _MapButton(
                      key: const Key('zoomOutButton'),
                      icon: Icons.remove,
                      tooltip: 'Zoom out',
                      onPressed: () => _zoom(-1),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _MapButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: FloatingActionButton.small(
      heroTag: tooltip,
      tooltip: tooltip,
      backgroundColor: Colors.white,
      foregroundColor: AppColors.navy,
      onPressed: onPressed,
      child: Icon(icon),
    ),
  );
}
