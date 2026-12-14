import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/live/live_repository_supabase.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/live_state.dart';
import 'package:wayfern/ui/core/ui/message_bubble.dart';
import 'package:wayfern/ui/messages/widgets/thread_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_supabase_service.dart';

void main() {
  test('both people in a conversation get the same channel name', () {
    expect(LiveTopics.direct('b', 'a'), 'dm:a:b');
    expect(LiveTopics.direct('a', 'b'), 'dm:a:b');
  });

  testWidgets('typing is shown, then forgotten if nothing more is heard', (
    tester,
  ) async {
    final server = FakeSupabaseService();
    await server.signIn('sam@example.com', 'secret1');
    final room = LiveRepositorySupabase(supabase: server).join('room:x');
    final states = <LiveState>[];
    room.states.listen(states.add);
    final channel = server.liveChannels['room:x']!;

    channel.hearOnline({'a', 'b'});
    channel.hearTyping({'id': 'b', 'name': 'Priya', 'typing': true});
    await tester.pump();
    expect(states.last.online, {'a', 'b'});
    expect(states.last.typing, {'b': 'Priya'});

    await tester.pump(const Duration(seconds: 5));
    expect(states.last.typing, isEmpty);
    await room.close();
    expect(channel.closed, isTrue);
  });

  testWidgets('the others are told about typing only now and then', (
    tester,
  ) async {
    final server = FakeSupabaseService();
    await server.signIn('sam@example.com', 'secret1');
    final room = LiveRepositorySupabase(supabase: server).join('room:x');
    final sent = server.liveChannels['room:x']!.sent;

    // Nothing to take back before anything was said.
    room.setTyping(false, name: 'Sam');
    expect(sent, isEmpty);
    room
      ..setTyping(true, name: 'Sam')
      ..setTyping(true, name: 'Sam');
    expect(sent, hasLength(1));

    await tester.pump(const Duration(seconds: 3));
    room
      ..setTyping(true, name: 'Sam')
      ..setTyping(false, name: 'Sam');
    expect(sent.map((e) => e['typing']), [true, true, false]);
    await room.close();
  });

  testWidgets('a message of mine shows whether it was delivered', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                for (final delivered in [false, true, null])
                  MessageBubble(
                    text: 'Hi',
                    date: DateTime(2026, 12, 14),
                    isMine: delivered != null,
                    delivered: delivered,
                  ),
                MessageBubble(
                  text: 'Read',
                  date: DateTime(2026, 12, 14),
                  isMine: true,
                  delivered: true,
                  seen: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.done), findsOneWidget);
    expect(find.byIcon(Icons.done_all), findsNWidgets(2));
    expect(find.text('Seen'), findsOneWidget);
  });

  testWidgets('opening a conversation marks their messages as seen', (
    tester,
  ) async {
    final server = FakeSupabaseService();
    await server.signIn('sam@example.com', 'secret1');
    server.directMessages.add({
      'id': 'direct-0',
      'sender_id': 'priya',
      'sender_name': 'Priya',
      'recipient_id': server.currentUser!.id,
      'recipient_name': 'Sam',
      'body': 'Are you there?',
      'created_at': '2026-12-14T09:00:00Z',
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          storage: FakeLocalStorageService(),
          supabase: server,
        ),
        child: const MaterialApp(
          home: ThreadScreen(partnerId: 'priya', partnerName: 'Priya'),
        ),
      ),
    );
    // What the app does at start-up: load the signed-in account.
    await ProviderScope.containerOf(tester.element(find.byType(ThreadScreen)))
        .read(authRepositoryProvider.notifier)
        .restore();
    await tester.pumpAndSettle();

    expect(server.directMessages.single['read_at'], isNotNull);
  });
}
