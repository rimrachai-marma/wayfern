import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/domain/models/user_location.dart';

/// Converts between coordinates and place names with OpenStreetMap's Nominatim.
///
/// The public server is meant for light use only. See
/// https://operations.osmfoundation.org/policies/nominatim/
class GeocodingService {
  const GeocodingService();

  /// Names the app to the server, which its usage policy requires. It refuses
  /// vague names with "403", so phones got no results. (A browser ignores this
  /// and sends its own.)
  static const headers = {'User-Agent': 'WayfernTravelApp/1.0'};

  /// Long, because a slow mobile connection still gets there.
  static const _timeout = Duration(seconds: 20);

  Future<String?> placeName(Coordinates at) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
      'format': 'jsonv2',
      // Rounded to about 1 km, so the exact position is not sent.
      'lat': at.lat.toStringAsFixed(2),
      'lon': at.lng.toStringAsFixed(2),
      'zoom': '10',
      'accept-language': 'en',
    });
    final response = await http.get(uri, headers: headers).timeout(_timeout);
    if (response.statusCode != 200) return null;
    return parsePlaceName(jsonDecode(utf8.decode(response.bodyBytes)));
  }

  /// Places matching [query]. Call it when the user submits, not on every key
  /// press: the usage policy does not allow search-as-you-type.
  Future<List<UserLocation>> search(String query) async {
    final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
      'format': 'jsonv2',
      'q': query,
      'addressdetails': '1',
      'limit': '6',
      'accept-language': 'en',
    });
    final response = await http.get(uri, headers: headers).timeout(_timeout);
    if (response.statusCode != 200) {
      throw http.ClientException('Search failed: ${response.statusCode}', uri);
    }
    return parsePlaces(jsonDecode(utf8.decode(response.bodyBytes)));
  }
}

/// The places in a Nominatim search reply.
List<UserLocation> parsePlaces(Object? json) {
  if (json is! List<Object?>) return const [];
  final places = <UserLocation>[];
  for (final item in json.whereType<Map<String, Object?>>()) {
    final lat = double.tryParse('${item['lat']}');
    final lng = double.tryParse('${item['lon']}');
    if (lat == null || lng == null) continue;
    final address = item['address'];
    final country = address is Map<String, Object?> ? address['country'] : null;
    final name = item['name'];
    final parts = {
      if (name is String && name.isNotEmpty) name,
      if (country is String) country,
    };
    if (parts.isEmpty) continue;
    places.add(UserLocation(lat: lat, lng: lng, label: parts.join(', ')));
  }
  return places;
}

/// "City, Country" from a Nominatim reply, or null if it has neither.
String? parsePlaceName(Object? json) {
  if (json is! Map<String, Object?>) return null;
  final address = json['address'];
  if (address is! Map<String, Object?>) return null;
  final city = [
    'city',
    'town',
    'village',
    'municipality',
    'county',
    'state',
  ].map((key) => address[key]).whereType<String>().firstOrNull;
  final parts = [city, address['country']].whereType<String>();
  return parts.isEmpty ? null : parts.join(', ');
}
