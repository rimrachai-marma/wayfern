import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/domain/models/trip.dart';

/// The user's trips, newest first.
abstract class TripRepository extends Notifier<List<Trip>> {
  /// Adds the trip, or replaces the one with the same id.
  Future<void> save(Trip trip);

  Future<void> delete(String id);
}
