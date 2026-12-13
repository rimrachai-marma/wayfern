import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/listing.dart';

/// Gives each destination its "from" price, best offer and price after the
/// offer, worked out from the
/// hotels listed there. A destination with no hotel gets 0 and 0.
List<Destination> withStayPrices(
  List<Destination> destinations,
  List<Listing> listings,
) {
  final cheapest = <String, int>{};
  final bestOffer = <String, int>{};
  final afterOffer = <String, double>{};
  for (final listing in listings) {
    if (!listing.isHotel) continue;
    final id = listing.destinationId;
    final price = cheapest[id];
    if (price == null || listing.price < price) cheapest[id] = listing.price;
    final offer = bestOffer[id] ?? 0;
    if (listing.discount > offer) bestOffer[id] = listing.discount;
    final now = listing.price * (100 - listing.discount) / 100;
    final low = afterOffer[id];
    if (low == null || now < low) afterOffer[id] = now;
  }
  return [
    for (final d in destinations)
      d.withStay(
        price: cheapest[d.id] ?? 0,
        discount: bestOffer[d.id] ?? 0,
        priceAfterOffer: afterOffer[d.id] ?? 0,
      ),
  ];
}
