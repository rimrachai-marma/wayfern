import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

import '../../testing/fakes/fake_local_storage_service.dart';

void main() {
  late FakeLocalStorageService storage;

  ProviderContainer container() {
    final c = ProviderContainer(overrides: createOverrides(storage: storage));
    addTearDown(c.dispose);
    return c;
  }

  setUp(() => storage = FakeLocalStorageService());

  test('without an account nothing is saved', () async {
    final c = container();
    c.read(messageReadRepositoryProvider);

    await c
        .read(messageReadRepositoryProvider.notifier)
        .markRead('a', DateTime(2026, 12, 12));

    expect(storage.getString('messageReads'), isNull);
  });

  test('read marks survive a restart, for each account separately', () async {
    final first = container();
    await first
        .read(authRepositoryProvider.notifier)
        .signIn('sam@example.com', 'secret123');
    await first
        .read(messageReadRepositoryProvider.notifier)
        .markRead('alex', DateTime(2026, 12, 12));

    // A new app start with the same storage.
    final second = container();
    await second
        .read(authRepositoryProvider.notifier)
        .signIn('sam@example.com', 'secret123');
    final marks = second.read(messageReadRepositoryProvider);

    expect(marks.byPartner['alex'], DateTime(2026, 12, 12));

    // A different account on the same phone starts fresh.
    await second.read(authRepositoryProvider.notifier).signOut();
    await second
        .read(authRepositoryProvider.notifier)
        .signIn('eve@example.com', 'secret123');
    expect(second.read(messageReadRepositoryProvider).byPartner, isEmpty);
  });
}
