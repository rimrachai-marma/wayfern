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
        .listen((messages) => seen = messages);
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

    expect(theirs.single.isMine, isFalse);
  });
}
