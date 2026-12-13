import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/review.dart';
import 'package:wayfern/domain/use_cases/with_ratings.dart';

void main() {
  Review review(String id, int rating, {bool sample = false}) => Review(
    destinationId: id,
    author: 'A',
    rating: rating,
    comment: 'Nice',
    date: DateTime(2026),
    isSample: sample,
  );

  test('rating is the average and reviews is the count', () {
    final rated = withRatings(sampleDestinations, [
      review('bali', 5),
      review('bali', 4),
      review('bali', 4),
    ], countSamples: false);

    final bali = rated.firstWhere((d) => d.id == 'bali');
    expect(bali.rating, 4.3);
    expect(bali.reviews, 3);
    expect(bali.hasReviews, isTrue);
  });

  test('a destination nobody reviewed has no rating', () {
    final rated = withRatings(sampleDestinations, [
      review('bali', 5),
    ], countSamples: false);

    final phuket = rated.firstWhere((d) => d.id == 'phuket');
    expect(phuket.rating, 0);
    expect(phuket.reviews, 0);
    expect(phuket.hasReviews, isFalse);
  });

  test('sample reviews count only when asked to', () {
    final reviews = [review('bali', 5, sample: true), review('bali', 3)];

    final real = withRatings(
      sampleDestinations,
      reviews,
      countSamples: false,
    ).firstWhere((d) => d.id == 'bali');
    final demo = withRatings(
      sampleDestinations,
      reviews,
      countSamples: true,
    ).firstWhere((d) => d.id == 'bali');

    expect((real.rating, real.reviews), (3.0, 1));
    expect((demo.rating, demo.reviews), (4.0, 2));
  });

  test('the old rating and count columns are ignored', () {
    // The sample bali says 4.8 with 1124 reviews.
    final rated = withRatings(sampleDestinations, [], countSamples: false);

    expect(rated.every((d) => d.rating == 0 && d.reviews == 0), isTrue);
  });
}
