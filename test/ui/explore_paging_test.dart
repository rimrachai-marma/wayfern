import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
import 'package:wayfern/ui/explore/view_models/explore_viewmodel.dart';
import 'package:wayfern/ui/section/view_models/section_viewmodel.dart';

import '../../testing/fakes/fake_local_storage_service.dart';

/// The sample places several times over, each with its own id, to fill more
/// than two pages.
class _ManyDestinations extends DestinationRepository {
  @override
  final destinations = <Destination>[
    for (var i = 0; i < 45; i++) _copy(sampleDestinations[i % 10], i),
  ];

  static Destination _copy(Destination d, int number) => Destination(
    id: '${d.id}-$number',
    name: d.name,
    city: d.city,
    country: d.country,
    category: d.category,
    rating: d.rating,
    reviews: d.reviews,
    price: d.price,
    discount: d.discount,
    imageUrl: d.imageUrl,
    lat: d.lat,
    lng: d.lng,
    description: d.description,
    bestTime: d.bestTime,
    currency: d.currency,
    language: d.language,
    timeZone: d.timeZone,
    tip: d.tip,
  );

  @override
  Future<void> load() async {}
}

void main() {
  ProviderContainer containerOf() {
    final container = ProviderContainer(
      overrides: [
        ...createOverrides(storage: FakeLocalStorageService()),
        destinationRepositoryProvider.overrideWithValue(_ManyDestinations()),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('popular destinations come 20 at a time', () async {
    final container = containerOf();
    container.listen(exploreViewModelProvider, (_, _) {});
    final viewModel = container.read(exploreViewModelProvider.notifier);
    (int, bool) shown() {
      final state = container.read(exploreViewModelProvider);
      return (state.popular.length, state.hasMore);
    }

    expect(container.read(exploreViewModelProvider).loading, isTrue);
    await pumpEventQueue();
    expect(container.read(exploreViewModelProvider).loading, isFalse);
    expect(shown(), (20, true));
    expect(await viewModel.loadMore(), isTrue);
    expect(shown(), (40, true));
    expect(await viewModel.loadMore(), isTrue);
    expect(shown(), (45, false));
    viewModel.selectCategory('All');
    await pumpEventQueue();
    expect(shown(), (20, true));
  });

  test('a See all list comes 20 at a time', () async {
    final container = containerOf();
    final provider = sectionViewModelProvider((
      section: DestinationSection.recommended,
      category: 'All',
    ));
    container.listen(provider, (_, _) {});
    (int, bool) shown() {
      final state = container.read(provider);
      return (state.places.length, state.hasMore);
    }

    await pumpEventQueue();
    expect(shown(), (20, true));
    await container.read(provider.notifier).loadMore();
    await container.read(provider.notifier).loadMore();
    expect(shown(), (45, false));
  });

  test('nearby waits for a location, then lists from it', () async {
    final container = containerOf();
    final provider = sectionViewModelProvider((
      section: DestinationSection.nearby,
      category: 'All',
    ));
    container.listen(provider, (_, _) {});
    await pumpEventQueue();
    expect(container.read(provider).needsLocation, isTrue);
    expect(container.read(provider).places, isEmpty);
  });
}
