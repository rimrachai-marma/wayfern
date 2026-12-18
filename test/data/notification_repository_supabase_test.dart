import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/app_notification.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;

  setUp(() {
    supabase = FakeSupabaseService();
    supabase
      ..addNotification({
        'id': 'offer-1',
        'kind': 'offer',
        'title': 'Summer sale',
        'body': '20% off everywhere',
        'created_at': '2026-12-19T08:00:00Z',
      })
      ..addNotification({
        'id': 'message-1',
        'kind': 'message',
        'title': 'Priya',
        'body': 'Hello there',
        'created_at': '2026-12-19T09:00:00Z',
        'data': {'partner_id': 'user-priya', 'partner_name': 'Priya'},
      })
      ..addNotification({
        'id': 'comment-1',
        'kind': 'comment',
        'title': 'Sam commented on your post',
        'body': 'Lovely!',
        'created_at': '2026-12-19T10:00:00Z',
        'data': {'post_id': 'post-9'},
      });
  });

  Future<ProviderContainer> start({bool signedIn = true}) async {
    final container = ProviderContainer.test(
      overrides: createOverrides(
        storage: FakeLocalStorageService(),
        supabase: supabase,
      ),
    )..listen(notificationRepositoryProvider, (_, _) {});
    if (signedIn) {
      await container
          .read(authRepositoryProvider.notifier)
          .signIn('sam@example.com', 'secret123');
    }
    await pumpEventQueue();
    return container;
  }

  List<AppNotification> shown(ProviderContainer container) =>
      container.read(notificationRepositoryProvider);

  test('the list comes from the database, newest first', () async {
    final container = await start();

    final list = shown(container);
    expect(list.map((n) => n.id), ['comment-1', 'message-1', 'offer-1']);
    expect(list.map((n) => n.kind), [
      NotificationKind.comment,
      NotificationKind.message,
      NotificationKind.offer,
    ]);
    expect(list[0].postId, 'post-9');
    expect((list[1].partnerId, list[1].partnerName), ('user-priya', 'Priya'));
    expect(list.every((n) => !n.read), isTrue);
  });

  test('a new one shows up while the app is open', () async {
    final container = await start();

    supabase.addNotification({
      'id': 'message-2',
      'kind': 'message',
      'title': 'Daniel',
      'body': 'Are you there?',
      'created_at': '2026-12-19T11:00:00Z',
    });
    await pumpEventQueue();

    expect(shown(container).first.id, 'message-2');
    expect(shown(container), hasLength(4));
  });

  test('reading one is saved in the database', () async {
    final container = await start();

    container.read(notificationRepositoryProvider.notifier).markRead('offer-1');
    await pumpEventQueue();

    expect(shown(container).singleWhere((n) => n.id == 'offer-1').read, isTrue);
    expect(shown(container).where((n) => n.read), hasLength(1));
    expect(
      supabase.notifications.singleWhere(
        (r) => r['id'] == 'offer-1',
      )['is_read'],
      isTrue,
    );
  });

  test('mark all as read is saved in the database', () async {
    final container = await start();

    container.read(notificationRepositoryProvider.notifier).markAllRead();
    await pumpEventQueue();

    expect(shown(container).every((n) => n.read), isTrue);
    expect(supabase.notifications.every((r) => r['is_read'] == true), isTrue);
  });

  test('removing one deletes it from the database', () async {
    final container = await start();

    container.read(notificationRepositoryProvider.notifier).remove('message-1');
    await pumpEventQueue();

    expect(shown(container).map((n) => n.id), ['comment-1', 'offer-1']);
    expect(supabase.notifications.map((r) => r['id']), [
      'comment-1',
      'offer-1',
    ]);
  });

  test(
    'a change that cannot be sent still shows, and does not crash',
    () async {
      final container = await start();
      supabase.offline = true;

      container
          .read(notificationRepositoryProvider.notifier)
          .markRead('offer-1');
      await pumpEventQueue();

      expect(
        shown(container).singleWhere((n) => n.id == 'offer-1').read,
        isTrue,
      );
    },
  );

  test('someone who is not signed in has none', () async {
    final container = await start(signedIn: false);

    expect(shown(container), isEmpty);
  });
}
