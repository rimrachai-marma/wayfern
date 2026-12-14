import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/chat/chat_repository_supabase.dart';
import 'package:wayfern/domain/models/message.dart';

import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  late FakeSupabaseService supabase;
  late ChatRepositorySupabase repository;
  late List<Message> seen;

  setUp(() async {
    supabase = FakeSupabaseService();
    repository = ChatRepositorySupabase(supabase: supabase);
    await supabase.signIn('sam@example.com', 'secret123');
    final subscription = repository
        .messages('bali')
        .listen((page) => seen = page.messages);
    addTearDown(subscription.cancel);
    await pumpEventQueue();
  });

  Future<void> send(String room, String text) async {
    await repository.send(room, author: 'Sam', text: text);
    await pumpEventQueue();
  }

  test('a new message arrives without asking again', () async {
    expect(seen, isEmpty);

    await send('bali', 'Hello');

    expect(seen.single.text, 'Hello');
    expect(seen.single.isMine, isTrue);
  });

  test('older messages come in batches, with none twice', () async {
    for (var i = 0; i < 120; i++) {
      supabase.messages.insert(0, {
        'id': 'old-$i',
        'destination_id': 'kyoto',
        'user_id': 'someone',
        'author': 'Maya',
        'body': 'Message $i',
        'deleted': i == 5,
        'created_at': '2026-12-11T10:00:00Z',
      });
    }

    final newest = await repository.messages('kyoto').first;
    final middle = await repository.olderMessages('kyoto', newest.older!);
    final oldest = await repository.olderMessages('kyoto', middle.older!);

    expect(newest.messages, hasLength(50));
    expect(middle.messages, hasLength(50));
    // 20 are left, one of them deleted.
    expect(oldest.messages, hasLength(19));
    expect(oldest.older, isNull);
    final ids = [newest, middle, oldest].expand((p) => p.messages);
    expect(ids.map((m) => m.id).toSet(), hasLength(119));
  });

  test('each destination has its own room', () async {
    await send('kyoto', 'Hello Kyoto');

    expect(seen, isEmpty);
  });

  test('a deleted message disappears', () async {
    await send('bali', 'Oops');
    await repository.delete(seen.single);
    await pumpEventQueue();

    expect(seen, isEmpty);
  });

  test("someone else's message is not mine", () async {
    await send('bali', 'Hello');
    await supabase.signIn('alex@example.com', 'secret123');

    final theirs = await repository.messages('bali').first;

    expect(theirs.messages.single.isMine, isFalse);
  });
}
