import 'dart:typed_data';

import 'package:wayfern/domain/models/message.dart';

/// One private message, seen from the current user's side.
class DirectMessage {
  const DirectMessage({
    required this.id,
    required this.partnerId,
    required this.partnerName,
    required this.text,
    required this.date,
    this.isMine = false,
    this.isDelivered = false,
    this.isSeen = false,
    this.imagePath,
    this.imageBytes,
  });

  final String id;

  /// The other person in the conversation, whoever sent this message.
  final String partnerId;
  final String partnerName;

  /// Can be empty when the message is only a photo.
  final String text;
  final DateTime date;
  final bool isMine;

  /// Whether the other person's app has received it.
  final bool isDelivered;

  /// Whether the other person has opened the conversation since it arrived.
  final bool isSeen;

  /// Where the photo is in storage, if the message has one.
  final String? imagePath;

  /// The photo itself, kept only in demo mode where nothing is uploaded.
  final Uint8List? imageBytes;

  bool get hasPhoto => imagePath != null || imageBytes != null;

  /// A short line for the inbox.
  String get preview => text.isNotEmpty ? text : 'Photo';
}

/// A batch of the user's private messages, newest first: the latest ones, kept
/// live, or an older batch.
class DirectMessagePage {
  const DirectMessagePage(this.messages, {this.older});

  final List<DirectMessage> messages;

  /// Where older messages start. Null when there are none.
  final MessageCursor? older;
}

/// What is loaded of the user's private messages.
class Inbox {
  const Inbox(
    this.messages, {
    this.hasOlder = false,
    this.loadingOlder = false,
    this.threadsHaveOlder = false,
    this.completeThreads = const {},
  });

  /// Every conversation's loaded messages together, newest first.
  final List<DirectMessage> messages;

  /// Whether there may be older conversations than the ones shown.
  final bool hasOlder;

  /// True while an older batch is on its way.
  final bool loadingOlder;

  /// Whether the live batch did not reach back to the first message.
  final bool threadsHaveOlder;

  /// Partners whose conversation has been loaded back to its start.
  final Set<String> completeThreads;

  /// Whether there may be older messages with [partnerId].
  bool hasOlderWith(String partnerId) =>
      threadsHaveOlder && !completeThreads.contains(partnerId);
}

/// When the user last read each conversation. Messages from before
/// [baseline], the moment unread tracking began, count as read.
class ReadMarks {
  const ReadMarks({required this.baseline, this.byPartner = const {}});

  final DateTime baseline;

  /// For each person, the time of the newest of their messages that was read.
  final Map<String, DateTime> byPartner;

  /// Only messages from the other person can be unread.
  bool isUnread(DirectMessage message) =>
      !message.isMine &&
      message.date.isAfter(byPartner[message.partnerId] ?? baseline);

  /// These marks, with the conversation read up to [upTo]. Never goes back.
  ReadMarks reading(String partnerId, DateTime upTo) {
    final current = byPartner[partnerId];
    if (current != null && !upTo.isAfter(current)) return this;
    return ReadMarks(
      baseline: baseline,
      byPartner: {...byPartner, partnerId: upTo},
    );
  }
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
