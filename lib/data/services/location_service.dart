import 'package:geolocator/geolocator.dart';

typedef Coordinates = ({double lat, double lng});

/// Reads the device position.
class LocationService {
  const LocationService();

  /// Asks for permission if needed. Returns null when location is switched off
  /// or the user says no.
  Future<Coordinates?> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    // City level accuracy is enough, and it is faster to get.
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.low,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return (lat: position.latitude, lng: position.longitude);
  }
}
