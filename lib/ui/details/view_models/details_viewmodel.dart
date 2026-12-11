import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';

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

    const distance = Distance();
    final here = LatLng(destination.lat, destination.lng);
    return [
      for (final other in ref.watch(destinationRepositoryProvider).destinations)
        if (other.id != destination.id && other.country == destination.country)
          (
            destination: other,
            distanceKm: (distance(here, LatLng(other.lat, other.lng)) / 1000)
                .round(),
          ),
    ].take(3).toList();
  }

  String get shareText =>
      '${destination.name}, ${destination.location}. Found on Wayfern.';
}
