import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';

final wishlistViewModelProvider =
    NotifierProvider.autoDispose<WishlistViewModel, List<Destination>>(
      WishlistViewModel.new,
    );

/// The state is the saved destinations.
class WishlistViewModel extends Notifier<List<Destination>> {
  @override
  List<Destination> build() {
    final destinations = ref.watch(destinationRepositoryProvider);
    return ref
        .watch(favoriteRepositoryProvider)
        .map(destinations.findById)
        .nonNulls
        .toList();
  }
}
