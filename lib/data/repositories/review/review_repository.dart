import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/review.dart';

/// All reviews. The user has at most one per destination.
typedef Reviews = ({List<Review> mine, List<Review> others});

abstract class ReviewRepository extends Notifier<Reviews> {
  /// Adds the user's review, replacing any earlier one for that destination.
  Future<void> save(Review review);

  Future<void> delete(String destinationId);
}
