import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/ui/notifications/widgets/notifications_screen.dart';

import '../../testing/fakes/fake_local_storage_service.dart';

void main() {
  Future<ProviderContainer> open(WidgetTester tester) async {
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: NotificationsScreen()),
      ),
    );
    await tester.pumpAndSettle();
    return container;
  }

  testWidgets('shows each notification and how long ago it came', (
    tester,
  ) async {
    await open(tester);

    expect(find.text('Daniel'), findsOneWidget);
    expect(find.text('20 min'), findsOneWidget);
    expect(find.text('Priya commented on your post'), findsOneWidget);
    expect(find.text('3 h'), findsOneWidget);
    expect(find.text('Weekend offer'), findsOneWidget);
    expect(find.text('1 d'), findsOneWidget);
  });

  testWidgets('tapping an offer marks it read', (tester) async {
    final container = await open(tester);

    await tester.tap(find.text('Weekend offer'));
    await tester.pumpAndSettle();

    final list = container.read(notificationRepositoryProvider);
    expect(list.singleWhere((n) => n.id == 'offer').read, isTrue);
    expect(list.where((n) => n.read), hasLength(1));
  });

  testWidgets('swiping one away removes it', (tester) async {
    final container = await open(tester);

    await tester.drag(find.text('Weekend offer'), const Offset(-800, 0));
    await tester.pumpAndSettle();

    expect(find.text('Weekend offer'), findsNothing);
    expect(container.read(notificationRepositoryProvider), hasLength(2));
  });

  testWidgets('mark all as read marks every one', (tester) async {
    final container = await open(tester);

    await tester.tap(find.byTooltip('Mark all as read'));
    await tester.pumpAndSettle();

    expect(
      container.read(notificationRepositoryProvider).every((n) => n.read),
      isTrue,
    );
  });
}
