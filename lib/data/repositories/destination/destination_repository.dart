import 'package:wayfern/domain/models/destination.dart';

/// Source of the destination catalogue.
abstract class DestinationRepository {
  /// The destinations fetched by the last [load].
  List<Destination> get destinations;

  Future<void> load();

  /// Fetches one destination again, to pick up numbers that changed since
  /// [load], such as a rating after a new review. Does nothing where the
  /// numbers are worked out on the device.
  Future<void> refresh(String id) async {}

  /// Fetches every destination. Screens that need the whole list ask for it
  /// when they open; Home and the Map do not. Does nothing where the list is
  /// already complete.
  Future<void> loadAll() async {}

  /// Keeps database rows seen elsewhere (a page of search results) so a later
  /// [findById] does not have to ask again. Does nothing where all are held.
  void remember(List<Map<String, dynamic>> rows) {}

  /// True while the destination with this [id] is being fetched, so a screen
  /// can wait for it instead of saying it does not exist.
  bool isResolving(String id) => false;

  Destination? findById(String id) {
    for (final destination in destinations) {
      if (destination.id == id) return destination;
    }
    return null;
  }
}
