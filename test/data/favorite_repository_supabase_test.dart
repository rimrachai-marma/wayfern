import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  Future<ProviderContainer> start({bool signedIn = true}) async {
    final container = ProviderContainer.test(
      overrides: createOverrides(storage: storage, supabase: supabase),
    )..listen(favoriteRepositoryProvider, (_, _) {});
    if (signedIn) {
      await container
          .read(authRepositoryProvider.notifier)
          .signIn('sam@example.com', 'secret123');
    }
    await pumpEventQueue();
    return container;
  }

  Future<void> tapHeart(ProviderContainer container, String id) =>
      container.read(favoriteRepositoryProvider.notifier).toggle(id);

  test('saves to the account and loads on another device', () async {
    final first = await start();
    await tapHeart(first, 'bali');

    expect(supabase.favorites, {'bali'});

    storage = FakeLocalStorageService();
    final second = await start();

    expect(second.read(favoriteRepositoryProvider), {'bali'});
  });

  test('tapping again removes it', () async {
    final container = await start();
    await tapHeart(container, 'bali');
    await tapHeart(container, 'bali');

    expect(supabase.favorites, isEmpty);
    expect(container.read(favoriteRepositoryProvider), isEmpty);
  });

  test('sends changes made offline at the next start', () async {
    final first = await start();
    await tapHeart(first, 'bali');
    supabase.offline = true;
    await tapHeart(first, 'bali');
    await tapHeart(first, 'kyoto');

    expect(first.read(favoriteRepositoryProvider), {'kyoto'});
    expect(supabase.favorites, {'bali'});

    supabase.offline = false;
    final second = await start();

    expect(supabase.favorites, {'kyoto'});
    expect(second.read(favoriteRepositoryProvider), {'kyoto'});
  });

  test('a guest favorite stays on the device', () async {
    final container = await start(signedIn: false);
    await tapHeart(container, 'bali');

    expect(supabase.favorites, isEmpty);
    expect(storage.values['favorites'], ['bali']);
  });
}
