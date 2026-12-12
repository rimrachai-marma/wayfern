import 'dart:typed_data';

/// A post in the community feed.
class Post {
  const Post({
    required this.id,
    required this.author,
    required this.text,
    required this.date,
    this.imageUrl,
    this.imageBytes,
    this.imagePath,
    this.likes = 0,
    this.comments = 0,
    this.liked = false,
    this.isMine = false,
    this.userId,
  });

  final String id;
  final String author;
  final String text;
  final DateTime date;

  /// Who wrote it, so others can message them. Null if unknown.
  final String? userId;

  /// The photo's web address.
  final String? imageUrl;

  /// A photo held in memory, used in demo mode where nothing is uploaded.
  final Uint8List? imageBytes;

  /// Where the photo is stored on the server, needed to delete it.
  final String? imagePath;

  final int likes;
  final int comments;

  /// Whether the current user likes it.
  final bool liked;
  final bool isMine;

  Post copyWith({int? likes, int? comments, bool? liked}) => Post(
    id: id,
    author: author,
    text: text,
    date: date,
    imageUrl: imageUrl,
    imageBytes: imageBytes,
    imagePath: imagePath,
    likes: likes ?? this.likes,
    comments: comments ?? this.comments,
    liked: liked ?? this.liked,
    isMine: isMine,
    userId: userId,
  );
}

class Comment {
  const Comment({
    required this.id,
    required this.postId,
    required this.author,
    required this.text,
    required this.date,
    this.isMine = false,
  });

  final String id;
  final String postId;
  final String author;
  final String text;
  final DateTime date;
  final bool isMine;
}

/// A photo chosen on the device, ready to upload.
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.contentType});

  final Uint8List bytes;

  /// For example "image/jpeg".
  final String contentType;
}
