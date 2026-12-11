import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';

class HistoryRepositoryLocal extends HistoryRepository {
  HistoryRepositoryLocal({required LocalStorageService storage})
    : _storage = storage,
      _viewed = storage.getStringList(_viewedKey) ?? [],
      _searches = storage.getStringList(_searchKey) ?? [];

  static const _viewedKey = 'recentlyViewed';
  static const _searchKey = 'recentSearches';

  final LocalStorageService _storage;
  List<String> _viewed;
  List<String> _searches;

  @override
  List<String> get recentlyViewedIds => List.unmodifiable(_viewed);

  @override
  List<String> get recentSearches => List.unmodifiable(_searches);

  @override
  Future<void> addViewed(String id) async {
    _viewed = [id, ..._viewed.where((e) => e != id)].take(6).toList();
    notifyListeners();
    await _storage.setStringList(_viewedKey, _viewed);
  }

  @override
  Future<void> addSearch(String query) async {
    final term = query.trim();
    if (term.isEmpty) return;
    _searches = [term, ..._searches.where((e) => e != term)].take(5).toList();
    notifyListeners();
    await _storage.setStringList(_searchKey, _searches);
  }

  @override
  Future<void> clearSearches() async {
    _searches = [];
    notifyListeners();
    await _storage.remove(_searchKey);
  }
}
