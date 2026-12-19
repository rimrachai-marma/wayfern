import 'dart:async';

import 'package:flutter/foundation.dart';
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
    required this.askForLocation,
    required this.nearby,
    required this.recommended,
    required this.favorites,
    required this.recentlyViewed,
  });

  final String category;
  final String? userName;

  /// Null until there is a location.
  final String? locationLabel;
  final bool isLocating;

  /// The device has no location to give, so the user should pick one.
  final bool askForLocation;

  /// Follows the selected category chip.
  final List<Destination> nearby;
  final List<Destination> recommended;
  final List<Destination> favorites;
  final List<Destination> recentlyViewed;

  HomeState copyWith({
    String? category,
    String? userName,
    String? locationLabel,
    bool? isLocating,
    bool? askForLocation,
    List<Destination>? nearby,
    List<Destination>? recommended,
    List<Destination>? favorites,
    List<Destination>? recentlyViewed,
  }) => HomeState(
    category: category ?? this.category,
    userName: userName ?? this.userName,
    locationLabel: locationLabel ?? this.locationLabel,
    isLocating: isLocating ?? this.isLocating,
    askForLocation: askForLocation ?? this.askForLocation,
    nearby: nearby ?? this.nearby,
    recommended: recommended ?? this.recommended,
    favorites: favorites ?? this.favorites,
    recentlyViewed: recentlyViewed ?? this.recentlyViewed,
  );
}

/// Each row is asked of the database (a few places, best first) rather than
/// cut from a list of every place.
class HomeViewModel extends Notifier<HomeState> {
  /// Most places a row shows.
  static const rowSize = 6;

  /// Goes up with every new request, so a slow answer to an old one is dropped.
  var _generation = 0;

  @override
  HomeState build() {
    // Listening, rather than watching, keeps the selected category when the
    // data changes.
    ref
      ..listen(authRepositoryProvider, (_, _) => _update())
      ..listen(historyRepositoryProvider, (_, _) => _update(reload: true))
      // New reviews change ratings, which decide the rows.
      ..listen(destinationRepositoryProvider, (_, _) => _update(reload: true))
      ..listen(locationRepositoryProvider, (_, _) => _update(reload: true));
    final location = ref.read(locationRepositoryProvider.notifier);
    // A provider may not change another one while it is being built.
    scheduleMicrotask(() {
      unawaited(location.refresh());
      unawaited(_loadRows());
    });
    return _stateFor(allCategory);
  }

  void selectCategory(String category) {
    state = state.copyWith(category: category);
    unawaited(_loadRows());
  }

  void _update({bool reload = false}) {
    state = _stateFor(state.category, rows: state);
    if (reload) unawaited(_loadRows());
  }

  /// Everything but the three database rows, which keep what they had.
  HomeState _stateFor(String category, {HomeState? rows}) {
    final location = ref.read(locationRepositoryProvider);
    final destinations = ref.read(destinationRepositoryProvider);
    return HomeState(
      category: category,
      userName: ref.read(authRepositoryProvider).account?.name,
      locationLabel: location.location?.label,
      isLocating: location.isLocating,
      askForLocation: location.isUnavailable,
      nearby: rows?.nearby ?? const [],
      recommended: rows?.recommended ?? const [],
      favorites: rows?.favorites ?? const [],
      recentlyViewed: ref
          .read(historyRepositoryProvider)
          .viewed
          .map(destinations.findById)
          .nonNulls
          .toList(),
    );
  }

  Future<void> _loadRows() async {
    final generation = ++_generation;
    final category = state.category;
    final location = ref.read(locationRepositoryProvider).location;
    final viewed = ref.read(historyRepositoryProvider).viewed;
    final search = ref.read(destinationSearchRepositoryProvider);
    try {
      final pages = await Future.wait([
        search.section(
          DestinationSection.nearby,
          category: category,
          from: location,
        ),
        search.section(
          DestinationSection.recommended,
          from: location,
          viewed: viewed,
        ),
        search.section(DestinationSection.favorites),
      ]);
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        nearby: pages[0].results.take(rowSize).toList(),
        recommended: pages[1].results.take(rowSize).toList(),
        favorites: pages[2].results.take(rowSize).toList(),
      );
    } on Exception catch (error) {
      debugPrint('Could not load the Home rows: $error');
    }
  }
}
