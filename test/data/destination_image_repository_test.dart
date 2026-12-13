import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/destination/destination_image_repository_local.dart';
import 'package:wayfern/data/repositories/destination/destination_image_repository_supabase.dart';
import 'package:wayfern/data/repositories/destination/destination_repository_local.dart';
import 'package:wayfern/data/repositories/destination/imaged_destination_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/destination_image.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  DestinationImageRepositorySupabase create() =>
      DestinationImageRepositorySupabase(supabase: supabase, storage: storage);

  test('groups the photos by place and keeps their order', () async {
    supabase.destinationImages.addAll([
      {'destination_id': 'bali', 'url': 'https://x/bali-1.jpg'},
      {'destination_id': 'phuket', 'url': 'https://x/phuket-1.jpg'},
      {
        'destination_id': 'bali',
        'url': 'https://x/bali-2.jpg',
        'credit': 'Ann, CC BY 4.0',
      },
    ]);
    final repository = create();
    await repository.load();

    final bali = repository.byDestination['bali']!;
    expect(bali.map((i) => i.url), [
      'https://x/bali-1.jpg',
      'https://x/bali-2.jpg',
    ]);
    expect(bali.last.credit, 'Ann, CC BY 4.0');
    expect(repository.byDestination['phuket'], hasLength(1));
  });

  test('nothing made up: no table rows means no photos', () async {
    final repository = create();
    await repository.load();

    expect(repository.byDestination, isEmpty);
  });

  test('keeps the saved copy without internet', () async {
    supabase.destinationImages.add({
      'destination_id': 'bali',
      'url': 'https://x/bali-1.jpg',
    });
    await create().load();

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.byDestination['bali'], hasLength(1));
  });

  test('the first photo becomes the cover', () async {
    final catalogue = DestinationRepositoryLocal();
    final bali = sampleDestinations.firstWhere((d) => d.id == 'bali');
    supabase.destinationImages.addAll([
      {'destination_id': 'bali', 'url': 'https://x/new-cover.jpg'},
      {'destination_id': 'bali', 'url': 'https://x/second.jpg'},
    ]);
    final images = create();
    await images.load();

    final imaged = ImagedDestinationRepository(catalogue, images);
    final result = imaged.destinations.firstWhere((d) => d.id == 'bali');

    expect(result.imageUrl, 'https://x/new-cover.jpg');
    expect(result.photos.map((p) => p.url), [
      'https://x/new-cover.jpg',
      'https://x/second.jpg',
    ]);
    expect(result.imageUrl, isNot(bali.imageUrl));
  });

  test('a place with no photo rows keeps its stored photo as the cover', () {
    final imaged = ImagedDestinationRepository(
      DestinationRepositoryLocal(),
      DestinationImageRepositoryLocal(),
    );
    final phuket = sampleDestinations.firstWhere((d) => d.id == 'phuket');
    final result = imaged.destinations.firstWhere((d) => d.id == 'phuket');

    // The demo gives Phuket extra photos, but its own photo is still first.
    expect(result.photos.first.url, phuket.imageUrl);
  });

  test('a place with only its stored photo shows that one photo', () {
    final santorini = sampleDestinations.firstWhere((d) => d.id == 'santorini');
    final bare = santorini.withImages(const []);

    expect(bare.photos.map((p) => p.url), [santorini.imageUrl]);
    expect(
      bare.withImages([
        const DestinationImage(url: 'https://x/a.jpg'),
      ]).imageUrl,
      'https://x/a.jpg',
    );
  });
}
