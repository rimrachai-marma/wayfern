import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/ui/messages/widgets/messages_screen.dart';
import 'package:wayfern/ui/messages/widgets/thread_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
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
