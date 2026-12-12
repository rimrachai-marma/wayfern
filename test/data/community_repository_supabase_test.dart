import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/community/community_repository_supabase.dart';
import 'package:wayfern/domain/models/post.dart';

import '../../testing/fakes/fake_supabase_service.dart';

void main() {
  final photo = PickedPhoto(
    bytes: Uint8List.fromList([1, 2, 3]),
    contentType: 'image/jpeg',
  );
  late FakeSupabaseService supabase;
  late CommunityRepositorySupabase repository;

  setUp(() async {
    supabase = FakeSupabaseService();
    repository = CommunityRepositorySupabase(supabase: supabase);
    await supabase.signIn('sam@example.com', 'secret123');
  });

  Future<void> post() =>
      repository.createPost(author: 'Sam', text: 'Hello', photo: photo);

  test('uploads the photo and links it to the post', () async {
    await post();
    final saved = (await repository.posts()).single;

    expect(supabase.photos, hasLength(1));
    expect(saved.imageUrl, 'https://example.com/${supabase.photos.single}');
    expect(saved.isMine, isTrue);
  });

  test('a reported post is hidden for the reporter only', () async {
    await post();
    final saved = (await repository.posts()).single;

    await repository.reportPost(saved, reason: 'spam');

    expect(supabase.reports.single['reason'], 'spam');
    expect(await repository.posts(), isEmpty);

    await supabase.signIn('alex@example.com', 'secret123');
    expect(await repository.posts(), hasLength(1));
  });

  test('a new comment asks the server to alert the post author', () async {
    await post();

    await repository.addComment('post-0', author: 'Alex', text: 'Nice!');

    expect(supabase.comments.single['body'], 'Nice!');
    expect(supabase.commentPushRequests, [supabase.comments.single['id']]);
  });

  test('guests see every post', () async {
    await post();
    await supabase.signOut();

    expect(await repository.posts(), hasLength(1));
  });

  test('removes the photo if the post cannot be saved', () async {
    supabase.rejectPosts = true;

    await expectLater(post(), throwsException);
    expect(supabase.photos, isEmpty);
  });

  test('deleting a post deletes its photo too', () async {
    await post();
    await repository.deletePost((await repository.posts()).single);

    expect(supabase.posts, isEmpty);
    expect(supabase.photos, isEmpty);
  });

  test('knows who liked a post and who wrote it', () async {
    await post();
    await repository.setLike('post-0', liked: true);

    final mine = (await repository.posts()).single;
    expect((mine.likes, mine.liked), (1, true));

    await supabase.signIn('alex@example.com', 'secret123');
    final theirs = (await repository.posts()).single;
    expect((theirs.likes, theirs.liked, theirs.isMine), (1, false, false));
  });
}
