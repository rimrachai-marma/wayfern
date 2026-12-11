import 'package:wayfern/domain/models/destination.dart';

/// Source of the destination catalogue.
abstract class DestinationRepository {
  /// The destinations fetched by the last [load].
  List<Destination> get destinations;

  Future<void> load();

  Destination? findById(String id) {
    for (final destination in destinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }
}
