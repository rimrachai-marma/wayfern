import 'dart:async';

import 'package:latlong2/latlong.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/history/history_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/view_models/view_model.dart';

typedef NearbyPlace = ({Destination destination, int distanceKm});

class DetailsViewModel extends ViewModel {
  DetailsViewModel({
    required this.destination,
    required DestinationRepository destinationRepository,
    required HistoryRepository historyRepository,
  }) : _destinations = destinationRepository {
    // Deferred so listeners are not notified while widgets are building.
    scheduleMicrotask(() => historyRepository.addViewed(destination.id));
  }

  final Destination destination;
  final DestinationRepository _destinations;

  String get shareText =>
      '${destination.name}, ${destination.location}. Found on Wayfern.';

  /// Up to three other destinations in the same country.
  List<NearbyPlace> get nearby {
    const distance = Distance();
    final here = LatLng(destination.lat, destination.lng);
    return [
      for (final other in _destinations.destinations)
        if (other.id != destination.id && other.country == destination.country)
          (
            destination: other,
            distanceKm: (distance(here, LatLng(other.lat, other.lng)) / 1000)
                .round(),
          ),
    ].take(3).toList();
  }
}
