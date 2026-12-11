import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/forecast.dart';

/// Loading, forecast or error for one destination. No automatic retry: the
/// screen offers a button instead.
final weatherProvider = FutureProvider.autoDispose
    .family<Forecast, Destination>(
      (ref, destination) =>
          ref.watch(weatherRepositoryProvider).forecast(destination),
      retry: (_, _) => null,
    );
