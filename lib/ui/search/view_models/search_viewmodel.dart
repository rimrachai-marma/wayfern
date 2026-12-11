import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class SearchViewModel extends ViewModel {
  SearchViewModel({
    required DestinationRepository destinationRepository,
    required HistoryRepository historyRepository,
    String initialQuery = '',
    String initialCategory = allCategory,
  }) : _destinations = destinationRepository,
       _history = historyRepository,
       _query = initialQuery,
       _category = initialCategory,
       super([historyRepository]);

  static const minPrice = 50.0;
  static const priceCeiling = 350.0;

  final DestinationRepository _destinations;
  final HistoryRepository _history;
  String _query;
  String _category;
  double _maxPrice = priceCeiling;
  SortBy _sort = SortBy.popularity;

  String get query => _query;
  String get category => _category;
  double get maxPrice => _maxPrice;
  SortBy get sort => _sort;
  List<String> get recentSearches => _history.recentSearches;

  List<Destination> get results => searchDestinations(
    _destinations.destinations,
    query: _query,
    category: _category,
    maxPrice: _maxPrice,
    sort: _sort,
  );

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void selectCategory(String value) {
    _category = value;
    notifyListeners();
  }

  void setMaxPrice(double value) {
    _maxPrice = value;
    notifyListeners();
  }

  void setSort(SortBy value) {
    _sort = value;
    notifyListeners();
  }

  Future<void> saveSearch() => _history.addSearch(_query);

  Future<void> clearHistory() => _history.clearSearches();
}
