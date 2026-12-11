import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/booking.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  final booking = Booking(
    id: 'WF1',
    destinationId: 'bali',
    checkIn: DateTime(2026, 12, 18),
    checkOut: DateTime(2026, 12, 21),
    guests: 2,
    rooms: 1,
    total: 235.2,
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
    )..listen(bookingRepositoryProvider, (_, _) {});
    if (signedIn) {
      await container
          .read(authRepositoryProvider.notifier)
          .signIn('sam@example.com', 'secret123');
    }
    await pumpEventQueue();
    return container;
  }

  test('saves a booking to the account and loads it again', () async {
    final first = await start();
    await first.read(bookingRepositoryProvider.notifier).add(booking);

    expect(supabase.rows.single['destination_id'], 'bali');
    expect(supabase.rows.single['check_in'], '2026-12-18');

    // A new phone: nothing saved on it, same account.
    storage = FakeLocalStorageService();
    final second = await start();
    final loaded = second.read(bookingRepositoryProvider).single;

    expect(loaded.checkOut, booking.checkOut);
    expect(loaded.total, booking.total);
  });

  test('cancels in the account', () async {
    final container = await start();
    final repository = container.read(bookingRepositoryProvider.notifier);
    await repository.add(booking);
    await repository.cancel('WF1');

    expect(supabase.rows.single['cancelled'], isTrue);
    expect(container.read(bookingRepositoryProvider).single.cancelled, isTrue);
  });

  test('shows the saved copy without internet', () async {
    final online = await start();
    await online.read(bookingRepositoryProvider.notifier).add(booking);

    supabase.offline = true;
    final offline = await start();

    expect(offline.read(bookingRepositoryProvider).single.id, 'WF1');
  });

  test('does not keep a booking that failed to save', () async {
    final container = await start();
    supabase.offline = true;

    await expectLater(
      container.read(bookingRepositoryProvider.notifier).add(booking),
      throwsException,
    );
    expect(container.read(bookingRepositoryProvider), isEmpty);
  });

  test('a guest booking stays on the device', () async {
    final container = await start(signedIn: false);
    await container.read(bookingRepositoryProvider.notifier).add(booking);

    expect(supabase.rows, isEmpty);
    expect(storage.values['bookings'], hasLength(1));
  });

  test('logging out hides the account bookings', () async {
    final container = await start();
    await container.read(bookingRepositoryProvider.notifier).add(booking);
    await container.read(authRepositoryProvider.notifier).signOut();
    await pumpEventQueue();

    expect(container.read(bookingRepositoryProvider), isEmpty);
  });
}
