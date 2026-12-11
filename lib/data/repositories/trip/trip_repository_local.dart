import 'dart:convert';

import 'package:wayfern/data/repositories/trip/trip_repository.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/trip.dart';

class TripRepositoryLocal extends TripRepository {
  static const _key = 'trips';

  @override
  List<Trip> build() {
    final saved = ref.watch(localStorageServiceProvider).getStringList(_key);
    return List.unmodifiable([
      for (final entry in saved ?? <String>[])
        Trip.fromJson(jsonDecode(entry) as Map<String, dynamic>),
    ]);
  }

  @override
  Future<void> save(Trip trip) => _store(
    state.any((t) => t.id == trip.id)
        ? [for (final t in state) t.id == trip.id ? trip : t]
        : [trip, ...state],
  );

  @override
  Future<void> delete(String id) => _store([
    for (final trip in state)
      if (trip.id != id) trip,
  ]);

  Future<void> _store(List<Trip> trips) async {
    state = List.unmodifiable(trips);
    await ref.read(localStorageServiceProvider).setStringList(_key, [
      for (final trip in trips) jsonEncode(trip.toJson()),
    ]);
  }
}
