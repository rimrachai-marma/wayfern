import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/sample_images.dart';
import 'package:wayfern/domain/models/post.dart';

/// Demo mode: made-up posts, and anything added lasts until the app closes.
class CommunityRepositoryLocal implements CommunityRepository {
  final _posts = <Post>[
    _sample(0, 'cappadocia', 'Daniel', 'Woke up at 5 for the balloons.', 24, 3),
    _sample(
      1,
      'bali',
      'Priya',
      'Found the quietest rice terrace today.',
      17,
      2,
    ),
    _sample(
      2,
      'santorini',
      'Ravi',
      'Tip: walk past the crowds for sunset.',
      9,
      1,
    ),
  ];
  final _comments = <Comment>[];
  var _nextId = 0;

  /// A made-up post that borrows the photos of a sample destination: its cover
  /// and then its extra photos, [photoCount] in all.
  static Post _sample(
    int index,
    String destinationId,
    String author,
    String text,
    int likes,
    int photoCount,
  ) {
    final urls = <String>[];
    for (final destination in sampleDestinations) {
      if (destination.id == destinationId) urls.add(destination.imageUrl);
    }
    urls.addAll(
      sampleExtraImages[destinationId]?.map((image) => image.url) ?? const [],
    );
    return Post(
      id: 'sample$index',
      author: author,
      userId: 'user-${author.toLowerCase()}',
      text: text,
      date: DateTime(2026, 12, 10 - index),
      photos: [for (final url in urls.take(photoCount)) PostPhoto(url: url)],
      likes: likes,
    );
  }

  @override
  Future<PostPage> posts({
    PostCursor? after,
    int limit = CommunityRepository.pageSize,
  }) async {
    // The list is kept newest first.
    var start = 0;
    if (after != null) {
      start = _posts.indexWhere((p) => p.id == after.id) + 1;
      if (start == 0) start = _posts.length;
    }
    final page = _posts.skip(start).take(limit).toList();
    return PostPage(
      [
        for (final post in page)
          post.copyWith(
            comments: _comments.where((c) => c.postId == post.id).length,
          ),
      ],
      next: start + page.length < _posts.length
          ? (createdAt: page.last.date.toIso8601String(), id: page.last.id)
          : null,
    );
  }

  @override
  Future<void> createPost({
    required String author,
    required String text,
    List<PickedPhoto> photos = const [],
  }) async {
    _posts.insert(
      0,
      Post(
        id: 'post${_nextId++}',
        author: author,
        text: text,
        date: DateTime.now(),
        photos: [
          for (final photo in photos.take(Post.maxPhotos))
            PostPhoto(bytes: photo.bytes, shape: photo.shape),
        ],
        isMine: true,
      ),
    );
  }

  @override
  Future<void> editPost(
    Post post, {
    required String text,
    required List<PostPhoto> keptPhotos,
    List<PickedPhoto> newPhotos = const [],
  }) async {
    final i = _posts.indexWhere((p) => p.id == post.id);
    if (i < 0) return;
    _posts[i] = _posts[i].copyWith(
      text: text,
      photos: [
        ...keptPhotos,
        for (final photo in newPhotos.take(Post.maxPhotos - keptPhotos.length))
          PostPhoto(bytes: photo.bytes, shape: photo.shape),
      ],
      isEdited: true,
    );
  }

  @override
  Future<void> deletePost(Post post) async {
    _posts.removeWhere((p) => p.id == post.id);
    _comments.removeWhere((c) => c.postId == post.id);
  }

  @override
  Future<void> reportPost(Post post, {required String reason}) async =>
      _posts.removeWhere((p) => p.id == post.id);

  @override
  Future<void> setLike(String postId, {required bool liked}) async {
    final i = _posts.indexWhere((p) => p.id == postId);
    if (i < 0 || _posts[i].liked == liked) return;
    _posts[i] = _posts[i].copyWith(
      liked: liked,
      likes: _posts[i].likes + (liked ? 1 : -1),
    );
  }

  @override
  Future<List<Comment>> comments(String postId) async =>
      _comments.where((c) => c.postId == postId).toList();

  @override
  Future<void> addComment(
    String postId, {
    required String author,
    required String text,
    String? parentId,
  }) async {
    _comments.add(
      Comment(
        id: 'comment${_nextId++}',
        postId: postId,
        author: author,
        text: text,
        date: DateTime.now(),
        parentId: parentId,
        isMine: true,
      ),
    );
  }

  /// Like the server, this also removes the replies under the comment.
  @override
  Future<void> deleteComment(Comment comment) async {
    final gone = {comment.id};
    var found = true;
    while (found) {
      found = false;
      for (final c in _comments) {
        if (c.parentId != null && gone.contains(c.parentId) && gone.add(c.id)) {
          found = true;
        }
      }
    }
    _comments.removeWhere((c) => gone.contains(c.id));
  }
}
