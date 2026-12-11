import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/review.dart';

final reviewsViewModelProvider = NotifierProvider.autoDispose
    .family<ReviewsViewModel, ReviewsState, String>(ReviewsViewModel.new);

typedef ReviewsState = ({Review? mine, List<Review> others});

class ReviewsViewModel extends Notifier<ReviewsState> {
  ReviewsViewModel(this.destinationId);

  final String destinationId;

  @override
  ReviewsState build() {
    final reviews = ref.watch(reviewRepositoryProvider);
    bool here(Review review) => review.destinationId == destinationId;
    return (
      mine: reviews.mine.where(here).firstOrNull,
      others: reviews.others.where(here).toList(),
    );
  }

  Future<void> save({required int rating, required String comment}) {
    final account = ref.read(authRepositoryProvider).account;
    return ref
        .read(reviewRepositoryProvider.notifier)
        .save(
          Review(
            destinationId: destinationId,
            author: account?.name ?? 'Guest traveler',
            rating: rating,
            comment: comment.trim(),
            date: ref.read(clockProvider)(),
          ),
        );
  }

  Future<void> delete() =>
      ref.read(reviewRepositoryProvider.notifier).delete(destinationId);
}
