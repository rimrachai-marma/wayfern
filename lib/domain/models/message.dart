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
