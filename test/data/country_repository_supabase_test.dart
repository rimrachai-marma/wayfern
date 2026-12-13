import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/country/country_repository_supabase.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  CountryRepositorySupabase create() =>
      CountryRepositorySupabase(supabase: supabase, storage: storage);

  test('loads the countries in the order the table gives', () async {
    supabase.countries.addAll([
      {
        'name': 'Peru',
        'image_url': 'https://example.com/p.jpg',
        'sort_order': 1,
      },
      {'name': 'France', 'image_url': null, 'sort_order': 2},
    ]);
    final repository = create();
    await repository.load();

    expect(repository.countries.map((c) => c.name), ['Peru', 'France']);
    expect(repository.countries.first.imageUrl, 'https://example.com/p.jpg');
    expect(repository.countries.last.imageUrl, isNull);
  });

  test('keeps the saved copy without internet', () async {
    supabase.countries.add({'name': 'Peru', 'image_url': null});
    await create().load();

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.countries.single.name, 'Peru');
  });

  test('an empty table gives an empty list, not an error', () async {
    final repository = create();
    await repository.load();

    expect(repository.countries, isEmpty);
  });
}
