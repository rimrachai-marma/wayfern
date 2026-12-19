import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/country.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

final exploreViewModelProvider =
    NotifierProvider.autoDispose<ExploreViewModel, ExploreState>(
      ExploreViewModel.new,
    );

/// A country with a photo (from its first destination) and its place count.
typedef CountryInfo = ({String name, String imageUrl, int places});

class ExploreState {
  const ExploreState({
    required this.category,
    required this.countries,
    this.popular = const [],
    this.hasMore = false,
    this.loading = false,
    this.loadingMore = false,
  });

  final String category;
  final List<CountryInfo> countries;

  /// The places shown, a page at a time.
  final List<Destination> popular;
  final bool hasMore;

  /// True while the first page of a category is on its way.
  final bool loading;

  /// True while the next page is on its way.
  final bool loadingMore;

  ExploreState copyWith({
    String? category,
    List<CountryInfo>? countries,
    List<Destination>? popular,
    bool? hasMore,
    bool? loading,
    bool? loadingMore,
  }) => ExploreState(
    category: category ?? this.category,
    countries: countries ?? this.countries,
    popular: popular ?? this.popular,
    hasMore: hasMore ?? this.hasMore,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// The popular places come from the database a page at a time. The countries
/// still come from the destinations already on the device.
class ExploreViewModel extends Notifier<ExploreState> {
  /// Goes up with every new category, so a slow answer to an old one is dropped.
  var _generation = 0;

  /// True when the places come from the copy on the device.
  var _offline = false;

  @override
  ExploreState build() {
    // The country row counts every place, which arrive after the screen opens.
    ref.listen(destinationRepositoryProvider, (_, repository) {
      state = state.copyWith(
        countries: _countries(
          repository.destinations,
          ref.read(countryRepositoryProvider).countries,
        ),
      );
    });
    final destinations = ref.read(destinationRepositoryProvider);
    Future.microtask(() => unawaited(destinations.loadAll()));
    Future.microtask(() => _load(allCategory));
    return ExploreState(
      category: allCategory,
      countries: _countries(
        destinations.destinations,
        ref.read(countryRepositoryProvider).countries,
      ),
      loading: true,
    );
  }

  /// A new category starts again from the first page.
  void selectCategory(String category) {
    state = state.copyWith(category: category, loading: true);
    unawaited(_load(category));
  }

  DestinationQuery _query(String category) =>
      (text: '', category: category, maxPrice: null, sort: SortBy.popularity);

  Future<void> _load(String category) async {
    final generation = ++_generation;
    final page = await ref
        .read(destinationSearchRepositoryProvider)
        .search(_query(category));
    if (!ref.mounted || generation != _generation) return;
    _offline = page.offline;
    state = state.copyWith(
      popular: page.results,
      hasMore: page.hasMore,
      loading: false,
      loadingMore: false,
    );
  }

  /// Adds the next page. Returns false when it could not be loaded.
  Future<bool> loadMore() async {
    if (!state.hasMore || state.loading || state.loadingMore) return true;
    final generation = _generation;
    state = state.copyWith(loadingMore: true);
    SearchPage? page;
    try {
      page = await ref
          .read(destinationSearchRepositoryProvider)
          .search(
            _query(state.category),
            offset: state.popular.length,
            offline: _offline,
          );
    } on Exception {
      // The button shows again, so it can be tried again.
    }
    if (!ref.mounted || generation != _generation) return true;
    if (page == null) {
      state = state.copyWith(loadingMore: false);
      return false;
    }
    final shown = {for (final d in state.popular) d.id};
    state = state.copyWith(
      popular: [
        ...state.popular,
        ...page.results.where((d) => !shown.contains(d.id)),
      ],
      hasMore: page.hasMore,
      loadingMore: false,
    );
    return true;
  }

  /// The countries table decides which countries show and in what order. With
  /// no table (or an empty one) they come from the destinations instead.
  /// Countries without a destination are left out: there would be nothing to
  /// open.
  List<CountryInfo> _countries(List<Destination> all, List<Country> chosen) {
    final byCountry = <String, List<Destination>>{};
    for (final destination in all) {
      byCountry.putIfAbsent(destination.country, () => []).add(destination);
    }
    if (chosen.isNotEmpty) {
      return [
        for (final country in chosen)
          if (byCountry[country.name] case final places?)
            (
              name: country.name,
              imageUrl: country.imageUrl ?? places.first.imageUrl,
              places: places.length,
            ),
      ];
    }
    final countries = [
      for (final entry in byCountry.entries)
        (
          name: entry.key,
          imageUrl: entry.value.first.imageUrl,
          places: entry.value.length,
        ),
    ];
    // Most places first, then alphabetical.
    countries.sort((a, b) {
      final byPlaces = b.places.compareTo(a.places);
      return byPlaces != 0 ? byPlaces : a.name.compareTo(b.name);
    });
    return countries;
  }
}
