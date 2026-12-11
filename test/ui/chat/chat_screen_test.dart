import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/ui/chat/widgets/chat_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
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
