/// Marks a place in a room's history: the oldest message loaded so far.
/// [createdAt] is the server's own text, so no precision is lost.
typedef MessageCursor = ({String createdAt, String id});

/// A batch of a room's messages: the newest ones, kept live, or an older batch.
class ChatPage {
  const ChatPage(this.messages, {this.deletedIds = const {}, this.older});

  /// Newest first.
  final List<Message> messages;

  /// Messages of this batch that were deleted, so copies already on screen can
  /// be taken away.
  final Set<String> deletedIds;

  /// Where older messages start. Null when there are none.
  final MessageCursor? older;
}

/// One message in a destination's chat room.
class Message {
  const Message({
    required this.id,
    required this.author,
    required this.text,
    required this.date,
    this.isMine = false,
  });

  final String id;
  final String author;
  final String text;
  final DateTime date;
  final bool isMine;
}
