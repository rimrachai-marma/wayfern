import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/use_cases/room_capacity.dart';
import 'package:wayfern/ui/booking/view_models/listing_viewmodel.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  test('rooms needed rounds up and is never below one', () {
    expect(roomsNeeded(1, 2), 1);
    expect(roomsNeeded(2, 2), 1);
    expect(roomsNeeded(3, 2), 2);
    expect(roomsNeeded(5, 2), 3);
    expect(roomsNeeded(4, 4), 1);
    expect(roomsNeeded(0, 2), 1);
    expect(roomsNeeded(3, 0), 3, reason: 'a bad limit counts as one guest');
  });

  test('a hotel reads its limit from the row, two when it is missing', () {
    final hotel = {
      'id': 'h',
      'destination_id': 'x',
      'kind': 'hotel',
      'name': 'H',
      'price': 50,
      'description': 'd',
    };

    expect(Listing.fromJson(hotel).maxGuestsPerRoom, 2);
    expect(
      Listing.fromJson({
        'id': 'h',
        'destination_id': 'x',
        'kind': 'hotel',
        'name': 'H',
        'price': 50,
        'description': 'd',
        'max_guests_per_room': 3,
      }).maxGuestsPerRoom,
      3,
    );
  });

  ProviderContainer containerFor() => ProviderContainer.test(
    overrides: [
      ...createOverrides(storage: FakeLocalStorageService()),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 11)),
    ],
  );

  group('booking a hotel listing', () {
    const hotel = Listing(
      id: 'h',
      destinationId: 'bali',
      kind: ListingKind.hotel,
      name: 'Family Villa',
      price: 100,
      description: 'Sleeps four.',
      maxGuestsPerRoom: 4,
    );
    const activity = Listing(
      id: 'a',
      destinationId: 'bali',
      kind: ListingKind.activity,
      name: 'Hike',
      price: 50,
      description: 'Up the volcano.',
    );

    test('a room that takes four holds four guests in one room', () {
      final provider = listingViewModelProvider(hotel);
      final container = containerFor()..listen(provider, (_, _) {});
      final model = container.read(provider.notifier)..setGuests(4);

      expect(container.read(provider).rooms, 1);

      model.setGuests(5);

      expect(container.read(provider).rooms, 2);
    });

    test('an activity has no room limit', () {
      final provider = listingViewModelProvider(activity);
      final container = containerFor()..listen(provider, (_, _) {});
      container.read(provider.notifier).setGuests(7);

      expect(container.read(provider).guests, 7);
      expect(container.read(provider).rooms, 1);
    });
  });
}
