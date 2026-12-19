import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  Map<String, dynamic> card(double rating, int reviews) => {
    'id': 'bali',
    'name': 'Bali',
    'city': 'Denpasar',
    'country': 'Indonesia',
    'category': 'Islands',
    'rating': rating,
    'reviews': reviews,
    'price': 0,
    'discount': 0,
    'price_after_offer': 0.0,
    'image_url': 'https://example.com/a.jpg',
    'photos': <dynamic>[],
    'lat': -8.65,
    'lng': 115.22,
    'description': 'x',
    'best_time': 'x',
    'currency': 'x',
    'language': 'x',
    'time_zone': 'x',
    'tip': 'x',
  };

  test(
    'writing a review fetches that place again for its new rating',
    () async {
      final supabase = FakeSupabaseService()..cards.add(card(4.0, 3));
      final container = ProviderContainer.test(
        overrides: createOverrides(
          storage: FakeLocalStorageService(),
          supabase: supabase,
        ),
      )..listen(destinationRepositoryProvider, (_, _) {});
      await container
          .read(authRepositoryProvider.notifier)
          .signIn('sam@example.com', 'secret123');
      await container.read(destinationRepositoryProvider).loadAll();
      await pumpEventQueue();
      final before = container.read(destinationRepositoryProvider);
      expect(before.findById('bali')!.rating, 4.0);

      // The database works out the new numbers when the review is saved.
      supabase.cards
        ..clear()
        ..add(card(4.2, 4));
      final saved = await container
          .read(reviewsViewModelProvider('bali').notifier)
          .save(rating: 5, comment: 'Wonderful');
      await pumpEventQueue();

      expect(saved, isTrue);
      final after = container.read(destinationRepositoryProvider);
      expect(identical(after, before), isFalse);
      expect(
        (after.findById('bali')!.rating, after.findById('bali')!.reviews),
        (4.2, 4),
      );
    },
  );
}
