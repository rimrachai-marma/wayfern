import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository_supabase.dart';
import 'package:wayfern/domain/models/direct_message.dart';

import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late DirectMessageRepositorySupabase repository;

  setUp(() async {
    supabase = FakeSupabaseService();
    repository = DirectMessageRepositorySupabase(supabase: supabase);
    await supabase.signIn('sam@example.com', 'secret123');
  });

  test('a sent message arrives live and names the other person', () async {
    late List<DirectMessage> seen;
    final subscription = repository.messages().listen((m) => seen = m);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
    expect(seen, isEmpty);

    await repository.send(
      partnerId: 'id-of-alex@example.com',
      partnerName: 'Alex',
      author: 'Sam',
      text: 'Hello Alex',
    );
    await pumpEventQueue();

    expect(seen.single.text, 'Hello Alex');
    expect(seen.single.isMine, isTrue);
    expect(seen.single.partnerName, 'Alex');
    expect(seen.single.partnerId, 'id-of-alex@example.com');
  });

  test('the other person sees it from their side', () async {
    await repository.send(
      partnerId: 'id-of-alex@example.com',
      partnerName: 'Alex',
      author: 'Sam',
      text: 'Hello Alex',
    );
    await supabase.signIn('alex@example.com', 'secret123');

    final theirs = await repository.messages().first;

    expect(theirs.single.isMine, isFalse);
    expect(theirs.single.partnerName, 'Sam');
    expect(theirs.single.partnerId, 'id-of-sam@example.com');
  });

  test('a stranger sees nothing', () async {
    await repository.send(
      partnerId: 'id-of-alex@example.com',
      partnerName: 'Alex',
      author: 'Sam',
      text: 'Hello Alex',
    );
    await supabase.signIn('eve@example.com', 'secret123');

    expect(await repository.messages().first, isEmpty);
  });

  test('sending a message asks for an alert on the other phone', () async {
    await repository.send(
      partnerId: 'id-of-alex@example.com',
      partnerName: 'Alex',
      author: 'Sam',
      text: 'Hello Alex',
    );

    expect(supabase.pushRequests, [supabase.directMessages.single['id']]);
  });

  test('conversations group messages by person, newest first', () {
    final messages = [
      DirectMessage(
        id: '3',
        partnerId: 'a',
        partnerName: 'Alex',
        text: 'Third',
        date: DateTime(2026, 12, 3),
      ),
      DirectMessage(
        id: '2',
        partnerId: 'b',
        partnerName: 'Bea',
        text: 'Second',
        date: DateTime(2026, 12, 2),
      ),
      DirectMessage(
        id: '1',
        partnerId: 'a',
        partnerName: 'Alex',
        text: 'First',
        date: DateTime(2026, 12, 1),
      ),
    ];

    final conversations = conversationsOf(messages);

    expect(conversations.map((c) => c.partnerName), ['Alex', 'Bea']);
    expect(conversations.first.last.text, 'Third');
  });
}
