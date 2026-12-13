import 'package:wayfern/data/repositories/listing/listing_repository.dart';
import 'package:wayfern/data/repositories/offer/offer_repository.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/models/offer.dart';
import 'package:wayfern/domain/use_cases/with_offers.dart';

/// Wraps another repository and gives every listing the best offer that is
/// running today, so a sale is set once in the offers table.
class OfferedListingRepository implements ListingRepository {
  OfferedListingRepository({
    required this._inner,
    required this._offers,
    required this._countryOf,
    required this._clock,
  });

  final ListingRepository _inner;
  final OfferRepository _offers;
  final String? Function(String destinationId) _countryOf;
  final DateTime Function() _clock;

  List<Listing>? _source;
  List<Offer>? _offersSeen;
  DateTime? _day;
  List<Listing> _offered = const [];

  @override
  List<Listing> get all {
    final source = _inner.all;
    final offers = _offers.offers;
    final now = _clock();
    final day = DateTime(now.year, now.month, now.day);
    // Worked out again only when the listings or offers were replaced, or the
    // day changed (an offer may start or end).
    if (!identical(source, _source) ||
        !identical(offers, _offersSeen) ||
        day != _day) {
      _source = source;
      _offersSeen = offers;
      _day = day;
      _offered = withOffers(source, offers, countryOf: _countryOf, today: day);
    }
    return _offered;
  }

  @override
  List<Listing> forDestination(String destinationId, ListingKind kind) => [
    for (final listing in all)
      if (listing.destinationId == destinationId && listing.kind == kind)
        listing,
  ];

  @override
  Future<void> load() => _inner.load();
}
