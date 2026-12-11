import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/data/services/local_storage_service.dart';

class FavoriteRepositoryLocal extends FavoriteRepository {
  FavoriteRepositoryLocal({required LocalStorageService storage})
    : _storage = storage,
      _ids = {...?storage.getStringList(_key)};

  static const _key = 'favorites';

  final LocalStorageService _storage;
  final Set<String> _ids;

  @override
  Set<String> get ids => Set.unmodifiable(_ids);

  @override
  Future<void> toggle(String id) async {
    if (!_ids.remove(id)) _ids.add(id);
    notifyListeners();
    await _storage.setStringList(_key, _ids.toList());
  }
}
