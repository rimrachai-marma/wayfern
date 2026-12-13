import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/review.dart';

/// Gives each destination the average and the number of its [reviews].
///
/// A destination nobody reviewed gets a rating of 0 and 0 reviews. Sample
/// reviews only count when [countSamples] is true (demo mode).
List<Destination> withRatings(
  List<Destination> destinations,
  Iterable<Review> reviews, {
  required bool countSamples,
}) {
  final total = <String, int>{};
  final count = <String, int>{};
  for (final review in reviews) {
    if (review.isSample && !countSamples) continue;
    total[review.destinationId] =
        (total[review.destinationId] ?? 0) + review.rating;
    count[review.destinationId] = (count[review.destinationId] ?? 0) + 1;
  }
  return [
    for (final destination in destinations)
      destination.withRating(
        rating: count.containsKey(destination.id)
            ? _round(total[destination.id]! / count[destination.id]!)
            : 0,
        reviews: count[destination.id] ?? 0,
      ),
  ];
}

double _round(double value) => (value * 10).round() / 10;
