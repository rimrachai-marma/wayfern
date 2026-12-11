import 'package:wayfern/data/repositories/auth/auth_repository.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

class ProfileViewModel extends ViewModel {
  ProfileViewModel({
    required AuthRepository authRepository,
    required FavoriteRepository favoriteRepository,
  }) : _auth = authRepository,
       _favorites = favoriteRepository,
       super([authRepository, favoriteRepository]);

  final AuthRepository _auth;
  final FavoriteRepository _favorites;

  String get name => _auth.account?.name ?? 'Guest traveler';
  String get email => _auth.account?.email ?? 'Not signed in';
  bool get isGuest => _auth.isGuest;
  int get favoriteCount => _favorites.ids.length;

  Future<void> signOut() => _auth.signOut();
}
