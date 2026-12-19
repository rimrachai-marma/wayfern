import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_supabase.dart';
import 'package:wayfern/data/services/sample_data.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  // A row as the destination_cards view sends it: the rating, price, offer and
  // photos are already worked out.
  Map<String, dynamic> card({double rating = 4.5, int reviews = 10}) => {
    'id': 'test-place',
    'name': 'Test Place',
    'city': 'Town',
    'country': 'Land',
    'category': 'City',
    'rating': rating,
    'reviews': reviews,
    'price': 100,
    'discount': 20,
    'price_after_offer': 80.0,
    'image_url': 'https://example.com/a.jpg',
    'photos': [
      {'url': 'https://example.com/cover.jpg', 'credit': 'Sam'},
      {'url': 'https://example.com/second.jpg', 'credit': null},
    ],
    'lat': 1.0,
    'lng': 2.0,
    'description': 'A place.',
    'best_time': 'May',
    'currency': 'Euro',
    'language': 'French',
    'time_zone': 'UTC+1',
    'tip': 'Go early.',
  };
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  DestinationRepositorySupabase create() =>
      DestinationRepositorySupabase(supabase: supabase, storage: storage);

  test('uses the numbers the database worked out', () async {
    supabase.cards.add(card());
    final repository = create();
    await repository.loadAll();

    final place = repository.destinations.single;
    expect((place.rating, place.reviews), (4.5, 10));
    expect((place.price, place.discount, place.lowestPrice), (100, 20, 80));
    expect(place.photos.map((p) => p.url), [
      'https://example.com/cover.jpg',
      'https://example.com/second.jpg',
    ]);
    expect(place.imageUrl, 'https://example.com/cover.jpg');
  });

  test('downloads nothing at the start', () async {
    supabase.cards.add(card());
    final repository = create();
    await repository.load();

    // Only the copy saved on the device is read; the samples stand in.
    expect(repository.destinations, sampleDestinations);
  });

  test('fetches a place it does not hold, and says when it arrives', () async {
    supabase.cards.add(card());
    var told = 0;
    final repository = DestinationRepositorySupabase(
      supabase: supabase,
      storage: storage,
      onChanged: () => told++,
    );
    await repository.load();

    expect(repository.findById('test-place'), isNull);
    expect(repository.isResolving('test-place'), isTrue);
    await pumpEventQueue();

    expect(repository.findById('test-place')!.name, 'Test Place');
    expect(repository.isResolving('test-place'), isFalse);
    expect(told, 1);
  });

  test('a place that does not exist stops being waited for', () async {
    final repository = create();
    await repository.load();

    expect(repository.findById('nowhere'), isNull);
    await pumpEventQueue();

    expect(repository.findById('nowhere'), isNull);
    expect(repository.isResolving('nowhere'), isFalse);
  });

  test('remembers rows from a page of search results', () async {
    final repository = create();
    await repository.load();
    repository.remember([card()]);

    expect(repository.findById('test-place')!.rating, 4.5);
    expect(repository.isResolving('test-place'), isFalse);
  });

  test('refresh fetches one place again for its new rating', () async {
    supabase.cards.add(card());
    final repository = create();
    await repository.loadAll();

    supabase.cards
      ..clear()
      ..add(card(rating: 3.0, reviews: 11));
    final before = repository.destinations;
    await repository.refresh('test-place');

    final place = repository.destinations.single;
    expect((place.rating, place.reviews), (3.0, 11));
    // A new list, so anything watching it notices.
    expect(identical(repository.destinations, before), isFalse);
  });

  test('keeps what it has fetched on the device', () async {
    supabase.cards.add(card());
    await (create()).loadAll();
    supabase.cards
      ..clear()
      ..add(card(rating: 2.0, reviews: 12));
    final first = create();
    await first.load();
    await first.refresh('test-place');

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.destinations.single.rating, 2.0);
  });

  test('shows the samples if nothing was ever saved', () async {
    supabase.offline = true;
    final repository = create();
    await repository.load();
    await repository.loadAll();

    expect(repository.destinations, sampleDestinations);
  });
}
