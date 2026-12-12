import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/utils/result.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late ProviderContainer container;

  setUp(() {
    supabase = FakeSupabaseService();
    container = ProviderContainer(
      overrides: createOverrides(
        storage: FakeLocalStorageService(),
        supabase: supabase,
      ),
    );
    addTearDown(container.dispose);
  });

  test(
    'Google sign-in finishes when the browser sends the user back',
    () async {
      final auth = container.read(authRepositoryProvider.notifier);
      await auth.restore();
      await auth.continueAsGuest();

      final result = await auth.signInWithGoogle();

      expect(result, isA<Ok<void>>());
      expect(supabase.googleOpened, isTrue);
      // Still waiting: the user is picking an account in the browser.
      expect(container.read(authRepositoryProvider).account, isNull);

      supabase.finishGoogleSignIn('maya@gmail.com', name: 'Maya Lee');
      await pumpEventQueue();

      final state = container.read(authRepositoryProvider);
      expect(state.account?.email, 'maya@gmail.com');
      expect(state.account?.name, 'Maya Lee');
      expect(state.isGuest, isFalse);
    },
  );

  test('a failed Google start is reported', () async {
    final auth = container.read(authRepositoryProvider.notifier);
    await auth.restore();

    final demo = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(demo.dispose);

    final result = await demo
        .read(authRepositoryProvider.notifier)
        .signInWithGoogle();

    expect(result, isA<Failure<void>>());
  });
}
