import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/review.dart';

final reviewsViewModelProvider = NotifierProvider.autoDispose
    .family<ReviewsViewModel, ReviewsState, String>(ReviewsViewModel.new);

/// [canPost] is false for a guest when reviews are shared, because posting
/// needs an account.
typedef ReviewsState = ({Review? mine, List<Review> others, bool canPost});

class ReviewsViewModel extends Notifier<ReviewsState> {
  ReviewsViewModel(this.destinationId);

  final String destinationId;

  @override
  ReviewsState build() {
    final reviews = ref.watch(reviewRepositoryProvider);
    final account = ref.watch(authRepositoryProvider).account;
    final isDemo = ref.read(authRepositoryProvider.notifier).isDemo;
    bool here(Review review) => review.destinationId == destinationId;
    return (
      mine: reviews.mine.where(here).firstOrNull,
      others: reviews.others.where(here).toList(),
      canPost: isDemo || account != null,
    );
  }

  /// Returns false when the review could not be saved.
  Future<bool> save({required int rating, required String comment}) {
    final account = ref.read(authRepositoryProvider).account;
    var author = account?.name ?? 'Guest traveler';
    // An account without a name is named after its email. Others can read
    // reviews, so don't show that.
    if (account != null && author == account.email.split('@').first) {
      author = 'Traveler';
    }
    final review = Review(
      destinationId: destinationId,
      author: author,
      rating: rating,
      comment: comment.trim(),
      date: ref.read(clockProvider)(),
    );
    final repository = ref.read(reviewRepositoryProvider.notifier);
    return _attempt(() => repository.save(review));
  }

  /// Returns false when the review could not be deleted.
  Future<bool> delete() {
    final repository = ref.read(reviewRepositoryProvider.notifier);
    return _attempt(() => repository.delete(destinationId));
  }

  Future<bool> _attempt(Future<void> Function() change) async {
    try {
      await change();
      return true;
    } on Exception {
      return false;
    }
  }
}
