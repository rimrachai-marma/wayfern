import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/ui/details/view_models/reviews_viewmodel.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  final provider = reviewsViewModelProvider('bali');
  late FakeSupabaseService supabase;

  setUp(() => supabase = FakeSupabaseService());

  /// A separate device, logged in as [email] or as a guest.
  Future<ProviderContainer> start([String? email]) async {
    final container = ProviderContainer.test(
      overrides: createOverrides(
        storage: FakeLocalStorageService(),
        supabase: supabase,
      ),
    );
    if (email != null) {
      await container
          .read(authRepositoryProvider.notifier)
          .signIn(email, 'secret123');
    }
    container.listen(provider, (_, _) {});
    await pumpEventQueue();
    return container;
  }

  Future<bool> post(ProviderContainer container, String comment) =>
      container.read(provider.notifier).save(rating: 5, comment: comment);

  test('other people see a review, but it is not theirs', () async {
    final sam = await start('sam@example.com');
    await post(sam, 'Lovely beaches');

    expect(sam.read(provider).mine?.comment, 'Lovely beaches');

    final alex = await start('alex@example.com');

    expect(alex.read(provider).mine, isNull);
    expect(alex.read(provider).others.first.comment, 'Lovely beaches');
  });

  test('a guest can read reviews but not post', () async {
    final sam = await start('sam@example.com');
    await post(sam, 'Lovely beaches');
    // The fake server is shared, so log Sam out of it.
    await supabase.signOut();

    final guest = await start();

    expect(guest.read(provider).canPost, isFalse);
    expect(guest.read(provider).others.first.comment, 'Lovely beaches');
  });

  test('real mode shows only real reviews, never the samples', () async {
    final alex = await start('alex@example.com');

    expect(alex.read(provider).others, isEmpty);
  });

  test('never shows part of an email as the name', () async {
    // The fake account has no name.
    final sam = await start('sam@example.com');
    await post(sam, 'Lovely beaches');

    expect(supabase.reviews.single['author'], 'Traveler');
  });

  test('posting again replaces the review, and deleting removes it', () async {
    final sam = await start('sam@example.com');
    await post(sam, 'Good');
    await post(sam, 'Great');

    expect(supabase.reviews.single['comment'], 'Great');

    await sam.read(provider.notifier).delete();

    expect(supabase.reviews, isEmpty);
    expect(sam.read(provider).mine, isNull);
  });

  test('reports a failed post', () async {
    final sam = await start('sam@example.com');
    supabase.offline = true;

    expect(await post(sam, 'Lovely beaches'), isFalse);
    expect(sam.read(provider).mine, isNull);
  });
}
