import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/ui/messages/widgets/messages_screen.dart';
import 'package:wayfern/ui/messages/widgets/thread_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  testWidgets('older messages and conversations load on request', (
    tester,
  ) async {
    // Tall enough to build every message.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(500, 60000);
    addTearDown(tester.view.reset);
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    final repository = container.read(directMessageRepositoryProvider);
    // Demo mode starts with Daniel's greeting, which these push out of the
    // newest 200.
    for (var i = 0; i < 205; i++) {
      await repository.send(
        partnerId: 'user-priya',
        partnerName: 'Priya',
        author: 'Sam',
        text: 'Number $i',
      );
    }
    Widget app(Widget home) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: home),
    );

    await tester.pumpWidget(app(const MessagesScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Daniel'), findsNothing);
    await tester.tap(find.text('Load older conversations'));
    await tester.pumpAndSettle();
    expect(find.text('Daniel'), findsOneWidget);
    expect(find.text('Load older conversations'), findsNothing);

    // Close the inbox first: what it loaded goes with it.
    await tester.pumpWidget(app(const SizedBox()));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      app(
        const ThreadScreen(
          key: ValueKey('priya'),
          partnerId: 'user-priya',
          partnerName: 'Priya',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Number 204'), findsOneWidget);
    // The inbox closed with its screen, so these are not loaded yet.
    expect(find.text('Number 0'), findsNothing);
    await tester.tap(find.text('Load older messages'));
    await tester.pumpAndSettle();
    expect(find.text('Number 0'), findsOneWidget);
    expect(find.text('Load older messages'), findsNothing);
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: MaterialApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the inbox lists conversations', (tester) async {
    await pump(tester, const MessagesScreen());

    expect(find.text('Daniel'), findsOneWidget);
    expect(find.text('Hi! Welcome to Wayfern.'), findsOneWidget);
  });

  testWidgets('start a conversation and send a message', (tester) async {
    await pump(
      tester,
      const ThreadScreen(partnerId: 'user-priya', partnerName: 'Priya'),
    );
    expect(find.text('Say hello to Priya'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '  Is the terrace quiet?  ');
    await tester.tap(find.byTooltip('Send'));
    await tester.pumpAndSettle();

    expect(find.text('Is the terrace quiet?'), findsOneWidget);
    expect(find.text('Say hello to Priya'), findsNothing);
  });
}
