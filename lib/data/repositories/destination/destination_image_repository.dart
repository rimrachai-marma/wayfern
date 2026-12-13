import 'package:wayfern/domain/models/destination_image.dart';

/// The photos of every destination, in the order they should be shown: the
/// first one of a destination is its cover.
abstract class DestinationImageRepository {
  /// Replaced, never changed, when new photos are loaded.
  Map<String, List<DestinationImage>> get byDestination;

  Future<void> load();
}
