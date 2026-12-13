import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/models/offer.dart';

/// Gives every listing the best offer that is running today and covers its
/// destination and kind. Offers never add up: the biggest one wins. A listing with no
/// offer gets 0.
List<Listing> withOffers(
  List<Listing> listings,
  List<Offer> offers, {
  required String? Function(String destinationId) countryOf,
  required DateTime today,
}) {
  final running = [
    for (final offer in offers)
      if (offer.runsOn(today)) offer,
  ];
  final best = <(String, ListingKind), int>{};

  int bestFor(String destinationId, ListingKind kind) =>
      best.putIfAbsent((destinationId, kind), () {
        final country = countryOf(destinationId);
        var percent = 0;
        for (final offer in running) {
          if (offer.percent > percent &&
              offer.appliesTo(
                destinationId: destinationId,
                country: country,
                kind: kind,
              )) {
            percent = offer.percent;
          }
        }
        return percent;
      });

  return [
    for (final listing in listings)
      listing.withDiscount(bestFor(listing.destinationId, listing.kind)),
  ];
}
