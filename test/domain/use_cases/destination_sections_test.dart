import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';

void main() {
  List<String> ids(DestinationSection section, [String category = 'All']) =>
      destinationsIn(
        section,
        sampleDestinations,
        category: category,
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

  test('nearby follows the category', () {
    expect(ids(DestinationSection.nearby, 'Islands'), ['santorini']);
  });

  test('recommended holds only the highest rated', () {
    final places = destinationsIn(
      DestinationSection.recommended,
      sampleDestinations,
    );

    expect(places, isNotEmpty);
    expect(places.every((d) => d.rating >= 4.8), isTrue);
  });

  test('favorites start with the most reviewed', () {
    expect(ids(DestinationSection.favorites).first, 'cappadocia');
  });
}
