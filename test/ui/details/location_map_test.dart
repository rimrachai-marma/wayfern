import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/data/services/map_service.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/ui/details/widgets/location_map.dart';

class _FakeMapService implements MapService {
  final opened = <String>[];

  @override
  Future<bool> open({
    required double lat,
    required double lng,
    required String name,
  }) async {
    opened.add('$name $lat,$lng');
    return false;
  }
}

void main() {
  Uri uri(TargetPlatform? platform) => mapUri(
    lat: 48.8606,
    lng: 2.3376,
    name: 'Louvre Museum',
    platform: platform,
  );

  test('each platform gets an address its map app understands', () {
    expect(
      uri(TargetPlatform.android).toString(),
      'geo:48.8606,2.3376?q=48.8606,2.3376(Louvre%20Museum)',
    );
    expect(uri(TargetPlatform.iOS).host, 'maps.apple.com');
    expect(uri(null).queryParameters['query'], '48.8606,2.3376');
  });

  testWidgets('tapping the map opens the place', (tester) async {
    final maps = _FakeMapService();
    final place = sampleDestinations.firstWhere((d) => d.id == 'louvre');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [mapServiceProvider.overrideWithValue(maps)],
        child: MaterialApp(home: Scaffold(body: LocationMap(place))),
      ),
    );

    // The middle of the map, above the coordinates.
    await tester.tapAt(
      tester.getTopLeft(find.byType(LocationMap)) + const Offset(200, 90),
    );
    await tester.pump();

    expect(maps.opened, ['Louvre Museum ${place.lat},${place.lng}']);
    // Nothing could open it, so the user is told.
    expect(find.textContaining('No map app'), findsOneWidget);
  });
}
