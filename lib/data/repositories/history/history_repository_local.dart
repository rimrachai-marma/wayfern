import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/service_providers.dart';

class HistoryRepositoryLocal extends HistoryRepository {
  static const _viewedKey = 'recentlyViewed';
  static const _searchKey = 'recentSearches';

  LocalStorageService get _storage => ref.read(localStorageServiceProvider);

  @override
  History build() {
    final storage = ref.watch(localStorageServiceProvider);
    return (
      viewed: storage.getStringList(_viewedKey) ?? const [],
      searches: storage.getStringList(_searchKey) ?? const [],
    );
  }

  @override
  Future<void> addViewed(String id) async {
    final viewed = [id, ...state.viewed.where((e) => e != id)].take(6).toList();
    state = (viewed: viewed, searches: state.searches);
    await _storage.setStringList(_viewedKey, viewed);
  }

  @override
  Future<void> addSearch(String query) async {
    final term = query.trim();
    if (term.isEmpty) return;
    final searches = [
      term,
      ...state.searches.where((e) => e != term),
    ].take(5).toList();
    state = (viewed: state.viewed, searches: searches);
    await _storage.setStringList(_searchKey, searches);
  }

  @override
  Future<void> clearSearches() async {
    state = (viewed: state.viewed, searches: const []);
    await _storage.remove(_searchKey);
  }
}
