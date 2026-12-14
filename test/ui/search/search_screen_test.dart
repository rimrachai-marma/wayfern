import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/ui/search/widgets/search_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  testWidgets('typing narrows the results', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: FakeLocalStorageService()),
        child: const MaterialApp(
          home: SearchScreen(args: (query: '', category: 'All')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bali'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'kyoto');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Kyoto Temples'), findsOneWidget);
    expect(find.text('Bali'), findsNothing);

    await tester.enterText(find.byType(TextField), 'nowhere at all');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
  });
}
