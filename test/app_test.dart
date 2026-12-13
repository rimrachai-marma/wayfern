import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/app.dart';
import 'package:wayfern/config/dependencies.dart';

import '../testing/fakes/fake_local_storage_service.dart';
import '../testing/fakes/fake_location_services.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('first launch: splash, onboarding, login, home, sign out', (
    tester,
  ) async {
    final storage = FakeLocalStorageService();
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
    expect(find.text('Wayfern'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
    expect(find.text('Discover Amazing Destinations'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue as guest'));
    await tester.tap(find.text('Continue as guest'));
    await settle(tester);
    expect(find.text('Nearby Destinations'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Sign in'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await settle(tester);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(storage.values['onboardingDone'], isTrue);
  });
}
