import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/trip.dart';

final tripsViewModelProvider =
    NotifierProvider.autoDispose<TripsViewModel, List<Trip>>(
      TripsViewModel.new,
    );

class TripsViewModel extends Notifier<List<Trip>> {
  @override
  List<Trip> build() => ref.watch(tripRepositoryProvider);

  DateTime get today {
    final now = ref.read(clockProvider)();
    return DateTime(now.year, now.month, now.day);
  }

  /// Creates an empty trip covering [start] to [end] and returns its id.
  String create({
    required String name,
    required DateTime start,
    required DateTime end,
  }) {
    final length =
        DateTime.utc(
          end.year,
          end.month,
          end.day,
        ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
        1;
    final id = 'trip${ref.read(clockProvider)().microsecondsSinceEpoch}';
    unawaited(
      ref
          .read(tripRepositoryProvider.notifier)
          .save(
            Trip(
              id: id,
              name: name.trim(),
              start: start,
              days: List.generate(length.clamp(1, Trip.maxDays), (_) => []),
            ),
          ),
    );
    return id;
  }
}
