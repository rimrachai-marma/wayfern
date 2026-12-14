import 'dart:typed_data';

/// The shapes a post's photos can be cropped to. All photos of one post share
/// one, so swiping through them keeps the same size.
enum PhotoShape {
  square('1:1', 1, '1x1'),
  portrait('4:5', 4 / 5, '4x5');

  const PhotoShape(this.label, this.aspectRatio, this.tag);

  final String label;

  /// Width divided by height.
  final double aspectRatio;

  /// Ends the stored file's name, so the shape needs no database column.
  final String tag;

  /// The shape named in a stored file's [path]. Null for older photos.
  static PhotoShape? fromPath(String path) {
    for (final shape in values) {
      if (path.contains('_${shape.tag}.')) return shape;
    }
    return null;
  }
}

/// One photo of a post.
class PostPhoto {
  const PostPhoto({this.url, this.bytes, this.path, this.shape});

  /// What the photo was cropped to. Null if it never was.
  final PhotoShape? shape;

  /// The photo's web address.
  final String? url;

  /// A photo held in memory, used in demo mode where nothing is uploaded.
  final Uint8List? bytes;

  /// Where the photo is stored on the server, needed to delete it.
  final String? path;
}

/// Where the next page of the feed starts: just after the last post of the
/// page before. [createdAt] is the server's own text, so no precision is lost.
typedef PostCursor = ({String createdAt, String id});

/// One page of the feed, or all the pages loaded so far.
class PostPage {
  const PostPage(this.posts, {this.next, this.loadingMore = false});

  /// Newest first.
  final List<Post> posts;

  /// Null when there are no older posts.
  final PostCursor? next;

  /// True while the next page is on its way.
  final bool loadingMore;

  PostPage copyWith({List<Post>? posts, bool? loadingMore}) => PostPage(
    posts ?? this.posts,
    next: next,
    loadingMore: loadingMore ?? this.loadingMore,
  );
}

/// A post in the community feed.
class Post {
  const Post({
    required this.id,
    required this.author,
    required this.text,
    required this.date,
    this.photos = const [],
    this.likes = 0,
    this.comments = 0,
    this.liked = false,
    this.isMine = false,
    this.userId,
    this.isEdited = false,
  });

  /// The most photos one post can have.
  static const maxPhotos = 6;

  final String id;
  final String author;
  final String text;
  final DateTime date;

  /// Who wrote it, so others can message them. Null if unknown.
  final String? userId;

  /// Up to [maxPhotos], in the order they are shown.
  final List<PostPhoto> photos;

  final int likes;

  /// Every comment and reply on it.
  final int comments;

  /// Whether the current user likes it.
  final bool liked;
  final bool isMine;

  /// Whether the text was changed after posting.
  final bool isEdited;

  /// The shape its photos are shown in. Null for posts made before cropping.
  PhotoShape? get shape => photos.isEmpty ? null : photos.first.shape;

  Post copyWith({
    String? text,
    List<PostPhoto>? photos,
    int? likes,
    int? comments,
    bool? liked,
    bool? isEdited,
  }) => Post(
    id: id,
    author: author,
    text: text ?? this.text,
    date: date,
    photos: photos ?? this.photos,
    likes: likes ?? this.likes,
    comments: comments ?? this.comments,
    liked: liked ?? this.liked,
    isMine: isMine,
    userId: userId,
    isEdited: isEdited ?? this.isEdited,
  );
}

class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.text,
    required this.date,
    this.parentId,
    this.isMine = false,
  });

  final String id;
  final String postId;
  final String author;
  final String text;
  final DateTime date;

  /// The comment this one answers. Null for a comment straight on the post.
  final String? parentId;
  final bool isMine;
}

/// A photo chosen on the device, ready to upload.
class PickedPhoto {
  const PickedPhoto({
    required this.bytes,
    required this.contentType,
    this.shape,
  });

  /// Set once it is cropped for a post.
  final PhotoShape? shape;

  final Uint8List bytes;

  /// For example "image/jpeg".
  final String contentType;
}
