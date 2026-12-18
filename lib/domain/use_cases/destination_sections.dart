import 'package:latlong2/latlong.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/recommend_destinations.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

/// The curated rows on the home screen. Each has its own "See All" page.
enum DestinationSection {
  nearby('Nearby Destinations'),
  recommended('Recommended Places'),
  favorites('Traveler Favorites');

  const DestinationSection(this.title);

  final String title;
}

/// How far "nearby" reaches.
const nearbyRadiusKm = 3000;

/// Shown when nothing is within the radius.
const closestCount = 6;

/// The destinations belonging to [section], best match first.
List<Destination> destinationsIn(
  DestinationSection section,
  List<Destination> all, {
  String category = allCategory,
  UserLocation? from,
  List<String> viewed = const [],
}) {
  // Sorted by number of reviews.
  final inCategory = searchDestinations(all, category: category);
  List<Destination> nearest() {
    // Without a location nothing is "nearby".
    if (from == null) return const [];
    const distance = Distance();
    final origin = LatLng(from.lat, from.lng);
    double kmAway(Destination d) =>
        distance(origin, LatLng(d.lat, d.lng)) / 1000;
    final byDistance = [...inCategory]
      ..sort((a, b) => kmAway(a).compareTo(kmAway(b)));
    final within = byDistance
        .where((d) => kmAway(d) <= nearbyRadiusKm)
        .toList();
    return within.isEmpty ? byDistance.take(closestCount).toList() : within;
  }

  return switch (section) {
    DestinationSection.nearby => nearest(),
    // A mix of near you, rating, and what you viewed and places near it.
    DestinationSection.recommended => recommendDestinations(
      inCategory,
      all: all,
      from: from,
      viewed: viewed,
    ),
    // The most reviewed first, because inCategory is sorted that way.
    DestinationSection.favorites =>
      inCategory.where((d) => d.hasReviews).toList(),
  };
}
