import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/message.dart';
import 'package:wayfern/domain/models/post.dart';

/// Private messages between two people.
abstract class DirectMessageRepository {
  /// How many messages are loaded at a time.
  static const pageSize = 200;

  /// The newest messages the user sent or received. Sends a new batch after
  /// every change, so open screens update by themselves.
  Stream<DirectMessagePage> messages();

  /// The batch of messages just older than [before]: from every conversation,
  /// or only the one with [partnerId].
  Future<DirectMessagePage> olderMessages(
    MessageCursor before, {
    String? partnerId,
  });

  /// [text] may be empty when a [photo] is attached.
  Future<void> send({
    required String partnerId,
    required String partnerName,
    required String author,
    required String text,
    PickedPhoto? photo,
  });

  /// Records that the messages sent to the user have arrived on this phone.
  Future<void> markDelivered();

  /// Records that the user has the conversation with [partnerId] open.
  Future<void> markSeen(String partnerId);

  /// A short-lived address for a message's photo. Photos are private, so the
  /// address stops working after a while; ask again when needed.
  Future<String> photoUrl(String imagePath);
}
