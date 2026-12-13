import 'package:flutter_riverpod/flutter_riverpod.dart';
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
}

class SearchViewModel extends Notifier<SearchState> {
  SearchViewModel(this.args);

  /// The slider steps in whole tens of dollars.
  static const priceStep = 10.0;

  late ({double min, double max}) _range;

  final SearchArgs args;

  @override
  SearchState build() {
    ref.listen(historyRepositoryProvider, (_, _) => _update());
    _range = priceRangeOf(ref.read(destinationRepositoryProvider).destinations);
    return _stateFor(
      query: args.query,
      category: args.category,
      maxPrice: _range.max,
      sort: SortBy.popularity,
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

  void setQuery(String value) => _update(query: value);

  void selectCategory(String value) => _update(category: value);

  void setMaxPrice(double value) => _update(maxPrice: value);

  void setSort(SortBy value) => _update(sort: value);

  Future<void> saveSearch() =>
      ref.read(historyRepositoryProvider.notifier).addSearch(state.query);

  Future<void> clearHistory() =>
      ref.read(historyRepositoryProvider.notifier).clearSearches();

  void _update({
    String? query,
    String? category,
    double? maxPrice,
    SortBy? sort,
  }) {
    state = _stateFor(
      query: query ?? state.query,
      category: category ?? state.category,
      maxPrice: maxPrice ?? state.maxPrice,
      sort: sort ?? state.sort,
    );
  }

  SearchState _stateFor({
    required String query,
    required String category,
    required double maxPrice,
    required SortBy sort,
  }) => SearchState(
    query: query,
    category: category,
    maxPrice: maxPrice,
    priceRange: _range,
    sort: sort,
    recentSearches: ref.read(historyRepositoryProvider).searches,
    results: searchDestinations(
      ref.read(destinationRepositoryProvider).destinations,
      query: query,
      category: category,
      maxPrice: maxPrice >= _range.max ? double.infinity : maxPrice,
      sort: sort,
    ),
  );
}
