import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/listing/listing_repository_supabase.dart';
import 'package:wayfern/domain/models/listing.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  ListingRepositorySupabase create() =>
      ListingRepositorySupabase(supabase: supabase, storage: storage);

  Map<String, dynamic> row(
    String id,
    String kind, {
    String destination = 'bali',
    String? mode,
  }) => {
    'id': id,
    'destination_id': destination,
    'kind': kind,
    'name': 'Name of $id',
    'price': 40,
    'description': 'About $id',
    'days': 1,
    'itinerary': <String>[],
    'mode': mode,
  };

  test('reads rows by destination and kind, in the given order', () async {
    supabase.listings.addAll([
      row('h1', 'hotel'),
      row('a1', 'activity'),
      row('h2', 'hotel'),
      row('h3', 'hotel', destination: 'phuket'),
    ]);
    final repository = create();
    await repository.load();

    final hotels = repository.forDestination('bali', ListingKind.hotel);
    expect(hotels.map((l) => l.id), ['h1', 'h2']);
    expect(
      repository.forDestination('bali', ListingKind.activity),
      hasLength(1),
    );
  });

  test('reads a ride mode and a package itinerary', () async {
    supabase.listings.addAll([
      row('r1', 'transport', mode: 'ferry'),
      {
        ...row('p1', 'package'),
        'days': 2,
        'itinerary': ['Arrive', 'Leave'],
      },
    ]);
    final repository = create();
    await repository.load();

    expect(
      repository.forDestination('bali', ListingKind.transport).single.mode,
      TransportMode.ferry,
    );
    final package = repository
        .forDestination('bali', ListingKind.package)
        .single;
    expect(package.days, 2);
    expect(package.itinerary, ['Arrive', 'Leave']);
  });

  test('nothing made up: an empty table gives empty lists', () async {
    final repository = create();
    await repository.load();

    expect(repository.forDestination('bali', ListingKind.hotel), isEmpty);
  });

  test('keeps the saved copy without internet', () async {
    supabase.listings.add(row('h1', 'hotel'));
    await create().load();

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.forDestination('bali', ListingKind.hotel), hasLength(1));
  });
}
