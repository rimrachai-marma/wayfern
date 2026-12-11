import 'dart:convert';

import 'package:wayfern/data/repositories/review/review_repository.dart';
import 'package:wayfern/data/services/sample_reviews.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/review.dart';

/// Keeps the user's reviews on the device, next to the sample ones.
class ReviewRepositoryLocal extends ReviewRepository {
  static const _key = 'reviews';

  @override
  Reviews build() {
    final saved = ref.watch(localStorageServiceProvider).getStringList(_key);
    return (
      mine: List.unmodifiable([
        for (final entry in saved ?? <String>[])
          Review.fromJson(jsonDecode(entry) as Map<String, dynamic>),
      ]),
      others: sampleReviews,
    );
  }

  @override
  Future<void> save(Review review) =>
      _store([review, ..._without(review.destinationId)]);

  @override
  Future<void> delete(String destinationId) => _store(_without(destinationId));

  List<Review> _without(String destinationId) => [
    for (final review in state.mine)
      if (review.destinationId != destinationId) review,
  ];

  Future<void> _store(List<Review> mine) async {
    state = (mine: List.unmodifiable(mine), others: state.others);
    await ref.read(localStorageServiceProvider).setStringList(_key, [
      for (final review in mine) jsonEncode(review.toJson()),
    ]);
  }
}
