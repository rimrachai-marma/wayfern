import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/models/offer.dart';
import 'package:wayfern/domain/use_cases/with_offers.dart';

Listing listing(String id, String destination, ListingKind kind) => Listing(
  id: id,
  destinationId: destination,
  kind: kind,
  name: id,
  price: 100,
  description: '',
);

void main() {
  final listings = [
    listing('bali-hotel', 'bali', ListingKind.hotel),
    listing('bali-hike', 'bali', ListingKind.activity),
    listing('phuket-hotel', 'phuket', ListingKind.hotel),
    listing('paris-hotel', 'eiffel', ListingKind.hotel),
  ];
  const countries = {
    'bali': 'Indonesia',
    'phuket': 'Thailand',
    'eiffel': 'France',
  };
  final today = DateTime(2026, 12, 11);

  Map<String, int> apply(List<Offer> offers, {DateTime? on}) => {
    for (final l in withOffers(
      listings,
      offers,
      countryOf: (id) => countries[id],
      today: on ?? today,
    ))
      l.id: l.discount,
  };

  test('with no offer every listing gets 0', () {
    expect(apply(const []).values, everyElement(0));
  });

  test('an offer for everything reaches every kind of listing', () {
    final result = apply(const [
      Offer(name: 'Sale', percent: 20, scope: OfferScope.all),
    ]);

    expect(result.values, everyElement(20));
  });

  test('a country offer reaches only that country', () {
    final result = apply(const [
      Offer(
        name: 'Thai week',
        percent: 15,
        scope: OfferScope.country,
        countryName: 'thailand',
      ),
    ]);

    expect(result['phuket-hotel'], 15);
    expect(result['bali-hotel'], 0);
    expect(result['paris-hotel'], 0);
  });

  test('a destination offer reaches only that destination', () {
    final result = apply(const [
      Offer(
        name: 'Bali deal',
        percent: 25,
        scope: OfferScope.destination,
        destinationId: 'bali',
      ),
    ]);

    expect(result['bali-hotel'], 25);
    expect(result['bali-hike'], 25);
    expect(result['phuket-hotel'], 0);
  });

  test('offers do not add up: the biggest one wins', () {
    final result = apply(const [
      Offer(name: 'Sale', percent: 10, scope: OfferScope.all),
      Offer(
        name: 'Bali deal',
        percent: 25,
        scope: OfferScope.destination,
        destinationId: 'bali',
      ),
    ]);

    expect(result['bali-hotel'], 25);
    expect(result['phuket-hotel'], 10);
  });

  test('an offer only counts between its dates, both days included', () {
    final offers = [
      Offer(
        name: 'Winter',
        percent: 30,
        scope: OfferScope.all,
        startsOn: DateTime(2026, 12, 20),
        endsOn: DateTime(2026, 12, 31),
      ),
    ];

    expect(apply(offers, on: DateTime(2026, 12, 19))['bali-hotel'], 0);
    expect(apply(offers, on: DateTime(2026, 12, 20))['bali-hotel'], 30);
    expect(apply(offers, on: DateTime(2026, 12, 31, 23, 59))['bali-hotel'], 30);
    expect(apply(offers, on: DateTime(2027))['bali-hotel'], 0);
  });

  test('an offer for one kind leaves the other kinds alone', () {
    final result = apply(const [
      Offer(
        name: 'Stay week',
        percent: 20,
        scope: OfferScope.all,
        kind: ListingKind.hotel,
      ),
    ]);

    expect(result['bali-hotel'], 20);
    expect(result['phuket-hotel'], 20);
    expect(result['bali-hike'], 0);
  });

  test('a hotels-only offer and a bigger all-kinds offer: biggest wins', () {
    final result = apply(const [
      Offer(
        name: 'Stay week',
        percent: 20,
        scope: OfferScope.all,
        kind: ListingKind.hotel,
      ),
      Offer(
        name: 'Bali deal',
        percent: 30,
        scope: OfferScope.destination,
        destinationId: 'bali',
      ),
    ]);

    expect(result['bali-hotel'], 30);
    expect(result['bali-hike'], 30);
    expect(result['phuket-hotel'], 20);
  });

  test('reads an offer row, with its country and dates', () {
    final offer = Offer.fromJson({
      'name': 'Thai week',
      'percent': 15,
      'scope': 'country',
      'countries': {'name': 'Thailand'},
      'starts_on': '2026-12-01',
      'ends_on': null,
      'kind': 'hotel',
    });

    expect(offer.scope, OfferScope.country);
    expect(offer.countryName, 'Thailand');
    expect(offer.startsOn, DateTime(2026, 12));
    expect(offer.endsOn, isNull);
    expect(offer.kind, ListingKind.hotel);
  });
}
