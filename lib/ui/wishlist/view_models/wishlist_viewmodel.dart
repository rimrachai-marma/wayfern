import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class WishlistViewModel extends ViewModel {
  WishlistViewModel({
    required FavoriteRepository favoriteRepository,
    required DestinationRepository destinationRepository,
  }) : _favorites = favoriteRepository,
       _destinations = destinationRepository,
       super([favoriteRepository]);

  final FavoriteRepository _favorites;
  final DestinationRepository _destinations;

  List<Destination> get saved =>
      _favorites.ids.map(_destinations.findById).nonNulls.toList();
}
