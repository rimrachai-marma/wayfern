import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';

final homeViewModelProvider =
    NotifierProvider.autoDispose<HomeViewModel, HomeState>(HomeViewModel.new);

class HomeState {
  const HomeState({
    required this.category,
    required this.userName,
    required this.locationLabel,
    required this.isLocating,
    required this.nearby,
    required this.recommended,
    required this.favorites,
    required this.recentlyViewed,
  });

  final String category;
  final String? userName;
  final String locationLabel;
  final bool isLocating;

  /// Follows the selected category chip.
  final List<Destination> nearby;
  final List<Destination> recommended;
  final List<Destination> favorites;
  final List<Destination> recentlyViewed;
}

class HomeViewModel extends Notifier<HomeState> {
  @override
  HomeState build() {
    // Listening, rather than watching, keeps the selected category when the
    // data changes.
    ref
      ..listen(authRepositoryProvider, (_, _) => _update())
      ..listen(historyRepositoryProvider, (_, _) => _update())
      ..listen(locationRepositoryProvider, (_, _) => _update());
    final location = ref.read(locationRepositoryProvider.notifier);
    // A provider may not change another one while it is being built.
    scheduleMicrotask(() => unawaited(location.refresh()));
    return _stateFor(allCategory);
  }

  void selectCategory(String category) => state = _stateFor(category);

  void _update() => state = _stateFor(state.category);

  HomeState _stateFor(String category) {
    final destinations = ref.read(destinationRepositoryProvider);
    final location = ref.read(locationRepositoryProvider);
    final all = destinations.destinations;
    return HomeState(
      category: category,
      userName: ref.read(authRepositoryProvider).account?.name,
      locationLabel: location.location.label,
      isLocating: location.isLocating,
      nearby: destinationsIn(
        DestinationSection.nearby,
        all,
        category: category,
        from: location.location,
      ),
      recommended: _preview(DestinationSection.recommended, all),
      favorites: _preview(DestinationSection.favorites, all),
      recentlyViewed: ref
          .read(historyRepositoryProvider)
          .viewed
          .map(destinations.findById)
          .nonNulls
          .toList(),
    );
  }

  List<Destination> _preview(
    DestinationSection section,
    List<Destination> all,
  ) => destinationsIn(section, all).take(6).toList();
}
