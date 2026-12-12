import 'package:wayfern/domain/models/direct_message.dart';
import 'package:wayfern/domain/models/post.dart';

/// Private messages between two people.
abstract class DirectMessageRepository {
  /// Every message the user sent or received, newest first. Sends a new list
  /// after every change, so open screens update by themselves.
  Stream<List<DirectMessage>> messages();

  /// [text] may be empty when a [photo] is attached.
  Future<void> send({
    required String partnerId,
    required String partnerName,
    required String author,
    required String text,
    PickedPhoto? photo,
  });

  /// A short-lived address for a message's photo. Photos are private, so the
  /// address stops working after a while; ask again when needed.
  Future<String> photoUrl(String imagePath);
}
