// LEARNING EXAMPLE: using the REST service from a repository
//
// Read data/services/destination_api_service.dart first.
//
// The app is layered like this:
//
//   Screen -> View model -> Repository -> Service -> Internet
//
// Screens only know about DestinationRepository. So you can swap Supabase for
// a REST API without changing a single screen.

/*
import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/services/destination_api_service.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/destination.dart';

class DestinationRepositoryRest extends DestinationRepository {
  DestinationRepositoryRest({required this._api});

  final DestinationApiService _api;

  // Shown until the request succeeds, so the app is never empty.
  List<Destination> _destinations = sampleDestinations;

  @override
  List<Destination> get destinations => _destinations;

  @override
  Future<void> load() async {
    try {
      final result = await _api.fetchAll();
      if (result.isNotEmpty) _destinations = result;
    } on Exception catch (error) {
      // No internet, too slow, or a bad status code.
      debugPrint('Could not load destinations: $error');
    }
  }
}
*/
