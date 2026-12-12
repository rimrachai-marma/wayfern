import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/push_registration.dart';
import 'package:wayfern/data/services/service_providers.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_push_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late FakePushService push;
  late PushRegistration registration;

  setUp(() {
    supabase = FakeSupabaseService();
    push = FakePushService();
    registration = PushRegistration(push: push, supabase: supabase);
    addTearDown(registration.dispose);
  });

  test('saves this phone for the signed-in user', () async {
    await supabase.signIn('sam@example.com', 'secret123');

    await registration.register();

    expect(supabase.deviceTokens, {'token-1'});
  });

  test('guests get no alerts', () async {
    await registration.register();

    expect(supabase.deviceTokens, isEmpty);
  });

  test('nothing is saved when alerts are unavailable or refused', () async {
    push.deviceToken = null;
    await supabase.signIn('sam@example.com', 'secret123');

    await registration.register();

    expect(supabase.deviceTokens, isEmpty);
  });

  test('a new phone address replaces the old one', () async {
    await supabase.signIn('sam@example.com', 'secret123');
    await registration.register();

    push.refreshTo('token-2');
    await pumpEventQueue();

    expect(supabase.deviceTokens, contains('token-2'));
  });

  test('unregister removes this phone', () async {
    await supabase.signIn('sam@example.com', 'secret123');
    await registration.register();

    await registration.unregister();

    expect(supabase.deviceTokens, isEmpty);
  });

  test('signing out stops alerts on this phone', () async {
    final container = ProviderContainer(
      overrides: [
        ...createOverrides(
          storage: FakeLocalStorageService(),
          supabase: supabase,
        ),
        pushServiceProvider.overrideWithValue(push),
      ],
    );
    addTearDown(container.dispose);
    final auth = container.read(authRepositoryProvider.notifier);
    await auth.restore();
    await supabase.signIn('sam@example.com', 'secret123');
    await container.read(pushRegistrationProvider).register();
    expect(supabase.deviceTokens, {'token-1'});

    await auth.signOut();

    expect(supabase.deviceTokens, isEmpty);
  });
}
