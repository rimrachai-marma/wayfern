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

/// The sample places several times over, to fill more than two pages.
class _ManyDestinations extends DestinationRepository {
  @override
  final destinations = <Destination>[
    for (var i = 0; i < 45; i++)
      sampleDestinations[i % sampleDestinations.length],
  ];

  @override
  Future<void> load() async {}
}

void main() {
  test('popular destinations show 20 at a time', () {
    final container = ProviderContainer(
      overrides: [
        ...createOverrides(storage: FakeLocalStorageService()),
        destinationRepositoryProvider.overrideWithValue(_ManyDestinations()),
      ],
    );
    addTearDown(container.dispose);
    container.listen(exploreViewModelProvider, (_, _) {});
    final viewModel = container.read(exploreViewModelProvider.notifier);
    (int, bool) shown() {
      final state = container.read(exploreViewModelProvider);
      return (state.popular.length, state.hasMore);
    }

    expect(shown(), (20, true));
    viewModel.loadMore();
    expect(shown(), (40, true));
    viewModel.loadMore();
    expect(shown(), (45, false));
    viewModel.selectCategory('All');
    expect(shown(), (20, true));
  });

  test('a See all list shows 20 at a time', () {
    final container = ProviderContainer(
      overrides: [
        ...createOverrides(storage: FakeLocalStorageService()),
        destinationRepositoryProvider.overrideWithValue(_ManyDestinations()),
      ],
    );
    addTearDown(container.dispose);
    final provider = sectionViewModelProvider((
      section: DestinationSection.recommended,
      category: 'All',
    ));
    container.listen(provider, (_, _) {});
    (int, bool) shown() {
      final state = container.read(provider);
      return (state.places.length, state.hasMore);
    }

    expect(shown(), (20, true));
    container.read(provider.notifier).loadMore();
    container.read(provider.notifier).loadMore();
    expect(shown(), (45, false));
  });
}
