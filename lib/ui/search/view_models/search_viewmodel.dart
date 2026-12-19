import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

/// What the search screen opens with.
typedef SearchArgs = ({String query, String category});

final searchViewModelProvider = NotifierProvider.autoDispose
    .family<SearchViewModel, SearchState, SearchArgs>(SearchViewModel.new);

class SearchState {
  const SearchState({
    required this.query,
    required this.category,
    required this.maxPrice,
    required this.priceRange,
    required this.sort,
    required this.recentSearches,
    required this.results,
    this.loading = false,
    this.loadingMore = false,
    this.hasMore = false,
    this.offline = false,
  });

  final String query;
  final String category;
  final double maxPrice;

  /// The lowest and highest budget the slider offers, from the real prices.
  final ({double min, double max}) priceRange;
  final SortBy sort;

  /// True while the budget is at its top: then every place is shown, even
  /// one with no price yet.
  bool get anyPrice => maxPrice >= priceRange.max;
  final List<String> recentSearches;
  final List<Destination> results;

  /// True while results for the filters above are on their way. The ones shown
  /// until then belong to the filters before.
  final bool loading;

  /// True while the next page is on its way.
  final bool loadingMore;
  final bool hasMore;

  /// True when the results come from the copy on the device.
  final bool offline;

  SearchState copyWith({
    String? query,
    String? category,
    double? maxPrice,
    ({double min, double max})? priceRange,
    SortBy? sort,
    List<String>? recentSearches,
    List<Destination>? results,
    bool? loading,
    bool? loadingMore,
    bool? hasMore,
    bool? offline,
  }) => SearchState(
    query: query ?? this.query,
    category: category ?? this.category,
    maxPrice: maxPrice ?? this.maxPrice,
    priceRange: priceRange ?? this.priceRange,
    sort: sort ?? this.sort,
    recentSearches: recentSearches ?? this.recentSearches,
    results: results ?? this.results,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    hasMore: hasMore ?? this.hasMore,
    offline: offline ?? this.offline,
  );
}

class SearchViewModel extends Notifier<SearchState> {
  SearchViewModel(this.args);

  /// The slider steps in whole tens of dollars.
  static const priceStep = 10.0;

  /// How long typing has to pause before the database is asked.
  static const _typingPause = Duration(milliseconds: 300);

  final SearchArgs args;

  Timer? _typing;

  /// Goes up with every new search, so a slow answer to an old one is dropped.
  var _generation = 0;

  @override
  SearchState build() {
    ref
      // Opening a result saves the search.
      ..listen(historyRepositoryProvider, (_, history) {
        state = state.copyWith(recentSearches: history.searches);
      })
      // The slider needs the prices of every place, which arrive after the
      // screen opens.
      ..listen(destinationRepositoryProvider, (_, repository) {
        final range = priceRangeOf(repository.destinations);
        if (range == state.priceRange) return;
        state = state.copyWith(
          priceRange: range,
          maxPrice: state.anyPrice
              ? range.max
              : state.maxPrice.clamp(range.min, range.max).toDouble(),
        );
      })
      ..onDispose(() => _typing?.cancel());
    final destinations = ref.read(destinationRepositoryProvider);
    final range = priceRangeOf(destinations.destinations);
    Future.microtask(() => unawaited(destinations.loadAll()));
    Future.microtask(_search);
    return SearchState(
      query: args.query,
      category: args.category,
      maxPrice: range.max,
      priceRange: range,
      sort: SortBy.popularity,
      recentSearches: ref.read(historyRepositoryProvider).searches,
      results: const [],
      loading: true,
    );
  }

  /// The cheapest and dearest nightly price, rounded out to whole steps.
  /// With no price at all there is nothing to narrow, so a plain range.
  static ({double min, double max}) priceRangeOf(List<Destination> all) {
    final prices = [
      for (final d in all)
        if (d.hasPrice) d.lowestPrice,
    ];
    if (prices.isEmpty) return (min: 0, max: priceStep);
    final low = (prices.reduce((a, b) => a < b ? a : b) / priceStep).floor();
    final high = (prices.reduce((a, b) => a > b ? a : b) / priceStep).ceil();
    return (
      min: low * priceStep,
      max: (high > low ? high : low + 1) * priceStep,
    );
  }

  void setQuery(String value) {
    if (value == state.query) return;
    state = state.copyWith(query: value, loading: true);
    _later();
  }

  void selectCategory(String value) {
    state = state.copyWith(category: value, loading: true);
    unawaited(_search());
  }

  // The slider sends many values while it is dragged.
  void setMaxPrice(double value) {
    state = state.copyWith(maxPrice: value, loading: true);
    _later();
  }

  void setSort(SortBy value) {
    state = state.copyWith(sort: value, loading: true);
    unawaited(_search());
  }

  Future<void> saveSearch() =>
      ref.read(historyRepositoryProvider.notifier).addSearch(state.query);

  Future<void> clearHistory() =>
      ref.read(historyRepositoryProvider.notifier).clearSearches();

  void _later() {
    _generation++;
    _typing?.cancel();
    _typing = Timer(_typingPause, _search);
  }

  DestinationQuery get _query => (
    text: state.query,
    category: state.category,
    maxPrice: state.anyPrice ? null : state.maxPrice,
    sort: state.sort,
  );

  /// Loads the first page for the filters as they are now.
  Future<void> _search() async {
    _typing?.cancel();
    if (!ref.mounted) return;
    final generation = ++_generation;
    final page = await ref
        .read(destinationSearchRepositoryProvider)
        .search(_query);
    if (!ref.mounted || generation != _generation) return;
    state = state.copyWith(
      results: page.results,
      loading: false,
      loadingMore: false,
      hasMore: page.hasMore,
      offline: page.offline,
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
          .search(_query, offset: state.results.length, offline: state.offline);
    } on Exception {
      // The button stays, so it can be tried again.
    }
    if (!ref.mounted || generation != _generation) return true;
    if (page == null) {
      state = state.copyWith(loadingMore: false);
      return false;
    }
    final shown = {for (final d in state.results) d.id};
    state = state.copyWith(
      results: [
        ...state.results,
        ...page.results.where((d) => !shown.contains(d.id)),
      ],
      loadingMore: false,
      hasMore: page.hasMore,
    );
    return true;
  }
}
