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

  Future<void> post({int photos = 1}) => repository.createPost(
    author: 'Sam',
    text: 'Hello',
    photos: [for (var i = 0; i < photos; i++) photo],
  );

  test('uploads the photo and links it to the post', () async {
    await post();
    final saved = (await repository.posts()).single;

    expect(supabase.photos, hasLength(1));
    expect(
      saved.photos.single.url,
      'https://example.com/${supabase.photos.single}',
    );
    expect(saved.photos.single.path, supabase.photos.single);
    expect(saved.isMine, isTrue);
  });

  test('keeps several photos in the order they were added', () async {
    await post(photos: 3);
    final saved = (await repository.posts()).single;

    expect(saved.photos.map((p) => p.path), supabase.photos.toList());
    expect(saved.photos, hasLength(3));
  });

  test('a post has at most 6 photos', () async {
    await post(photos: 9);

    expect(supabase.photos, hasLength(Post.maxPhotos));
    expect((await repository.posts()).single.photos, hasLength(6));
  });

  test('a post with no photo has none', () async {
    await post(photos: 0);

    expect((await repository.posts()).single.photos, isEmpty);
  });

  test('removes the post and its photos if the photo rows fail', () async {
    supabase.rejectPostImages = true;

    await expectLater(post(photos: 2), throwsException);
    expect(supabase.posts, isEmpty);
    expect(supabase.photos, isEmpty);
  });

  test('a reply points at the comment it answers', () async {
    await post();
    await repository.addComment('post-0', author: 'Alex', text: 'Nice!');
    await repository.addComment(
      'post-0',
      author: 'Sam',
      text: 'Thanks!',
      parentId: 'comment-0',
    );

    final comments = await repository.comments('post-0');
    expect(comments.map((c) => c.parentId), [null, 'comment-0']);
    expect(supabase.commentPushRequests, hasLength(2));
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
