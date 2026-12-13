import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/app.dart';
import 'package:wayfern/config/dependencies.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_location_services.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('create a trip, add a saved place, remove it, delete the trip', (
    tester,
  ) async {
    final storage = FakeLocalStorageService({
      'onboardingDone': true,
      'isGuest': true,
      'favorites': ['kyoto'],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          storage: storage,
          locationService: FakeLocationService((lat: 41, lng: 29)),
        ),
        child: const WayfernApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);

    await tap(tester, find.text('Profile'));
    await tap(tester, find.text('My trips'));
    expect(find.text('No trips yet'), findsOneWidget);

    await tap(tester, find.text('New trip'));
    await tester.enterText(find.byType(TextField), 'Japan in spring');
    await tester.pump();
    await tap(tester, find.text('Create trip'));
    expect(find.text('Japan in spring'), findsWidgets);
    expect(find.textContaining('Day 1'), findsOneWidget);

    await tap(tester, find.text('Add a place').first);
    // The saved place is marked with a heart.
    await tap(tester, find.byIcon(Icons.favorite));
    expect(storage.values['trips'].toString(), contains('kyoto'));

    await tap(tester, find.byTooltip('Edit trip'));
    await tester.enterText(find.byType(TextField), 'Japan in autumn');
    await tester.pump();
    await tap(tester, find.text('Save changes'));
    expect(find.text('Japan in autumn'), findsWidgets);
    expect(storage.values['trips'].toString(), contains('kyoto'));

    await tap(tester, find.byTooltip('Edit stop'));
    await tap(tester, find.text('Remove'));
    expect(find.byTooltip('Edit stop'), findsNothing);

    await tap(tester, find.byTooltip('Delete trip'));
    await tap(tester, find.text('Delete'));
    expect(find.text('No trips yet'), findsOneWidget);
    expect(storage.values['trips'], isEmpty);
  });
}
