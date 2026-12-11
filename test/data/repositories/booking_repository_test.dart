import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/booking.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  test('cancelled bookings are still there after a restart', () async {
    final storage = FakeLocalStorageService();
    ProviderContainer start() =>
        ProviderContainer.test(overrides: createOverrides(storage: storage));
    final repository = start().read(bookingRepositoryProvider.notifier);

    await repository.add(
      Booking(
        id: 'a',
        destinationId: 'eiffel',
        checkIn: DateTime(2027),
        checkOut: DateTime(2027, 1, 4),
        guests: 2,
        rooms: 1,
        total: 430.08,
      ),
    );
    await repository.cancel('a');

    final restored = start().read(bookingRepositoryProvider).single;
    expect(restored.cancelled, isTrue);
    expect(restored.checkOut, DateTime(2027, 1, 4));
  });
}
