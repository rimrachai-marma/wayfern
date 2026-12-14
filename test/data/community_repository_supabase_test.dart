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

  group('pages', () {
    // All made at the same moment, so only the id puts them in order.
    setUp(() async {
      for (var i = 0; i < 25; i++) {
        await post(photos: 0);
      }
    });

    test('give 20 posts, then the older ones, with none twice', () async {
      final first = await repository.posts();
      final second = await repository.posts(after: first.next);

      expect((first.posts.length, second.posts.length), (20, 5));
      expect(second.next, isNull);
      expect(
        {...first.posts, ...second.posts}.map((p) => p.id).toSet(),
        hasLength(25),
      );
    });

    test('are not shifted by a new post', () async {
      final first = await repository.posts();
      supabase.posts.insert(0, {
        ...supabase.posts.first,
        'id': 'newest',
        'created_at': '2026-12-12T10:00:00Z',
      });

      final second = await repository.posts(after: first.next);

      final seen = first.posts.map((p) => p.id).toSet();
      expect(second.posts.where((p) => seen.contains(p.id)), isEmpty);
      expect(second.posts, hasLength(5));
    });

    test('a full last page offers nothing more', () async {
      final all = await repository.posts(limit: 25);

      expect(all.posts, hasLength(25));
      expect(all.next, isNull);
    });
  });

  test('uploads the photo and links it to the post', () async {
    await post();
    final saved = (await repository.posts()).posts.single;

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
    final saved = (await repository.posts()).posts.single;

    expect(saved.photos.map((p) => p.path), supabase.photos.toList());
    expect(saved.photos, hasLength(3));
  });

  test('a post has at most 6 photos', () async {
    await post(photos: 9);

    expect(supabase.photos, hasLength(Post.maxPhotos));
    expect((await repository.posts()).posts.single.photos, hasLength(6));
  });

  test('a post with no photo has none', () async {
    await post(photos: 0);

    expect((await repository.posts()).posts.single.photos, isEmpty);
  });

  test('removes the post and its photos if the photo rows fail', () async {
    supabase.rejectPostImages = true;

    await expectLater(post(photos: 2), throwsException);
    expect(supabase.posts, isEmpty);
    expect(supabase.photos, isEmpty);
  });

  test('only the author can change a post', () async {
    await post();
    final saved = (await repository.posts()).posts.single;
    expect(saved.isEdited, isFalse);

    await repository.editPost(
      saved,
      text: 'Hello again',
      keptPhotos: saved.photos,
    );
    final edited = (await repository.posts()).posts.single;
    expect((edited.text, edited.isEdited), ('Hello again', true));
    expect(edited.photos, hasLength(1));

    await supabase.signIn('alex@example.com', 'secret123');
    await expectLater(
      repository.editPost(
        edited,
        text: 'Not mine',
        keptPhotos: const [],
        newPhotos: [photo],
      ),
      throwsException,
    );
    // The upload for the refused change is gone, the post's photo is not.
    expect(supabase.photos, {edited.photos.single.path});
  });

  test('photos can be removed and added while editing', () async {
    await post(photos: 2);
    final saved = (await repository.posts()).posts.single;
    final [first, second] = saved.photos;

    await repository.editPost(
      saved,
      text: saved.text,
      keptPhotos: [second],
      newPhotos: [photo],
    );
    final edited = (await repository.posts()).posts.single;

    expect(edited.photos, hasLength(2));
    expect(edited.photos.first.path, second.path);
    expect(supabase.photos, {for (final p in edited.photos) p.path});
    expect(supabase.photos, isNot(contains(first.path)));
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
    final saved = (await repository.posts()).posts.single;

    await repository.reportPost(saved, reason: 'spam');

    expect(supabase.reports.single['reason'], 'spam');
    expect((await repository.posts()).posts, isEmpty);

    await supabase.signIn('alex@example.com', 'secret123');
    expect((await repository.posts()).posts, hasLength(1));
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

    expect((await repository.posts()).posts, hasLength(1));
  });

  test('removes the photo if the post cannot be saved', () async {
    supabase.rejectPosts = true;

    await expectLater(post(), throwsException);
    expect(supabase.photos, isEmpty);
  });

  test('deleting a post deletes its photo too', () async {
    await post();
    await repository.deletePost((await repository.posts()).posts.single);

    expect(supabase.posts, isEmpty);
    expect(supabase.photos, isEmpty);
  });

  test('knows who liked a post and who wrote it', () async {
    await post();
    await repository.setLike('post-0', liked: true);

    final mine = (await repository.posts()).posts.single;
    expect((mine.likes, mine.liked), (1, true));

    await supabase.signIn('alex@example.com', 'secret123');
    final theirs = (await repository.posts()).posts.single;
    expect((theirs.likes, theirs.liked, theirs.isMine), (1, false, false));
  });
}
