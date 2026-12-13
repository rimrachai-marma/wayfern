import 'package:wayfern/domain/models/review.dart';

enum ReviewSort { newest, highest, lowest }

/// A sorted copy. Reviews with the same stars come newest first.
List<Review> sortReviews(List<Review> reviews, ReviewSort sort) {
  int newestFirst(Review a, Review b) => b.date.compareTo(a.date);
  return [...reviews]..sort(
    (a, b) => switch (sort) {
      ReviewSort.newest => newestFirst(a, b),
      ReviewSort.highest =>
        b.rating != a.rating ? b.rating - a.rating : newestFirst(a, b),
      ReviewSort.lowest =>
        a.rating != b.rating ? a.rating - b.rating : newestFirst(a, b),
    },
  );
}
