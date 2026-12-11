import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/data/services/sample_listings.dart';
import 'package:wayfern/domain/models/listing.dart';

class ListingRepositoryLocal implements ListingRepository {
  @override
  List<Listing> forDestination(String destinationId, ListingKind kind) => [
    for (final listing in sampleListings)
      if (listing.destinationId == destinationId && listing.kind == kind)
        listing,
  ];
}
