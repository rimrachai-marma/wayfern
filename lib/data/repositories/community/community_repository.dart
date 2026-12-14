import 'package:wayfern/domain/models/post.dart';

/// The community feed. Everyone reads it; changing it needs an account.
abstract class CommunityRepository {
  /// How many posts the feed loads at a time.
  static const pageSize = 20;

  /// Newest first: up to [limit] posts, starting after [after], or at the
  /// newest one when it is null.
  Future<PostPage> posts({PostCursor? after, int limit = pageSize});

  /// [photos] go on the post in this order, up to [Post.maxPhotos].
  Future<void> createPost({
    required String author,
    required String text,
    List<PickedPhoto> photos = const [],
  });

  /// Changes the user's own post. Its photos become [keptPhotos], taken from
  /// the ones it has, followed by [newPhotos].
  Future<void> editPost(
    Post post, {
    required String text,
    required List<PostPhoto> keptPhotos,
    List<PickedPhoto> newPhotos = const [],
  });

  Future<void> deletePost(Post post);

  /// Tells the moderators about a post, and hides it from this user from now
  /// on. [reason] is "spam", "inappropriate" or "other".
  Future<void> reportPost(Post post, {required String reason});

  Future<void> setLike(String postId, {required bool liked});

  /// Every comment and reply, oldest first. A reply carries the id of the
  /// comment it answers in [Comment.parentId].
  Future<List<Comment>> comments(String postId);

  /// A reply when [parentId] is given, otherwise a comment on the post.
  Future<void> addComment(
    String postId, {
    required String author,
    required String text,
    String? parentId,
  });

  /// Also deletes the replies under it.
  Future<void> deleteComment(Comment comment);
}
