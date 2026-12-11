import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

/// Shared by every heart button in the app. The state is the saved ids.
final favoritesViewModelProvider =
    NotifierProvider<FavoritesViewModel, Set<String>>(FavoritesViewModel.new);

class FavoritesViewModel extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(favoriteRepositoryProvider);

  Future<void> toggle(String id) =>
      ref.read(favoriteRepositoryProvider.notifier).toggle(id);
}
