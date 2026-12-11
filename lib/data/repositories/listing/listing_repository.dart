import 'package:wayfern/domain/models/listing.dart';

/// Source of hotels and activities.
abstract class ListingRepository {
  List<Listing> forDestination(String destinationId, ListingKind kind);
}
