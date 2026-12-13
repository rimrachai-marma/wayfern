import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/ui/map/widgets/map_screen.dart';
import 'package:wayfern/ui/map/widgets/my_location_dot.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  testWidgets('marks where the user is, once that is known', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: const MaterialApp(home: MapScreen()),
      ),
    );
    await tester.pump();
    expect(find.byType(MyLocationDot), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(MapScreen)),
    );
    // Near where the map opens, so the dot is on screen.
    await container
        .read(locationRepositoryProvider.notifier)
        .choose(const UserLocation(lat: 48.2, lng: 1.8, label: 'Here'));
    await tester.pump();
    expect(find.byType(MyLocationDot), findsOneWidget);

    await tester.tap(find.byTooltip('My location'));
    await tester.pump();
    expect(find.byType(MyLocationDot), findsOneWidget);
  });
}
