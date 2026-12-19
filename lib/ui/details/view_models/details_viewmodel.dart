import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

typedef NearbyPlace = ({Destination destination, int distanceKm});

final detailsViewModelProvider = NotifierProvider.autoDispose
    .family<DetailsViewModel, List<NearbyPlace>, Destination>(
      DetailsViewModel.new,
    );

/// The state is up to three other destinations in the same country.
class DetailsViewModel extends Notifier<List<NearbyPlace>> {
  DetailsViewModel(this.destination);

  final Destination destination;

  @override
  List<NearbyPlace> build() {
    final history = ref.read(historyRepositoryProvider.notifier);
    // A provider may not change another one while it is being built.
    scheduleMicrotask(() => history.addViewed(destination.id));

    // The places already on the device show at once; the database then says
    // which others are in the country.
    scheduleMicrotask(() => unawaited(_loadFromDatabase()));
    return _inCountry(ref.watch(destinationRepositoryProvider).destinations);
  }

  List<NearbyPlace> _inCountry(List<Destination> places) {
    const distance = Distance();
    final here = LatLng(destination.lat, destination.lng);
    return [
      for (final other in places)
        if (other.id != destination.id && other.country == destination.country)
          (
            destination: other,
            distanceKm: (distance(here, LatLng(other.lat, other.lng)) / 1000)
                .round(),
          ),
    ].take(3).toList();
  }

  Future<void> _loadFromDatabase() async {
    final page = await ref.read(destinationSearchRepositoryProvider).search((
      text: destination.country,
      category: allCategory,
      maxPrice: null,
      sort: SortBy.popularity,
    ));
    if (!ref.mounted) return;
    final found = _inCountry(page.results);
    if (found.isNotEmpty) state = found;
  }

  String get shareText =>
      '${destination.name}, ${destination.location}. Found on Wayfern.';
}
