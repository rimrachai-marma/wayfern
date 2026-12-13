class Review {
  const Review({
    required this.destinationId,
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
    this.isSample = false,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    destinationId: json['destinationId'] as String,
    author: json['author'] as String,
    rating: json['rating'] as int,
    comment: json['comment'] as String,
    date: DateTime.parse(json['date'] as String),
  );

  final String destinationId;
  final String author;

  /// 1 to 5 stars.
  final int rating;
  final String comment;
  final DateTime date;

  /// Made-up demo text. It is shown, but never counted in a rating.
  final bool isSample;

  Map<String, dynamic> toJson() => {
    'destinationId': destinationId,
    'author': author,
    'rating': rating,
    'comment': comment,
    'date': date.toIso8601String(),
  };
}
