import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/messages/direct_message_repository_supabase.dart';
import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/post.dart';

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

  group('photos', () {
    final photo = PickedPhoto(
      bytes: Uint8List.fromList([1, 2, 3]),
      contentType: 'image/jpeg',
    );

    Future<void> sendPhoto({String text = ''}) => repository.send(
      partnerId: 'id-of-alex@example.com',
      partnerName: 'Alex',
      author: 'Sam',
      text: text,
      photo: photo,
    );

    test('a photo with no text is saved with its storage path', () async {
      await sendPhoto();

      final saved = supabase.directMessages.single;
      expect(saved['body'], '');
      expect(saved['image_path'], supabase.messagePhotos.single);
      expect(supabase.pushRequests, hasLength(1));
    });

    test(
      'the other person sees the photo path and a "Photo" preview',
      () async {
        await sendPhoto();
        await supabase.signIn('alex@example.com', 'secret123');

        final theirs = (await repository.messages().first).single;

        expect(theirs.hasPhoto, isTrue);
        expect(theirs.imagePath, supabase.messagePhotos.single);
        expect(theirs.preview, 'Photo');
      },
    );

    test('a photo with text keeps both', () async {
      await sendPhoto(text: 'Look!');

      final mine = (await repository.messages().first).single;

      expect(mine.preview, 'Look!');
      expect(mine.hasPhoto, isTrue);
    });

    test('a message without a photo has none', () async {
      await repository.send(
        partnerId: 'id-of-alex@example.com',
        partnerName: 'Alex',
        author: 'Sam',
        text: 'Hi',
      );

      expect(supabase.messagePhotos, isEmpty);
      expect((await repository.messages().first).single.hasPhoto, isFalse);
    });

    test('the photo is removed if the message cannot be saved', () async {
      supabase.rejectDirectMessages = true;

      await expectLater(sendPhoto(), throwsException);

      expect(supabase.messagePhotos, isEmpty);
      expect(supabase.pushRequests, isEmpty);
    });

    test('asks the server for a short-lived photo address', () async {
      final url = await repository.photoUrl('abc/1.jpeg');

      expect(url, contains('abc/1.jpeg'));
      expect(url, contains('token='));
    });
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
