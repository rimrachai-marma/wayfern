import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/trip.dart';

final tripViewModelProvider = NotifierProvider.autoDispose
    .family<TripViewModel, TripState?, String>(TripViewModel.new);

/// The trip, with the places for each day in the same order as its ids. A place
/// is null if it is no longer in the catalogue.
typedef TripState = ({Trip trip, List<List<Destination?>> days});

/// A place that can be added to a day.
typedef PlaceChoice = ({Destination destination, bool saved});

/// The state is null when the trip no longer exists.
class TripViewModel extends Notifier<TripState?> {
  TripViewModel(this.tripId);

  final String tripId;

  @override
  TripState? build() {
    final trip = ref
        .watch(tripRepositoryProvider)
        .where((t) => t.id == tripId)
        .firstOrNull;
    if (trip == null) return null;
    final destinations = ref.watch(destinationRepositoryProvider);
    // The list of places to add needs every place.
    scheduleMicrotask(() => unawaited(destinations.loadAll()));
    return (
      trip: trip,
      days: [
        for (final day in trip.days) day.map(destinations.findById).toList(),
      ],
    );
  }

  /// Places not yet on that day, saved ones first.
  List<PlaceChoice> choicesFor(int day) {
    final taken = state?.trip.days[day] ?? const [];
    final favorites = ref.read(favoriteRepositoryProvider);
    final choices = [
      for (final d in ref.read(destinationRepositoryProvider).destinations)
        if (!taken.contains(d.id))
          (destination: d, saved: favorites.contains(d.id)),
    ];
    return [
      ...choices.where((c) => c.saved),
      ...choices.where((c) => !c.saved),
    ];
  }

  Future<void> edit({
    required String name,
    required DateTime start,
    required DateTime end,
  }) => _update((trip) => trip.edit(name: name.trim(), start: start, end: end));

  Future<void> addStop(int day, String destinationId) =>
      _update((trip) => trip.addStop(day, destinationId));

  Future<void> removeStop(int day, int index) =>
      _update((trip) => trip.removeStop(day, index));

  Future<void> moveStop(int day, int index, int by) =>
      _update((trip) => trip.moveStop(day, index, by));

  Future<void> delete() =>
      ref.read(tripRepositoryProvider.notifier).delete(tripId);

  Future<void> _update(Trip Function(Trip trip) change) async {
    final current = state;
    if (current == null) return;
    await ref.read(tripRepositoryProvider.notifier).save(change(current.trip));
  }
}
