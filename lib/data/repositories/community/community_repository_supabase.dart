import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/post.dart';

class CommunityRepositorySupabase implements CommunityRepository {
  CommunityRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  Future<PostPage> posts({
    PostCursor? after,
    int limit = CommunityRepository.pageSize,
  }) async {
    // One extra row shows whether there is anything older.
    final found = await _supabase.fetchPosts(limit: limit + 1, after: after);
    final rows = found.take(limit).toList();
    // Taken from the rows, so hiding reported posts does not move it.
    final next = found.length > limit
        ? (
            createdAt: rows.last['created_at'] as String,
            id: rows.last['id'] as String,
          )
        : null;
    final myId = _supabase.currentUser?.id;
    final reported = await _reportedPostIds();
    return PostPage([
      for (final row in rows)
        if (!reported.contains(row['id'])) _post(row, myId),
    ], next: next);
  }

  /// Posts this user reported. Empty for guests, and also if reports.sql has
  /// not been run yet, so the feed still loads.
  Future<Set<String>> _reportedPostIds() async {
    if (_supabase.currentUser == null) return {};
    try {
      return await _supabase.fetchReportedPostIds();
    } on Exception catch (error) {
      debugPrint('Could not read reports: $error');
      return {};
    }
  }

  @override
  Future<void> reportPost(Post post, {required String reason}) =>
      _supabase.reportPost(post.id, reason);

  @override
  Future<void> createPost({
    required String author,
    required String text,
    List<PickedPhoto> photos = const [],
  }) async {
    // The photos go to storage first; the post only keeps their paths.
    final paths = <String>[];
    String? postId;
    try {
      for (final photo in photos.take(Post.maxPhotos)) {
        paths.add(await _supabase.uploadPhoto(photo));
      }
      postId = await _supabase.insertPost({'author': author, 'body': text});
      if (paths.isNotEmpty) {
        await _supabase.insertPostImages([
          for (final (index, path) in paths.indexed)
            {'post_id': postId, 'path': path, 'sort_order': index},
        ]);
      }
    } on Exception {
      // Don't leave a post without its photos, or photos no post uses.
      if (postId != null) await _removePost(postId);
      for (final path in paths) {
        await _removePhoto(path);
      }
      rethrow;
    }
  }

  Future<void> _removePost(String id) async {
    try {
      await _supabase.deletePost(id);
    } on Exception catch (error) {
      debugPrint('Could not remove the half-saved post: $error');
    }
  }

  @override
  Future<void> editPost(
    Post post, {
    required String text,
    required List<PostPhoto> keptPhotos,
    List<PickedPhoto> newPhotos = const [],
  }) async {
    final kept = [for (final photo in keptPhotos) ?photo.path];
    final added = <String>[];
    try {
      for (final photo in newPhotos.take(Post.maxPhotos - kept.length)) {
        added.add(await _supabase.uploadPhoto(photo));
      }
      await _supabase.editPost(post.id, text, [...kept, ...added]);
    } on Exception {
      // The post is as it was, so the new files are not used.
      for (final path in added) {
        await _removePhoto(path);
      }
      rethrow;
    }
    // Only now is it safe to delete the files of the removed photos.
    for (final photo in post.photos) {
      final path = photo.path;
      if (path != null && !kept.contains(path)) await _removePhoto(path);
    }
  }

  @override
  Future<void> deletePost(Post post) async {
    await _supabase.deletePost(post.id);
    for (final photo in post.photos) {
      final path = photo.path;
      if (path != null) await _removePhoto(path);
    }
  }

  @override
  Future<void> setLike(String postId, {required bool liked}) =>
      liked ? _supabase.addLike(postId) : _supabase.removeLike(postId);

  @override
  Future<List<Comment>> comments(String postId) async {
    final rows = await _supabase.fetchComments(postId);
    final myId = _supabase.currentUser?.id;
    return [
      for (final row in rows)
        Comment(
          id: row['id'] as String,
          postId: postId,
          author: row['author'] as String,
          text: row['body'] as String,
          date: DateTime.parse(row['created_at'] as String).toLocal(),
          parentId: row['parent_id'] as String?,
          isMine: row['user_id'] == myId,
        ),
    ];
  }

  @override
  Future<void> addComment(
    String postId, {
    required String author,
    required String text,
    String? parentId,
  }) async {
    final id = await _supabase.insertComment({
      'post_id': postId,
      'author': author,
      'body': text,
      'parent_id': ?parentId,
    });
    // Not awaited: the comment is already saved, so the alert can follow.
    unawaited(_supabase.sendCommentPush(id));
  }

  @override
  Future<void> deleteComment(Comment comment) =>
      _supabase.deleteComment(comment.id);

  Future<void> _removePhoto(String path) async {
    try {
      await _supabase.deletePhoto(path);
    } on Exception catch (error) {
      // A leftover file is harmless, so this does not count as a failure.
      debugPrint('Could not delete photo: $error');
    }
  }

  Post _post(Map<String, dynamic> row, String? myId) {
    final likes = row['post_likes'] as List<dynamic>;
    final counts = row['post_comments'] as List<dynamic>;
    final images = [...(row['post_images'] as List<dynamic>? ?? const [])]
      ..sort(
        (a, b) => ((a as Map)['sort_order'] as int).compareTo(
          (b as Map)['sort_order'] as int,
        ),
      );
    return Post(
      id: row['id'] as String,
      author: row['author'] as String,
      text: row['body'] as String,
      date: DateTime.parse(row['created_at'] as String).toLocal(),
      photos: [
        for (final image in images)
          PostPhoto(
            path: (image as Map)['path'] as String,
            url: _supabase.photoUrl(image['path'] as String),
            shape: PhotoShape.fromPath(image['path'] as String),
          ),
      ],
      likes: likes.length,
      liked: likes.any((like) => (like as Map)['user_id'] == myId),
      comments: counts.isEmpty ? 0 : (counts.first as Map)['count'] as int,
      isMine: row['user_id'] == myId,
      userId: row['user_id'] as String?,
      isEdited: row['edited_at'] != null,
    );
  }
}
