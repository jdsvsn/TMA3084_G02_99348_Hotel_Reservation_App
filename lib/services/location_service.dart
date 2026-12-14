import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

/// Why a location request did not return a position.
enum LocationProblem { serviceDisabled, denied, deniedForever }

/// Either a [position] or a [problem], never both.
class LocationResult {
  final LatLng? position;
  final LocationProblem? problem;

  const LocationResult.found(LatLng this.position) : problem = null;
  const LocationResult.failed(LocationProblem this.problem) : position = null;

  bool get ok => position != null;
}

/// User-facing text for each location problem.
String locationProblemMessage(LocationProblem problem) => switch (problem) {
  LocationProblem.serviceDisabled =>
    'Location is turned off. Turn on GPS to find the nearest hotel.',
  LocationProblem.denied =>
    'Location permission denied. Allow location access to find the '
        'nearest hotel.',
  LocationProblem.deniedForever =>
    'Location permission is permanently denied. Open Settings to allow it.',
};

abstract class LocationService {
  Future<LocationResult> currentLocation();
  Future<void> openSettings();
}

/// Real GPS through the geolocator plugin.
class GeolocatorLocationService implements LocationService {
  @override
  Future<LocationResult> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult.failed(LocationProblem.serviceDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult.failed(LocationProblem.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult.failed(LocationProblem.deniedForever);
    }
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
    return LocationResult.found(LatLng(pos.latitude, pos.longitude));
  }

  @override
  Future<void> openSettings() => Geolocator.openAppSettings();
}
