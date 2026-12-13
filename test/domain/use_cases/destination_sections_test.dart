import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';

const _istanbul = UserLocation(lat: 41.0082, lng: 28.9784, label: 'Istanbul');

void main() {
  List<String> ids(DestinationSection section, [String category = 'All']) =>
      destinationsIn(
        section,
        sampleDestinations,
        category: category,
        from: _istanbul,
      ).map((d) => d.id).toList();

  test('nearby lists the closest first and leaves out far places', () {
    final nearby = ids(DestinationSection.nearby);

    expect(nearby.first, 'cappadocia');
    expect(nearby, isNot(contains('bali')));
  });

  test('nearby is measured from the given location', () {
    final places = destinationsIn(
      DestinationSection.nearby,
      sampleDestinations,
      from: const UserLocation(lat: -8.65, lng: 115.22, label: 'Denpasar'),
    );

    expect(places.first.id, 'bali');
  });

  test('nearby shows the closest places when none are in range', () {
    final places = destinationsIn(
      DestinationSection.nearby,
      sampleDestinations,
      from: const UserLocation(lat: -85, lng: 0, label: 'Antarctica'),
    );

    expect(places, hasLength(6));
  });

  test('nothing is nearby without a location', () {
    expect(
      destinationsIn(DestinationSection.nearby, sampleDestinations),
      isEmpty,
    );
    // Recommended still works, from ratings and views alone.
    expect(
      destinationsIn(DestinationSection.recommended, sampleDestinations),
      hasLength(sampleDestinations.length),
    );
  });

  test('nearby follows the category', () {
    expect(ids(DestinationSection.nearby, 'Islands'), ['santorini']);
  });

  List<String> recommended({
    List<String> viewed = const [],
    UserLocation from = _istanbul,
  }) => destinationsIn(
    DestinationSection.recommended,
    sampleDestinations,
    viewed: viewed,
    from: from,
  ).map((d) => d.id).toList();

  test('recommended ranks every place, none left out', () {
    expect(recommended(), hasLength(sampleDestinations.length));
  });

  test('recommended leans to places near you', () {
    const denpasar = UserLocation(lat: -8.65, lng: 115.22, label: 'Denpasar');

    expect(recommended(from: denpasar).first, 'bali');
  });

  test('a viewed place and places near it move up', () {
    final plain = recommended();
    final after = recommended(viewed: ['bali']);
    int rank(List<String> list, String id) => list.indexOf(id);

    // Bali was viewed: it moves up.
    expect(rank(after, 'bali'), lessThan(rank(plain, 'bali')));
    // Phuket is the nearest other place to Bali: it moves up too.
    expect(rank(after, 'phuket'), lessThan(rank(plain, 'phuket') - 2));
  });

  test('the latest view counts more than an older one', () {
    final baliLatest = recommended(viewed: ['bali', 'eiffel']);
    final eiffelLatest = recommended(viewed: ['eiffel', 'bali']);

    expect(
      baliLatest.indexOf('bali'),
      lessThanOrEqualTo(eiffelLatest.indexOf('bali')),
    );
  });

  test('a well reviewed place beats a poorly reviewed one next to it', () {
    // Both are in Paris, a few kilometres apart.
    final eiffel = sampleDestinations.firstWhere((d) => d.id == 'eiffel');
    final louvre = sampleDestinations.firstWhere((d) => d.id == 'louvre');
    final places = destinationsIn(DestinationSection.recommended, [
      eiffel.withRating(rating: 1.5, reviews: 50),
      louvre.withRating(rating: 4.8, reviews: 50),
    ]);

    expect(places.first.id, 'louvre');
  });

  test('recommended follows the category', () {
    final places = destinationsIn(
      DestinationSection.recommended,
      sampleDestinations,
      category: 'Islands',
    );

    expect(places, isNotEmpty);
    expect(places.every((d) => d.category == 'Islands'), isTrue);
  });

  test('favorites start with the most reviewed', () {
    expect(ids(DestinationSection.favorites).first, 'cappadocia');
  });
}
