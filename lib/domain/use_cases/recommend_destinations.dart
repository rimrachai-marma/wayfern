import 'dart:math' as math;

import 'package:latlong2/latlong.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';

/// How much each signal counts. They add up to 1.
const _viewedWeight = 0.4;
const _ratingWeight = 0.3;
const _nearYouWeight = 0.3;

/// Distance at which "near you", or near a place you looked at, has faded to
/// about a third. The same reach as the home screen's nearby row.
const _nearKm = 3000.0;

/// The few places closest to a viewed one, within [_nearKm], are its
/// neighbours and get at least this much of its score. Plain distance is not
/// enough: places are spread thin, so even the closest can be far.
const _neighbourCount = 3;
const _neighbourScore = 0.8;

/// A rating counts for less while there are few reviews: it starts from
/// [_usualRating] as if [_usualReviews] people had given that.
const _usualRating = 3.5;
const _usualReviews = 2;

/// Ranks places by a mix of how close they are to you, how well they are
/// rated, and what you have looked at: the places you viewed, and places near
/// them. [viewed] holds destination ids, most recent first.
List<Destination> recommendDestinations(
  List<Destination> places, {
  required List<Destination> all,
  UserLocation? from,
  List<String> viewed = const [],
}) {
  const distance = Distance();
  double km(double lat1, double lng1, double lat2, double lng2) =>
      distance(LatLng(lat1, lng1), LatLng(lat2, lng2)) / 1000;

  final byId = {for (final d in all) d.id: d};
  final seen = [
    for (final id in viewed)
      if (byId[id] != null) byId[id]!,
  ];

  // Counts for nothing until there is a location.
  double nearYou(Destination d) => from == null
      ? 0
      : math.exp(-km(from.lat, from.lng, d.lat, d.lng) / _nearKm);

  double rating(Destination d) =>
      (d.rating * d.reviews + _usualRating * _usualReviews) /
      (d.reviews + _usualReviews) /
      5;

  final neighbours = {
    for (final other in seen)
      other.id:
          (all
                  .where((d) => d.id != other.id)
                  .map((d) => (d.id, km(other.lat, other.lng, d.lat, d.lng)))
                  .where((n) => n.$2 <= _nearKm)
                  .toList()
                ..sort((a, b) => a.$2.compareTo(b.$2)))
              .take(_neighbourCount)
              .map((n) => n.$1)
              .toSet(),
  };

  // The closest match among what was viewed; the latest views count most.
  double fromViews(Destination d) {
    var best = 0.0;
    for (final (index, other) in seen.indexed) {
      final recency = 1 / (1 + 0.35 * index);
      var closeness = 1.0;
      if (other.id != d.id) {
        closeness = math.exp(-km(other.lat, other.lng, d.lat, d.lng) / _nearKm);
        if (neighbours[other.id]!.contains(d.id)) {
          closeness = math.max(closeness, _neighbourScore);
        }
      }
      best = math.max(best, recency * closeness);
    }
    return best;
  }

  final scores = {
    for (final d in places)
      d.id:
          _viewedWeight * fromViews(d) +
          _ratingWeight * rating(d) +
          _nearYouWeight * nearYou(d),
  };
  // Equal scores keep the order the places came in.
  final ranked = [...places.indexed]
    ..sort((a, b) {
      final byScore = scores[b.$2.id]!.compareTo(scores[a.$2.id]!);
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
  return [for (final (_, d) in ranked) d];
}
