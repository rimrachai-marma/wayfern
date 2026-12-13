import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/offer/offer_repository_supabase.dart';
import 'package:wayfern/domain/models/offer.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  OfferRepositorySupabase create() =>
      OfferRepositorySupabase(supabase: supabase, storage: storage);

  test('loads the offers, with the country of a country offer', () async {
    supabase.offers.addAll([
      {'name': 'Sale', 'percent': 20, 'scope': 'all'},
      {
        'name': 'Thai week',
        'percent': 15,
        'scope': 'country',
        'countries': {'name': 'Thailand'},
      },
    ]);
    final repository = create();
    await repository.load();

    expect(repository.offers.map((o) => o.name), ['Sale', 'Thai week']);
    expect(repository.offers.last.scope, OfferScope.country);
    expect(repository.offers.last.countryName, 'Thailand');
  });

  test('nothing made up: an empty table gives no offers', () async {
    final repository = create();
    await repository.load();

    expect(repository.offers, isEmpty);
  });

  test('keeps the saved copy without internet', () async {
    supabase.offers.add({'name': 'Sale', 'percent': 20, 'scope': 'all'});
    await create().load();

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.offers.single.percent, 20);
  });
}
