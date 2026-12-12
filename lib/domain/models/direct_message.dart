/// One private message, seen from the current user's side.
class DirectMessage {
  const DirectMessage({
    required this.id,
    required this.partnerId,
    required this.partnerName,
    required this.text,
    required this.date,
    this.isMine = false,
  });

  final String id;

  /// The other person in the conversation, whoever sent this message.
  final String partnerId;
  final String partnerName;
  final String text;
  final DateTime date;
  final bool isMine;
}

/// One line of the inbox: a person and the latest message with them.
class Conversation {
  const Conversation({
    required this.partnerId,
    required this.partnerName,
    required this.last,
  });

  final String partnerId;
  final String partnerName;
  final DirectMessage last;
}

/// Turns every message, newest first, into one conversation per person.
List<Conversation> conversationsOf(List<DirectMessage> messages) {
  final seen = <String>{};
  return [
    for (final message in messages)
      if (seen.add(message.partnerId))
        Conversation(
          partnerId: message.partnerId,
          partnerName: message.partnerName,
          last: message,
        ),
  ];
}
