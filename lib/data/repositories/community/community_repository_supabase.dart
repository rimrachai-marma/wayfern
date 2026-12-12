import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/post.dart';

class CommunityRepositorySupabase implements CommunityRepository {
  CommunityRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  Future<List<Post>> posts() async {
    final rows = await _supabase.fetchPosts();
    final myId = _supabase.currentUser?.id;
    final reported = await _reportedPostIds();
    return [
      for (final row in rows)
        if (!reported.contains(row['id'])) _post(row, myId),
    ];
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
    PickedPhoto? photo,
  }) async {
    // The photo goes to storage first; the post only keeps its path.
    final path = photo == null ? null : await _supabase.uploadPhoto(photo);
    try {
      await _supabase.insertPost({
        'author': author,
        'body': text,
        'image_path': path,
      });
    } on Exception {
      // Don't leave a photo behind that no post uses.
      if (path != null) await _removePhoto(path);
      rethrow;
    }
  }

  @override
  Future<void> deletePost(Post post) async {
    await _supabase.deletePost(post.id);
    final path = post.imagePath;
    if (path != null) await _removePhoto(path);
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
          isMine: row['user_id'] == myId,
        ),
    ];
  }

  @override
  Future<void> addComment(
    String postId, {
    required String author,
    required String text,
  }) async {
    final id = await _supabase.insertComment({
      'post_id': postId,
      'author': author,
      'body': text,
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
    final path = row['image_path'] as String?;
    return Post(
      id: row['id'] as String,
      author: row['author'] as String,
      text: row['body'] as String,
      date: DateTime.parse(row['created_at'] as String).toLocal(),
      imagePath: path,
      imageUrl: path == null ? null : _supabase.photoUrl(path),
      likes: likes.length,
      liked: likes.any((like) => (like as Map)['user_id'] == myId),
      comments: counts.isEmpty ? 0 : (counts.first as Map)['count'] as int,
      isMine: row['user_id'] == myId,
      userId: row['user_id'] as String?,
    );
  }
}
