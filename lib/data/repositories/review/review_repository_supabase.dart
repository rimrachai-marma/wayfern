import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/repositories/review/review_repository.dart';
import 'package:wayfern/data/services/sample_reviews.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/review.dart';

/// Reviews shared by everyone. The samples are shown after the real ones.
class ReviewRepositorySupabase extends ReviewRepository {
  Future<void> _loading = Future.value();

  SupabaseService get _supabase => ref.read(supabaseServiceProvider)!;

  @override
  Reviews build() {
    // Runs again whenever someone logs in or out, which changes which
    // reviews are "mine".
    ref.watch(authRepositoryProvider.select((auth) => auth.account?.email));
    _loading = _load();
    return (mine: const [], others: sampleReviews);
  }

  @override
  Future<void> save(Review review) async {
    // Let the first download finish, so it cannot overwrite this review.
    await _loading;
    await _supabase.upsertReview({
      'destination_id': review.destinationId,
      'author': review.author,
      'rating': review.rating,
      'comment': review.comment,
      'updated_at': review.date.toUtc().toIso8601String(),
    });
    state = (
      mine: List.unmodifiable([review, ..._without(review.destinationId)]),
      others: state.others,
    );
  }

  @override
  Future<void> delete(String destinationId) async {
    await _loading;
    await _supabase.deleteReview(destinationId);
    state = (
      mine: List.unmodifiable(_without(destinationId)),
      others: state.others,
    );
  }

  List<Review> _without(String destinationId) => [
    for (final review in state.mine)
      if (review.destinationId != destinationId) review,
  ];

  Future<void> _load() async {
    try {
      final rows = await _supabase.fetchReviews();
      final myId = _supabase.currentUser?.id;
      state = (
        mine: List.unmodifiable([
          for (final row in rows)
            if (row['user_id'] == myId) _fromRow(row),
        ]),
        others: List.unmodifiable([
          for (final row in rows)
            if (row['user_id'] != myId) _fromRow(row),
          ...sampleReviews,
        ]),
      );
    } on Exception catch (error) {
      debugPrint('Could not load reviews: $error');
    }
  }

  Review _fromRow(Map<String, dynamic> row) => Review(
    destinationId: row['destination_id'] as String,
    author: row['author'] as String,
    rating: row['rating'] as int,
    comment: row['comment'] as String,
    date: DateTime.parse(row['updated_at'] as String).toLocal(),
  );
}
