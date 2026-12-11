import 'package:wayfern/domain/models/post.dart';

/// The community feed. Everyone reads it; changing it needs an account.
abstract class CommunityRepository {
  /// Newest first.
  Future<List<Post>> posts();

  Future<void> createPost({
    required String author,
    required String text,
    PickedPhoto? photo,
  });

  Future<void> deletePost(Post post);

  Future<void> setLike(String postId, {required bool liked});

  /// Oldest first.
  Future<List<Comment>> comments(String postId);

  Future<void> addComment(
    String postId, {
    required String author,
    required String text,
  });

  Future<void> deleteComment(Comment comment);
}
