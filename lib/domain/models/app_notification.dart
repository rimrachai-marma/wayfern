enum NotificationKind { offer, message, comment }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.date,
    this.read = false,
    this.partnerId,
    this.partnerName,
    this.postId,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String body;
  final DateTime date;
  final bool read;

  /// For a message: who it came from, to open the conversation.
  final String? partnerId;
  final String? partnerName;

  /// For a comment: the post it is on.
  final String? postId;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    kind: kind,
    title: title,
    body: body,
    date: date,
    read: read ?? this.read,
    partnerId: partnerId,
    partnerName: partnerName,
    postId: postId,
  );
}
