import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_supabase.dart';
import 'package:wayfern/data/services/sample_data.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  const row = {
    'id': 'test-place',
    'name': 'Test Place',
    'city': 'Town',
    'country': 'Land',
    'category': 'City',
    'rating': 4.5,
    'reviews': 10,
    'price': 50,
    'discount': 0,
    'image_url': 'https://example.com/a.jpg',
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

  test('shows the saved copy without internet', () async {
    supabase.destinations.add(row);
    await create().load();

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.destinations.single.name, 'Test Place');
  });

  test('shows the samples if nothing was ever saved', () async {
    supabase.offline = true;
    final repository = create();
    await repository.load();

    expect(repository.destinations, sampleDestinations);
  });
}
