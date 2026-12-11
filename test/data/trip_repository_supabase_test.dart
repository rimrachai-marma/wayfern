import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/trip.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  final trip = Trip(
    id: 'trip1',
    name: 'Japan',
    start: DateTime(2026, 12, 18),
    days: const [
      ['kyoto'],
      [],
    ],
  );
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  Future<ProviderContainer> start({bool signedIn = true}) async {
    final container = ProviderContainer.test(
      overrides: createOverrides(storage: storage, supabase: supabase),
    )..listen(tripRepositoryProvider, (_, _) {});
    if (signedIn) {
      await container
          .read(authRepositoryProvider.notifier)
          .signIn('sam@example.com', 'secret123');
    }
    await pumpEventQueue();
    return container;
  }

  test('saves a trip to the account and loads it on another device', () async {
    final first = await start();
    await first.read(tripRepositoryProvider.notifier).save(trip);

    expect(supabase.trips.single['start_date'], '2026-12-18');

    storage = FakeLocalStorageService();
    final second = await start();
    final loaded = second.read(tripRepositoryProvider).single;

    expect(loaded.name, 'Japan');
    expect(loaded.days, trip.days);
  });

  test('sends edits and deletions', () async {
    final container = await start();
    final repository = container.read(tripRepositoryProvider.notifier);
    await repository.save(trip);
    await repository.save(trip.addStop(1, 'bali'));

    expect(supabase.trips.single['days'], [
      ['kyoto'],
      ['bali'],
    ]);

    await repository.delete('trip1');

    expect(supabase.trips, isEmpty);
  });

  test('sends a trip made offline at the next start', () async {
    final offline = await start();
    supabase.offline = true;
    await offline.read(tripRepositoryProvider.notifier).save(trip);

    expect(offline.read(tripRepositoryProvider), hasLength(1));
    expect(supabase.trips, isEmpty);

    supabase.offline = false;
    final online = await start();

    expect(supabase.trips.single['name'], 'Japan');
    expect(online.read(tripRepositoryProvider), hasLength(1));
  });

  test('a trip deleted offline does not come back', () async {
    final first = await start();
    await first.read(tripRepositoryProvider.notifier).save(trip);
    supabase.offline = true;
    await first.read(tripRepositoryProvider.notifier).delete('trip1');

    supabase.offline = false;
    final second = await start();

    expect(second.read(tripRepositoryProvider), isEmpty);
    expect(supabase.trips, isEmpty);
  });

  test('a guest trip stays on the device', () async {
    final container = await start(signedIn: false);
    await container.read(tripRepositoryProvider.notifier).save(trip);

    expect(supabase.trips, isEmpty);
    expect(storage.values['trips'], hasLength(1));
  });
}
