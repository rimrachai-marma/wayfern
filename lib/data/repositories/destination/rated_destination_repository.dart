import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/review.dart';
import 'package:wayfern/domain/use_cases/with_ratings.dart';

/// Wraps another repository and replaces each destination's rating and review
/// count with numbers worked out from the reviews, so they are never stale.
class RatedDestinationRepository extends DestinationRepository {
  RatedDestinationRepository(
    this._inner,
    this._reviews, {
    required this.countSamples,
  });

  final DestinationRepository _inner;
  final List<Review> _reviews;
  final bool countSamples;

  List<Destination>? _source;
  List<Destination> _rated = const [];

  @override
  List<Destination> get destinations {
    final source = _inner.destinations;
    // Worked out again only when the catalogue itself was replaced.
    if (!identical(source, _source)) {
      _source = source;
      _rated = withRatings(source, _reviews, countSamples: countSamples);
    }
    return _rated;
  }

  @override
  Future<void> load() => _inner.load();
}
