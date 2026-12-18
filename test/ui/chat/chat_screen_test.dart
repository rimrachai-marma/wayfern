import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/ui/chat/widgets/chat_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  testWidgets('older messages load as you scroll up', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 800);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    final repository = container.read(chatRepositoryProvider);
    final destination = sampleDestinations.first;
    for (var i = 0; i < 60; i++) {
      await repository.send(destination.id, author: 'Sam', text: 'Number $i');
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: ChatScreen(destination: destination)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Number 59'), findsOneWidget);
    expect(find.text('Number 0'), findsNothing);

    await tester.dragUntilVisible(
      find.text('Number 0'),
      find.byType(ListView),
      const Offset(0, 400),
      maxIteration: 200,
    );
    expect(find.text('Number 0'), findsOneWidget);
    expect(find.text('Load older messages'), findsNothing);
  });

  testWidgets('older messages load by themselves and stay', (tester) async {
    // Tall enough to build every message.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 20000);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    final repository = container.read(chatRepositoryProvider);
    final destination = sampleDestinations.first;
    for (var i = 0; i < 60; i++) {
      await repository.send(destination.id, author: 'Sam', text: 'Number $i');
    }
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: ChatScreen(destination: destination)),
      ),
    );
    await tester.pumpAndSettle();
    // The whole list fits on this tall screen, so it all loads.
    expect(find.text('Number 59'), findsOneWidget);
    expect(find.text('Number 0'), findsOneWidget);

    // New messages push old ones out of the live batch, not off the screen.
    await repository.send(destination.id, author: 'Sam', text: 'Newest');
    await tester.pumpAndSettle();
    expect(find.text('Newest'), findsOneWidget);
    expect(find.text('Number 10'), findsOneWidget);
    expect(find.text('Number 0'), findsOneWidget);

    // An old message is outside the live batch, and can still be deleted.
    await tester.longPress(find.text('Number 0'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Number 0'), findsNothing);
  });

  testWidgets('send a message and delete it', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: MaterialApp(
          home: ChatScreen(destination: sampleDestinations.first),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Ask me anything'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Is May a good time?  ');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();
    expect(find.text('Is May a good time?'), findsOneWidget);

    await tester.longPress(find.text('Is May a good time?'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Is May a good time?'), findsNothing);
  });
}
