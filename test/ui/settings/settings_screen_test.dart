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

  Future<void> start(
    WidgetTester tester,
    FakeLocalStorageService storage,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        // A new key makes this a fresh app, like a restart.
        key: UniqueKey(),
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
  }

  Brightness brightness(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(Scaffold).last)).brightness;

  testWidgets('dark mode applies at once and survives a restart', (
    tester,
  ) async {
    final storage = FakeLocalStorageService({
      'onboardingDone': true,
      'isGuest': true,
    });
    await start(tester, storage);
    expect(brightness(tester), Brightness.light);

    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Settings'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await settle(tester);
    await tester.tap(find.text('Dark'));
    await settle(tester);

    expect(brightness(tester), Brightness.dark);
    expect(storage.values['themeMode'], 'dark');

    await start(tester, storage);
    expect(brightness(tester), Brightness.dark);
  });
}
