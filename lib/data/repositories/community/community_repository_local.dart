import 'package:wayfern/data/repositories/community/community_repository.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/post.dart';

/// Demo mode: made-up posts, and anything added lasts until the app closes.
class CommunityRepositoryLocal implements CommunityRepository {
  final _posts = <Post>[
    for (final (i, (id, author, text, likes)) in const [
      ('cappadocia', 'Daniel', 'Woke up at 5 for the balloons. Worth it.', 24),
      ('bali', 'Priya', 'Found the quietest rice terrace this morning.', 17),
      ('santorini', 'Ravi', 'Tip: walk past the crowds for the sunset.', 9),
    ].indexed)
      Post(
        id: 'sample$i',
        author: author,
        userId: 'user-${author.toLowerCase()}',
        text: text,
        date: DateTime(2026, 12, 10 - i),
        imageUrl: sampleDestinations.firstWhere((d) => d.id == id).imageUrl,
        likes: likes,
      ),
  ];
  final _comments = <Comment>[];
  var _nextId = 0;

  @override
  Future<List<Post>> posts() async => [
    for (final post in _posts)
      post.copyWith(
        comments: _comments.where((c) => c.postId == post.id).length,
      ),
  ];

  @override
  Future<void> createPost({
    required String author,
    required String text,
    PickedPhoto? photo,
  }) async {
    _posts.insert(
      0,
      Post(
        id: 'post${_nextId++}',
        author: author,
        text: text,
        date: DateTime.now(),
        imageBytes: photo?.bytes,
        isMine: true,
      ),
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
  }) async {
    _comments.add(
      Comment(
        id: 'comment${_nextId++}',
        postId: postId,
        author: author,
        text: text,
        date: DateTime.now(),
        isMine: true,
      ),
    );
  }

  @override
  Future<void> deleteComment(Comment comment) async =>
      _comments.removeWhere((c) => c.id == comment.id);
}
