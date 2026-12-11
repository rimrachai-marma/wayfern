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
    required this.sort,
    required this.recentSearches,
    required this.results,
  });

  final String query;
  final String category;
  final double maxPrice;
  final SortBy sort;
  final List<String> recentSearches;
  final List<Destination> results;
}

class SearchViewModel extends Notifier<SearchState> {
  SearchViewModel(this.args);

  static const minPrice = 50.0;
  static const priceCeiling = 350.0;

  final SearchArgs args;

  @override
  SearchState build() {
    ref.listen(historyRepositoryProvider, (_, _) => _update());
    return _stateFor(
      query: args.query,
      category: args.category,
      maxPrice: priceCeiling,
      sort: SortBy.popularity,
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
    sort: sort,
    recentSearches: ref.read(historyRepositoryProvider).searches,
    results: searchDestinations(
      ref.read(destinationRepositoryProvider).destinations,
      query: query,
      category: category,
      maxPrice: maxPrice,
      sort: sort,
    ),
  );
}
