import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/data/services/service_providers.dart';

class FavoriteRepositoryLocal extends FavoriteRepository {
  static const _key = 'favorites';

  @override
  Set<String> build() => Set.unmodifiable({
    ...?ref.watch(localStorageServiceProvider).getStringList(_key),
  });

  @override
  Future<void> toggle(String id) async {
    final ids = {...state};
    if (!ids.remove(id)) ids.add(id);
    state = Set.unmodifiable(ids);
    await ref
        .read(localStorageServiceProvider)
        .setStringList(_key, ids.toList());
  }
}
