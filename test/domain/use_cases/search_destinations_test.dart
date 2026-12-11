import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

void main() {
  test('finds destinations by country', () {
    final results = searchDestinations(sampleDestinations, query: 'france');

    expect(results, isNotEmpty);
    expect(results.every((d) => d.country == 'France'), isTrue);
  });

  test('applies category, budget and price sort', () {
    final results = searchDestinations(
      sampleDestinations,
      category: 'Islands',
      maxPrice: 250,
      sort: SortBy.price,
    );

    expect(results.map((d) => d.id), ['phuket', 'santorini']);
  });
}
