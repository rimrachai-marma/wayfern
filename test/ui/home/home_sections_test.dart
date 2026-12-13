import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/app.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/location_service.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/ui/core/ui/destination_card.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_location_services.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// With [position] null the device has no location to give.
  Future<void> openHome(
    WidgetTester tester, {
    Coordinates? position = (lat: 41.0082, lng: 28.9784),
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          storage: FakeLocalStorageService({
            'onboardingDone': true,
            'isGuest': true,
          }),
          locationService: FakeLocationService(position),
          geocodingService: FakeGeocodingService('Istanbul, Turkey', const [
            UserLocation(lat: 24.89, lng: 91.87, label: 'Sylhet, Bangladesh'),
          ]),
        ),
        child: const WayfernApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
  }

  testWidgets('card rows can be dragged with a mouse', (tester) async {
    await openHome(tester);
    final card = find.byType(DestinationCard).first;
    await tester.ensureVisible(card);
    await settle(tester);
    final before = tester.getTopLeft(card).dx;

    await tester.drag(
      card,
      const Offset(-100, 0),
      kind: PointerDeviceKind.mouse,
    );
    await settle(tester);

    expect(
      tester.getTopLeft(find.byType(DestinationCard).first).dx,
      lessThan(before),
    );
  });

  testWidgets('the location can be picked by hand', (tester) async {
    await openHome(tester);

    await tester.tap(find.text('Istanbul, Turkey'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Sylhet');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Sylhet, Bangladesh'));
    await settle(tester);

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Sylhet, Bangladesh'), findsOneWidget);
  });

  testWidgets('with location off it asks for one', (tester) async {
    await openHome(tester, position: null);
    expect(find.text('Where are you?'), findsOneWidget);
    expect(find.text('Istanbul, Turkey'), findsNothing);

    await tester.enterText(find.byType(TextField), 'Sylhet');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await settle(tester);
    await tester.tap(find.text('Sylhet, Bangladesh'));
    await settle(tester);

    expect(find.text('Sylhet, Bangladesh'), findsOneWidget);
    expect(find.text('Set location'), findsNothing);
  });

  testWidgets('closing the question leaves a button to set it', (tester) async {
    await openHome(tester, position: null);

    await tester.tap(find.text('Not now'));
    await settle(tester);

    expect(find.text('Where are you?'), findsNothing);
    expect(find.text('Set your location'), findsOneWidget);
    expect(find.text('Set location'), findsOneWidget);
  });

  testWidgets('See All opens the matching section', (tester) async {
    await openHome(tester);

    await tester.tap(find.widgetWithText(TextButton, 'See All').first);
    await settle(tester);

    expect(find.widgetWithText(AppBar, 'Nearby Destinations'), findsOneWidget);
  });
}
