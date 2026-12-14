import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository_supabase.dart';
import 'package:wayfern/domain/use_cases/search_destinations.dart';

import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  const query = (
    text: 'a',
    category: 'All',
    maxPrice: 90.0,
    sort: SortBy.price,
  );
  late FakeSupabaseService supabase;
  late DestinationSearchRepositorySupabase repository;

  setUp(() {
    supabase = FakeSupabaseService();
    repository = DestinationSearchRepositorySupabase(
      supabase: supabase,
      fallback: DestinationSearchRepositoryLocal(
        destinations: DestinationRepositoryLocal(),
      ),
    );
    for (var i = 0; i < 25; i++) {
      supabase.searchRows.add({
        'id': 'place-$i',
        'name': 'Place $i',
        'city': 'City',
        'country': 'Country',
        'category': 'City',
        'currency': 'Euro (EUR)',
        'language': 'French',
        'lat': 1,
        'lng': 2,
        'description': 'x',
        'best_time': 'x',
        'time_zone': 'x',
        'tip': 'x',
        'rating': 4.5,
        'reviews': 2,
        'price': 100,
        'discount': 20,
        'price_after_offer': 80,
        'image_url': 'https://example.com/a.jpg',
        'photos': [
          {'url': 'https://example.com/a.jpg', 'credit': 'Sam'},
        ],
      });
    }
  });

  test('the database gets the filters and answers 20 at a time', () async {
    final first = await repository.search(query);
    final second = await repository.search(query, offset: 20);

    expect(supabase.lastSearch, {
      'text': 'a',
      'category': 'All',
      'sort': 'price',
      'maxPrice': 90.0,
    });
    expect((first.results.length, first.hasMore), (20, true));
    expect((second.results.length, second.hasMore), (5, false));

    final place = first.results.first;
    expect((place.price, place.discount, place.lowestPrice), (100, 20, 80));
    expect((place.rating, place.reviews), (4.5, 2));
    expect(place.photos.single.credit, 'Sam');
  });

  test('without internet the copy on the device is searched', () async {
    supabase.offline = true;

    final page = await repository.search(query);

    expect(page.offline, isTrue);
    expect(page.results, isNotEmpty);
    expect(page.results.every((d) => d.lowestPrice <= 90), isTrue);
  });

  test('a later page that fails is reported, not made up', () async {
    await repository.search(query);
    supabase.offline = true;

    await expectLater(repository.search(query, offset: 20), throwsException);
  });
}
