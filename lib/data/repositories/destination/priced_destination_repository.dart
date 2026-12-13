import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/use_cases/with_stay_prices.dart';

/// Wraps another repository and gives each destination its "from" price and
/// best offer, worked out from its hotel listings.
class PricedDestinationRepository extends DestinationRepository {
  PricedDestinationRepository(this._inner, this._listings);

  final DestinationRepository _inner;
  final ListingRepository _listings;

  List<Destination>? _source;
  List<Listing>? _listingsSeen;
  List<Destination> _priced = const [];

  @override
  List<Destination> get destinations {
    final source = _inner.destinations;
    final listings = _listings.all;
    // Worked out again only when the catalogue or the listings were replaced.
    if (!identical(source, _source) || !identical(listings, _listingsSeen)) {
      _source = source;
      _listingsSeen = listings;
      _priced = withStayPrices(source, listings);
    }
    return _priced;
  }

  @override
  Future<void> load() => _inner.load();
}
