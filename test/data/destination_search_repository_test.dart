import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_search_repository_supabase.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/domain/use_cases/destination_sections.dart';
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

  const home = UserLocation(lat: 1, lng: 2, label: 'Home');

  test('favorites ask for reviewed places, most reviewed first', () async {
    final page = await repository.section(DestinationSection.favorites);

    expect(supabase.lastSearch['sort'], 'popularity');
    expect(supabase.lastSearchExtras['onlyReviewed'], isTrue);
    expect((page.results.length, page.hasMore), (20, true));
  });

  test('recommended sends where you are and what you looked at', () async {
    await repository.section(
      DestinationSection.recommended,
      category: 'City',
      from: home,
      viewed: ['eiffel', 'bali'],
    );

    expect(supabase.lastSearch['sort'], 'recommended');
    expect(supabase.lastSearch['category'], 'City');
    expect(supabase.lastSearchExtras, {
      'from': 'Home',
      'viewed': ['eiffel', 'bali'],
      'onlyReviewed': false,
    });
  });

  test('nearby asks nothing without a location', () async {
    final page = await repository.section(DestinationSection.nearby);

    expect(page.results, isEmpty);
    expect(supabase.lastSearch, isEmpty);
  });

  test('nearby stops where the radius ends', () async {
    // The first three are at home, the rest on the other side of the globe.
    for (var i = 3; i < supabase.searchRows.length; i++) {
      supabase.searchRows[i]['lat'] = -60;
    }

    final page = await repository.section(
      DestinationSection.nearby,
      from: home,
    );

    expect(supabase.lastSearch['sort'], 'distance');
    expect((page.results.length, page.hasMore), (3, false));
  });

  test('nearby shows the closest few when nothing is in range', () async {
    for (final row in supabase.searchRows) {
      row['lat'] = -60;
    }

    final page = await repository.section(
      DestinationSection.nearby,
      from: home,
    );

    expect((page.results.length, page.hasMore), (closestCount, false));
  });

  test('a section without internet comes from the device', () async {
    supabase.offline = true;

    final page = await repository.section(DestinationSection.favorites);

    expect(page.offline, isTrue);
    expect(page.results, isNotEmpty);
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
