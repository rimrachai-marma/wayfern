import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';
import 'package:wayfern/domain/use_cases/with_stay_prices.dart';
import 'package:wayfern/ui/search/view_models/search_viewmodel.dart';

Listing listing(
  String id,
  String destination,
  ListingKind kind,
  int price, {
  int discount = 0,
}) => Listing(
  id: id,
  destinationId: destination,
  kind: kind,
  name: id,
  price: price,
  description: '',
  discount: discount,
);

void main() {
  final bali = sampleDestinations.firstWhere((d) => d.id == 'bali');
  final phuket = sampleDestinations.firstWhere((d) => d.id == 'phuket');

  test('the price is the cheapest hotel and the offer is the best one', () {
    final priced = withStayPrices(
      [bali],
      [
        listing('h1', 'bali', ListingKind.hotel, 95, discount: 10),
        listing('h2', 'bali', ListingKind.hotel, 28),
        listing('h3', 'bali', ListingKind.hotel, 60, discount: 25),
      ],
    );

    expect(priced.single.price, 28);
    expect(priced.single.discount, 25);
    expect(priced.single.hasPrice, isTrue);
  });

  test('only hotels set the price, and only for their own destination', () {
    final priced = withStayPrices(
      [bali, phuket],
      [
        listing('a1', 'bali', ListingKind.activity, 5),
        listing('p1', 'phuket', ListingKind.hotel, 55),
      ],
    );

    final byId = {for (final d in priced) d.id: d};
    expect(byId['bali']!.price, 0);
    expect(byId['bali']!.hasPrice, isFalse);
    expect(byId['phuket']!.price, 55);
  });

  test('the old numbers on a destination are ignored', () {
    // The sample destination says 85, but there is no hotel.
    expect(phuket.price, isNot(0));
    final priced = withStayPrices([phuket], const []);

    expect(priced.single.price, 0);
    expect(priced.single.discount, 0);
  });

  test('a budget leaves out places with no price, a sort puts them last', () {
    final noPrice = bali.withStay(price: 0, discount: 0);
    final cheap = phuket.withStay(price: 40, discount: 0);

    expect(
      searchDestinations([noPrice, cheap], maxPrice: 500).map((d) => d.id),
      ['phuket'],
    );
    expect(searchDestinations([noPrice, cheap]).map((d) => d.id), hasLength(2));
    expect(
      searchDestinations([noPrice, cheap], sort: SortBy.price).map((d) => d.id),
      ['phuket', 'bali'],
    );
  });

  test(
    'the price after offer is the cheapest hotel once its own offer is off',
    () {
      final priced = withStayPrices(
        [bali],
        [
          // 100 less 50% is 50; the cheaper-looking 80 with no offer stays 80.
          listing('a', 'bali', ListingKind.hotel, 100, discount: 50),
          listing('b', 'bali', ListingKind.hotel, 80),
          listing('c', 'bali', ListingKind.activity, 10, discount: 50),
        ],
      );

      expect(priced.single.price, 80);
      expect(priced.single.priceAfterOffer, 50);
      expect(priced.single.lowestPrice, 50);
    },
  );

  test('a budget and a sort use the price after the offer', () {
    // 55 with 20% off is 44; 50 with no offer stays 50.
    final offered = phuket.withStay(price: 55, discount: 20);
    final plain = bali.withStay(price: 50, discount: 0);

    expect(offered.lowestPrice, closeTo(44, 0.001));
    expect(
      searchDestinations([offered, plain], maxPrice: 45).map((d) => d.id),
      ['phuket'],
    );
    expect(
      searchDestinations([plain, offered], sort: SortBy.price).map((d) => d.id),
      ['phuket', 'bali'],
    );
  });

  test('the slider range follows the real prices in whole tens', () {
    final range = SearchViewModel.priceRangeOf([
      phuket.withStay(price: 55, discount: 20), // 44
      bali.withStay(price: 28, discount: 0), // 28
      sampleDestinations.last.withStay(price: 110, discount: 0),
      sampleDestinations.first.withStay(price: 0, discount: 0), // no price
    ]);

    expect(range.min, 20);
    expect(range.max, 110);
  });

  test('one price alone still gives a slider with room to move', () {
    final range = SearchViewModel.priceRangeOf([
      phuket.withStay(price: 50, discount: 0),
    ]);

    expect(range.min, 50);
    expect(range.max, 60);
  });
}
