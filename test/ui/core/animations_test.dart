import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/routing/routes.dart';
import 'package:wayfern/ui/core/ui/destination_hero.dart';
import 'package:wayfern/ui/core/ui/destination_tile.dart';
import 'package:wayfern/ui/core/ui/fade_in.dart';
import 'package:wayfern/ui/core/ui/favorite_button.dart';
import 'package:wayfern/ui/core/ui/heart_icon.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  final place = sampleDestinations.first;

  Widget app(GoRouter router) => ProviderScope(
    overrides: createOverrides(storage: FakeLocalStorageService()),
    child: MaterialApp.router(routerConfig: router),
  );

  final details = GoRoute(
    path: Routes.destinationPath,
    builder: (_, _) => Scaffold(
      body: DestinationPhotoHero(
        id: place.id,
        url: place.imageUrl,
        child: const SizedBox.expand(),
      ),
    ),
  );

  // The app's lists sit inside the tabs, which have their own navigators, while
  // the details screen opens on the outer one. Both must work.
  final flights = {
    'from a plain screen': () => GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: DestinationTile(place)),
        ),
        details,
      ],
    ),
    'from inside a tab': () => GoRouter(
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => shell,
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => Scaffold(body: DestinationTile(place)),
                ),
              ],
            ),
          ],
        ),
        details,
      ],
    ),
  };

  for (final MapEntry(:key, :value) in flights.entries) {
    testWidgets('the photo flies to the details screen and back $key', (
      tester,
    ) async {
      final router = value();
      addTearDown(router.dispose);
      await tester.pumpWidget(app(router));
      await tester.pumpAndSettle();
      expect(find.byKey(DestinationPhotoHero.flightKey), findsNothing);

      await tester.tap(find.byType(DestinationTile));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(DestinationPhotoHero.flightKey), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.byKey(DestinationPhotoHero.flightKey), findsNothing);

      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(DestinationPhotoHero.flightKey), findsOneWidget);
      await tester.pumpAndSettle();
    });
  }

  testWidgets('a list item fades in', (tester) async {
    // The app's own screen changes fade too, so look only inside the item.
    double opacity() => tester
        .widget<FadeTransition>(
          find.descendant(
            of: find.byType(FadeIn),
            matching: find.byType(FadeTransition),
          ),
        )
        .opacity
        .value;

    await tester.pumpWidget(const MaterialApp(home: FadeIn(child: Text('Hi'))));
    expect(opacity(), 0);
    await tester.pump(const Duration(milliseconds: 100));
    expect(opacity(), inInclusiveRange(0.1, 0.99));
    await tester.pumpAndSettle();
    expect(opacity(), 1);
  });

  testWidgets('a list item just shows when animations are off', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(const MaterialApp(home: FadeIn(child: Text('Hi'))));

    final fade = tester.widget<FadeTransition>(
      find.descendant(
        of: find.byType(FadeIn),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1);
  });

  testWidgets('the heart pops when it is filled', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: MaterialApp(home: Scaffold(body: FavoriteButton(place.id))),
      ),
    );
    double scale() => tester
        .widget<ScaleTransition>(
          find.descendant(
            of: find.byType(HeartIcon),
            matching: find.byType(ScaleTransition),
          ),
        )
        .scale
        .value;
    expect(scale(), 1);

    await tester.tap(find.byType(FavoriteButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(scale(), greaterThan(1.1));

    await tester.pumpAndSettle();
    expect(scale(), 1);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
