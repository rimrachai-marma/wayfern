import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/ui/booking/view_models/listing_viewmodel.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  const hotel = Listing(
    id: 'bali-hotel-0',
    destinationId: 'bali',
    kind: ListingKind.hotel,
    name: 'Terrace View Villas',
    price: 100,
    description: 'Above the rice fields.',
    discount: 20,
  );
  const activity = Listing(
    id: 'bali-activity-0',
    destinationId: 'bali',
    kind: ListingKind.activity,
    name: 'Cooking class',
    price: 30,
    description: 'Shop, then cook.',
    discount: 50,
  );

  ProviderContainer start(Listing listing) {
    final provider = listingViewModelProvider(listing);
    return ProviderContainer.test(
      overrides: [
        ...createOverrides(storage: FakeLocalStorageService()),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 11)),
      ],
    )..listen(provider, (_, _) {});
  }

  test('a hotel starts with a three night stay and uses its own offer', () {
    final provider = listingViewModelProvider(hotel);
    final state = start(hotel).read(provider);

    expect(state.nights, 3);
    expect(state.quote.discountPercent, 20);
    // 100 x 3 nights = 300, minus 20% = 240, plus 12% tax.
    expect(state.total, closeTo(268.8, 0.001));
  });

  test('an activity is charged per person, less its own offer', () {
    final provider = listingViewModelProvider(activity);
    final container = start(activity);
    container.read(provider.notifier).setGuests(3);

    // 30 x 3 people = 90, minus 50%.
    expect(container.read(provider).total, closeTo(45, 0.001));
  });

  test('booking saves the listing name and the total', () async {
    final provider = listingViewModelProvider(hotel);
    final container = start(hotel);

    expect(await container.read(provider.notifier).book(), isTrue);

    final saved = container.read(bookingRepositoryProvider).single;
    expect(saved.listingName, 'Terrace View Villas');
    expect(saved.destinationId, 'bali');
    expect(saved.total, closeTo(268.8, 0.001));
  });
}
