import 'package:wayfern/data/services/geocoding_service.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/domain/models/user_location.dart';

/// Reports [position]; null means the user said no.
class FakeLocationService implements LocationService {
  FakeLocationService([this.position]);

  Coordinates? position;

  @override
  Future<Coordinates?> currentPosition() async => position;
}

class FakeGeocodingService implements GeocodingService {
  FakeGeocodingService([this.name, this.places = const []]);

  String? name;
  List<UserLocation> places;

  @override
  Future<List<UserLocation>> search(String query) async => places;

  @override
  Future<String?> placeName(Coordinates at) async => name;
}
