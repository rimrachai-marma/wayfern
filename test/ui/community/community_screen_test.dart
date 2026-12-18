import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/post.dart';
import 'package:wayfern/ui/community/view_models/community_viewmodel.dart';
import 'package:wayfern/ui/community/widgets/community_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  testWidgets('older posts load as you scroll, not all at once', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    final repository = container.read(communityRepositoryProvider);
    for (var i = 0; i < 25; i++) {
      await repository.createPost(author: 'Sam', text: 'Post number $i');
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CommunityScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Post number 24'), findsOneWidget);
    expect(find.text('Daniel'), findsNothing);
    expect(
      container.read(communityViewModelProvider).value!.posts,
      hasLength(20),
    );

    // Scrolling towards the end brings the older ones, with no button.
    await tester.dragUntilVisible(
      find.text('Daniel'),
      find.byType(ListView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    expect(find.text('Load more'), findsNothing);
    expect(
      container.read(communityViewModelProvider).value!.posts,
      hasLength(28),
    );
  });

  testWidgets('older posts load by themselves and stay open', (tester) async {
    // Tall enough to build every post, so they can all be counted.
    tester.view.physicalSize = const Size(500, 20000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    final repository = container.read(communityRepositoryProvider);
    for (var i = 0; i < 25; i++) {
      await repository.createPost(author: 'Sam', text: 'Post number $i');
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CommunityScreen()),
      ),
    );
    await tester.pumpAndSettle();
    // The whole list fits on this tall screen, so it all loads.
    expect(find.text('Post number 24'), findsOneWidget);
    expect(find.text('Post number 0'), findsOneWidget);
    expect(find.text('Daniel'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);

    // A comment reloads the feed. The older posts must not disappear.
    await tester.tap(find.byTooltip('Comments').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Looks great');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.text('Post number 0'), findsOneWidget);
    expect(find.text('Daniel'), findsOneWidget);
  });

  testWidgets('report a post to hide it', (tester) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: const MaterialApp(home: CommunityScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daniel'), findsOneWidget);

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spam'));
    await tester.pumpAndSettle();

    expect(find.text('Daniel'), findsNothing);
    expect(find.textContaining('now hidden for you'), findsOneWidget);
  });

  testWidgets('post, like, comment and delete', (tester) async {
    // Tall enough that nothing needs scrolling.
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: const MaterialApp(home: CommunityScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daniel'), findsOneWidget);

    await tester.tap(find.text('New post'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '  First day in Kyoto  ');
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Post'));
    await tester.pumpAndSettle();
    expect(find.text('First day in Kyoto'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit post'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'First day in Nara');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('First day in Nara'), findsOneWidget);
    expect(find.textContaining('Edited'), findsOneWidget);

    await tester.tap(find.byTooltip('Like').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Unlike'), findsOneWidget);

    await tester.tap(find.byTooltip('Comments').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Looks great');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Looks great'), findsOneWidget);

    // Close the comments by tapping above the sheet.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Delete post'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('First day in Nara'), findsNothing);
  });

  testWidgets('remove a photo while editing', (tester) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    // A real one-pixel picture, so it can be drawn.
    final picture = PickedPhoto(
      bytes: base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk'
        'YPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
      ),
      contentType: 'image/png',
      shape: PhotoShape.square,
    );
    await container
        .read(communityRepositoryProvider)
        .createPost(
          author: 'Sam',
          text: 'Two photos',
          photos: [picture, picture],
        );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: CommunityScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit post'));
    await tester.pumpAndSettle();
    expect(find.text('Add more (2/6)'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove photo 1'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final page = await container.read(communityRepositoryProvider).posts();
    expect(page.posts.first.photos, hasLength(1));
    expect(find.textContaining('Edited'), findsOneWidget);
  });
}
