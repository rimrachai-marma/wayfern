import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Shows a place in the device's own map app.
class MapService {
  const MapService();

  /// False if nothing on the device could open it.
  Future<bool> open({
    required double lat,
    required double lng,
    required String name,
  }) async {
    final uri = mapUri(
      lat: lat,
      lng: lng,
      name: name,
      platform: kIsWeb ? null : defaultTargetPlatform,
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception catch (error) {
      debugPrint('Could not open the map: $error');
      return false;
    }
  }
}

/// The address that opens a pin at [lat], [lng]. [platform] is null on the web.
Uri mapUri({
  required double lat,
  required double lng,
  required String name,
  required TargetPlatform? platform,
}) {
  final point = '$lat,$lng';
  return switch (platform) {
    // Android offers whichever map apps are installed.
    TargetPlatform.android => Uri.parse(
      'geo:$point?q=$point(${Uri.encodeComponent(name)})',
    ),
    TargetPlatform.iOS || TargetPlatform.macOS => Uri.https(
      'maps.apple.com',
      '/',
      {'ll': point, 'q': name},
    ),
    _ => Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': point,
    }),
  };
}
