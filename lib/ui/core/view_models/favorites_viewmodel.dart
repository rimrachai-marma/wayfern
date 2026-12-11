import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

/// Shared by every heart button in the app.
class FavoritesViewModel extends ViewModel {
  FavoritesViewModel({required FavoriteRepository favoriteRepository})
    : _favorites = favoriteRepository,
      super([favoriteRepository]);

  final FavoriteRepository _favorites;

  bool isFavorite(String id) => _favorites.ids.contains(id);

  Future<void> toggle(String id) => _favorites.toggle(id);
}
