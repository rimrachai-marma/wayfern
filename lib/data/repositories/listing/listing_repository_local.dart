import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/data/services/sample_listings.dart';
import 'package:wayfern/domain/models/listing.dart';

/// Demo mode: the made-up listings that come with the app.
class ListingRepositoryLocal implements ListingRepository {
  @override
  List<Listing> get all => sampleListings;

  @override
  List<Listing> forDestination(String destinationId, ListingKind kind) => [
    for (final listing in sampleListings)
      if (listing.destinationId == destinationId && listing.kind == kind)
        listing,
  ];

  @override
  Future<void> load() async {}
}
