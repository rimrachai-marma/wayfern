import 'package:wayfern/domain/models/listing.dart';

/// Source of hotels, activities, packages and rides.
abstract class ListingRepository {
  /// Every listing, for working out prices. The list is replaced, never
  /// changed, when new listings are loaded.
  List<Listing> get all;

  List<Listing> forDestination(String destinationId, ListingKind kind);

  /// Downloads the latest listings. Does nothing in demo mode.
  Future<void> load();
}
