import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/ui/details/widgets/reviews_section.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    FakeLocalStorageService storage,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        // A new key makes this a fresh app, like a restart.
        key: UniqueKey(),
        overrides: createOverrides(storage: storage),
        child: const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: ReviewsSection('phuket')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('write, keep after restart, edit and delete a review', (
    tester,
  ) async {
    final storage = FakeLocalStorageService();
    await show(tester, storage);
    expect(find.text('Maya'), findsOneWidget);

    await tester.tap(find.text('Write a review'));
    await tester.pumpAndSettle();
    final post = find.widgetWithText(FilledButton, 'Post review');
    expect(tester.widget<FilledButton>(post).onPressed, isNull);

    await tester.tap(find.byTooltip('4 stars'));
    await tester.enterText(find.byType(TextField), '  Loved the old town.  ');
    await tester.pump();
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(find.text('Guest traveler (you)'), findsOneWidget);
    expect(find.text('Loved the old town.'), findsOneWidget);
    expect(find.text('Write a review'), findsNothing);

    await show(tester, storage);
    expect(find.text('Loved the old town.'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit your review'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Even better the next day.');
    await tester.pump();
    await tester.tap(post);
    await tester.pumpAndSettle();
    expect(find.text('Loved the old town.'), findsNothing);
    expect(find.text('Even better the next day.'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete your review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Write a review'), findsOneWidget);
    expect(storage.values['reviews'], isEmpty);
  });
}
