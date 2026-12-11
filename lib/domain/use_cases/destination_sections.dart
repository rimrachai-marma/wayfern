import 'package:latlong2/latlong.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

/// The curated rows on the home screen. Each has its own "See All" page.
enum DestinationSection {
  nearby('Nearby Destinations'),
  recommended('Recommended Places'),
  favorites('Traveler Favorites');

  const DestinationSection(this.title);

  final String title;
}

const _nearbyRadiusKm = 3000;

/// Shown when nothing is within the radius.
const _closestCount = 6;
const _recommendedRating = 4.8;
const _favoriteReviews = 2000;

/// The destinations belonging to [section], best match first.
List<Destination> destinationsIn(
  DestinationSection section,
  List<Destination> all, {
  String category = allCategory,
  UserLocation from = UserLocation.fallback,
}) {
  const distance = Distance();
  final origin = LatLng(from.lat, from.lng);
  double kmAway(Destination d) => distance(origin, LatLng(d.lat, d.lng)) / 1000;

  // Sorted by number of reviews.
  final inCategory = searchDestinations(all, category: category);
  List<Destination> nearest() {
    final byDistance = [...inCategory]
      ..sort((a, b) => kmAway(a).compareTo(kmAway(b)));
    final within = byDistance
        .where((d) => kmAway(d) <= _nearbyRadiusKm)
        .toList();
    return within.isEmpty ? byDistance.take(_closestCount).toList() : within;
  }

  return switch (section) {
    DestinationSection.nearby => nearest(),
    DestinationSection.recommended =>
      inCategory.where((d) => d.rating >= _recommendedRating).toList()
        ..sort((a, b) => b.rating.compareTo(a.rating)),
    DestinationSection.favorites =>
      inCategory.where((d) => d.reviews >= _favoriteReviews).toList(),
  };
}
